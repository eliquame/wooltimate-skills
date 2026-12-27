#!/usr/bin/env bash
# Moves a Wooltimate package from site A to site B through this computer (Wooltimate AI, card 262).
#
# Usage:
#   transfer.sh --download-ticket-file A.json --upload-ticket-file B.json
#   transfer.sh --file PATH --upload-ticket-file B.json      # a saved package (e.g. to resume with a new upload ticket)
#   WOOLTIMATE_DOWNLOAD_TICKET=… WOOLTIMATE_UPLOAD_TICKET=… transfer.sh   # or from the environment
#   transfer.sh --download-ticket-file A.json --upload-ticket-file -      # "-": that ticket from standard input
#
# A ticket is the JSON "data" of a transfer-ticket answer: site A's {"direction": "download", "package_id"}, site B's
# {"direction": "upload", "kind": "package", "size", "sha256"}. Write each into a file with the editor / file tool (not
# with echo: a command line is seen by other processes and kept in the shell history); the script deletes a ticket file
# as soon as it has read it. A ticket is never taken as a command-line argument.
#
# The script downloads the package once into a new private folder (mktemp -d, mode 0700), checks its SHA-256 (and that
# it is the file B's ticket was issued for), uploads it to B in chunks and resumes after a stop: run it again with the
# same upload ticket and --file (the saved package) and it continues where B stands – also a finish that stopped after
# the last byte (an empty PUT at offset = size).
#
# The ticket's secret header is given to curl on its standard input only (curl -K -); it is never printed, logged or
# written to a file by this script. No password is asked for or used. The package's content is never printed; the
# output is B's last JSON (done, package_id, change_id, file).
set -euo pipefail
umask 077

MIN_CHUNK=262144
MAX_CHUNK=8388608

die() { printf 'transfer: %s\n' "$1" >&2; exit 1; }

# The string value of a key of a JSON text ("url", "header", "sha256", "name", "message").
json_str() {
	printf '%s' "$2" | tr -d '\r\n' | sed -n 's/.*"'"$1"'"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1 | sed 's#\\/#/#g'
}
# The number value of a key ("size", "chunk", "received", "next_offset").
json_num() {
	printf '%s' "$2" | tr -d '\r\n' | sed -n 's/.*"'"$1"'"[[:space:]]*:[[:space:]]*\([0-9][0-9]*\).*/\1/p' | head -n 1
}
json_done() {
	printf '%s' "$1" | tr -d '\r\n' | grep -q '"done"[[:space:]]*:[[:space:]]*true'
}
sha256_of() {
	if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi
}
# A ticket from a file ("-": standard input); the file is deleted once read.
read_ticket_file() {
	if [ "$1" = '-' ]; then cat; return; fi
	[ -f "$1" ] || die "the ticket file $1 is missing."
	cat -- "$1"
	rm -f -- "$1"
}

DOWN_JSON="${WOOLTIMATE_DOWNLOAD_TICKET:-}"; UP_JSON="${WOOLTIMATE_UPLOAD_TICKET:-}"
unset WOOLTIMATE_DOWNLOAD_TICKET WOOLTIMATE_UPLOAD_TICKET
FILE=''; CHUNK=0
while [ $# -gt 0 ]; do
	case "$1" in
		--download-ticket-file) DOWN_JSON=$(read_ticket_file "$2"); shift 2 ;;
		--upload-ticket-file) UP_JSON=$(read_ticket_file "$2"); shift 2 ;;
		--file) FILE="$2"; shift 2 ;;
		--chunk) CHUNK="$2"; shift 2 ;;
		-h|--help) sed -n '2,22p' "$0"; exit 0 ;;
		*) die "unknown argument (a ticket is never given on the command line: use --upload-ticket-file / --download-ticket-file)." ;;
	esac
done

DOWN_URL=''; DOWN_HDR=''; DOWN_SHA=''; DOWN_NAME=''
if [ -n "$DOWN_JSON" ]; then
	DOWN_URL=$(json_str url "$DOWN_JSON"); DOWN_HDR=$(json_str header "$DOWN_JSON")
	DOWN_SHA=$(json_str sha256 "$DOWN_JSON"); DOWN_NAME=$(json_str name "$DOWN_JSON")
fi
[ -n "$UP_JSON" ] || die 'give the upload ticket of the target site (kind "package"): --upload-ticket-file.'
UP_URL=$(json_str url "$UP_JSON"); UP_HDR=$(json_str header "$UP_JSON"); UP_SHA=$(json_str sha256 "$UP_JSON")
UP_SIZE=$(json_num size "$UP_JSON"); UP_CHUNK=$(json_num chunk "$UP_JSON")
UP_SIZE=${UP_SIZE:-0}; UP_CHUNK=${UP_CHUNK:-0}

check_ticket() { # url header role
	printf '%s' "$1" | grep -Eq '^https?://[^[:space:]"]+wooltimate/v1/transfer/[a-f0-9]{16}$' || die "the $3 ticket has no transfer URL (give the data of the transfer-ticket answer)."
	printf '%s' "$2" | grep -Eq '^X-Wooltimate-Ticket: wtt1-[a-f0-9]{64}$' || die "the $3 ticket has no ticket header (give the data of the transfer-ticket answer)."
}
check_ticket "$UP_URL" "$UP_HDR" upload
case "$UP_URL" in *\?*) SEP='&' ;; *) SEP='?' ;; esac

# One curl call with the ticket header on its standard input; prints the body, then the HTTP code on the last line.
# Arguments: header, extra header line or '', curl arguments…
ticket_curl() {
	local hdr="$1" extra="$2"; shift 2
	{
		printf 'header = "%s"\n' "$hdr"
		[ -z "$extra" ] || printf 'header = "%s"\n' "$extra"
	} | curl -K - -sS "$@" -w '\n%{http_code}' || true
}
body_of() { printf '%s' "$1" | sed '$d'; }
code_of() { printf '%s' "$1" | tail -n 1; }

# 1. The package on this computer: a saved one (--file), or downloaded once with A's ticket into a new private folder.
if [ -z "$FILE" ]; then
	[ -n "$DOWN_URL" ] || die 'give the download ticket of the source site (--download-ticket-file), or --file (a saved package).'
	DIR=$(mktemp -d "${TMPDIR:-/tmp}/wooltimate-package.XXXXXX")
	chmod 700 "$DIR"
	BASE='package.zip'
	if printf '%s' "$DOWN_NAME" | grep -Eq '^pkg_[a-f0-9]{16}\.zip$'; then BASE="$DOWN_NAME"; fi
	FILE="$DIR/$BASE"
fi
if [ ! -f "$FILE" ] || { [ -n "$UP_SHA" ] && [ "$(sha256_of "$FILE")" != "$UP_SHA" ]; }; then
	[ -n "$DOWN_URL" ] || die "the file $FILE is missing or is not the file of the upload ticket (its sha256 differs)."
	check_ticket "$DOWN_URL" "$DOWN_HDR" download
	PART="$FILE.part"
	rm -f "$PART"
	echo 'Downloading the package from the source site...' >&2
	OUT=$(ticket_curl "$DOWN_HDR" '' -o "$PART" "$DOWN_URL")
	if [ "$(code_of "$OUT")" != '200' ]; then
		rm -f "$PART"
		if [ "$(code_of "$OUT")" = '000' ]; then
			die "no connection to the source site (curl error above: certificate, network, proxy) – the ticket may be unused; fix the connection, write the same ticket into a file again (this script deleted it) and run again (Windows / a local test site: CRYPT_E_NO_REVOCATION_CHECK → a .curlrc with ssl-no-revoke)."
		fi
		die "the download was refused (HTTP $(code_of "$OUT")) – a used or expired ticket: ask the source site for a new one."
	fi
	if [ -n "$DOWN_SHA" ] && [ "$(sha256_of "$PART")" != "$DOWN_SHA" ]; then
		rm -f "$PART"
		die 'the downloaded file does not match the sha256 of the download ticket; nothing was uploaded.'
	fi
	mv -f "$PART" "$FILE"
fi
SIZE=$(wc -c < "$FILE" | tr -d ' ')
SHA=$(sha256_of "$FILE")
if { [ -n "$UP_SHA" ] && [ "$SHA" != "$UP_SHA" ]; } || { [ "$UP_SIZE" -gt 0 ] && [ "$SIZE" -ne "$UP_SIZE" ]; }; then
	die "the upload ticket was issued for another file. Ask the target site for a ticket with size $SIZE and sha256 $SHA."
fi
echo "Package: $FILE ($SIZE bytes, sha256 $SHA) – keep it until the upload is done (--file resumes with it)." >&2

# 2. Where the target site stands (a resumed upload continues there).
STATE=$(ticket_curl "$UP_HDR" '' "$UP_URL")
[ "$(code_of "$STATE")" != '000' ] || die 'no connection to the target site (curl error above: certificate, network, proxy) – the upload ticket is unused; fix the connection, write the same ticket into a file again (this script deleted it) and run again.'
[ "$(code_of "$STATE")" = '200' ] || die "the upload ticket is not usable (HTTP $(code_of "$STATE")): $(json_str message "$(body_of "$STATE")")"
if json_done "$(body_of "$STATE")"; then body_of "$STATE"; echo; exit 0; fi
OFFSET=$(json_num received "$(body_of "$STATE")"); OFFSET=${OFFSET:-0}

# 3. The chunks; with every byte there, an empty PUT at offset = size (re)starts the finish.
C=$CHUNK
[ "$C" -gt 0 ] || C=$UP_CHUNK
[ "$C" -gt 0 ] || C=4194304
[ "$C" -ge $MIN_CHUNK ] || C=$MIN_CHUNK
[ "$C" -le $MAX_CHUNK ] || C=$MAX_CHUNK
T=$(mktemp)
trap 'rm -f "$T"' EXIT
TRIES=0
while :; do
	if [ "$OFFSET" -ge "$SIZE" ]; then
		: > "$T"
		N=0
	else
		# head closes the pipe early: tail's SIGPIPE is expected (the size check below is what counts).
		{ tail -c +$((OFFSET + 1)) "$FILE" | head -c "$C" > "$T"; } || true
		N=$(wc -c < "$T" | tr -d ' ')
		WANT=$((SIZE - OFFSET)); [ "$WANT" -le "$C" ] || WANT=$C
		[ "$N" -gt 0 ] && [ "$N" -eq "$WANT" ] || die 'the chunk could not be read from the local file.'
	fi
	ANS=$(ticket_curl "$UP_HDR" 'Content-Type: application/octet-stream' -X PUT --data-binary "@$T" "$UP_URL${SEP}offset=$OFFSET")
	CODE=$(code_of "$ANS")
	BODY=$(body_of "$ANS")
	case "$CODE" in
		201) printf '%s\n' "$BODY"; exit 0 ;;
		200)
			NEXT=$(json_num next_offset "$BODY")
			OFFSET=${NEXT:-$((OFFSET + N))}
			echo "Uploaded $OFFSET of $SIZE bytes" >&2
			TRIES=0
			continue ;;
	esac
	TRIES=$((TRIES + 1))
	[ "$TRIES" -le 10 ] || die "the upload stopped (HTTP $CODE): $(json_str message "$BODY")"
	case "$CODE" in
		000|409|500|502|503|504)
			[ "$CODE" = '409' ] || sleep 3
			ST=$(body_of "$(ticket_curl "$UP_HDR" '' "$UP_URL")")
			if json_done "$ST"; then printf '%s\n' "$ST"; exit 0; fi
			R=$(json_num received "$ST")
			OFFSET=${R:-$OFFSET} ;;
		413)
			[ "$C" -gt $MIN_CHUNK ] || die 'the target site refuses even the smallest chunk (HTTP 413).'
			C=$((C / 2)); [ "$C" -ge $MIN_CHUNK ] || C=$MIN_CHUNK ;;
		*) die "the upload was refused (HTTP $CODE): $(json_str message "$BODY")" ;;
	esac
done
