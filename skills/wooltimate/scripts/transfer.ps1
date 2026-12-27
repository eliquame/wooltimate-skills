<#
.SYNOPSIS
  Moves a Wooltimate package from site A to site B through this computer (Wooltimate AI, card 262).

.DESCRIPTION
  Takes two one-time transfer tickets – the JSON "data" of a transfer-ticket answer each:
    site A: transfer-ticket {"direction": "download", "package_id": "pkg_..."}
    site B: transfer-ticket {"direction": "upload", "kind": "package", "size", "sha256"}
  Write each into a file with the editor / file tool (not with echo or a command line: other processes and the
  console history would see it) and give the paths with -DownloadTicketFile / -UploadTicketFile; the script deletes a
  ticket file as soon as it has read it. The environment variables WOOLTIMATE_DOWNLOAD_TICKET /
  WOOLTIMATE_UPLOAD_TICKET work too. A ticket is never taken as a command-line argument.

  It downloads the package once into a new folder of this user's temporary folder, checks its SHA-256 (and that it is
  the file B's ticket was issued for), uploads it to B in chunks and resumes after a stop: run it again with the same
  upload ticket and -File (the saved package) and it continues where B stands – also a finish that stopped after the
  last byte (an empty PUT at offset = size).

  The ticket's secret header is given to curl on its standard input only (curl -K -); this script never prints, logs or
  writes it to a file. No password is asked for or used. The package's content is never printed; the answer is B's
  last JSON (done, package_id, change_id, file).

.EXAMPLE
  .\transfer.ps1 -DownloadTicketFile .\a-ticket.json -UploadTicketFile .\b-ticket.json

.EXAMPLE
  .\transfer.ps1 -UploadTicketFile .\b-ticket-new.json -File "C:\Users\me\AppData\Local\Temp\wooltimate-package-1a2b\pkg_0123456789abcdef.zip"
#>
[CmdletBinding()]
param(
	[string] $DownloadTicketFile = '',
	[string] $UploadTicketFile = '',
	[string] $File = '',
	[int] $Chunk = 0
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2

$MinChunk = 262144
$MaxChunk = 8388608

function Read-Ticket {
	param([string] $Text, [string] $Role)
	$sha = ''; $size = [long]0; $chunk = 0; $name = ''
	try { $j = $Text | ConvertFrom-Json } catch { throw "The $Role ticket is not the JSON data of a transfer-ticket answer." }
	$url = [string]$j.url
	$hdr = [string]$j.header
	if ($j.PSObject.Properties['file'] -and $null -ne $j.file) {
		$sha = [string]$j.file.sha256
		$size = [long]$j.file.size
		$name = [string]$j.file.name
	}
	if ($j.PSObject.Properties['chunk']) { $chunk = [int]$j.chunk }
	if ($url -notmatch '\Ahttps?://[^\s"''`]+wooltimate/v1/transfer/[a-f0-9]{16}\z') {
		throw "The $Role ticket has no transfer URL (give the data of the transfer-ticket answer)."
	}
	if ($hdr -notmatch '\AX-Wooltimate-Ticket: wtt1-[a-f0-9]{64}\z') {
		throw "The $Role ticket has no ticket header (give the data of the transfer-ticket answer)."
	}
	[pscustomobject]@{ Url = $url; Header = $hdr; Sha = $sha.ToLowerInvariant(); Size = $size; Chunk = $chunk; Name = $name }
}

# One curl call with the ticket header on its standard input; answers @{ Code; Body }.
function Invoke-Ticket {
	param($Ticket, [string[]] $CurlArgs, [string[]] $Headers = @())
	$config = @('header = "' + $Ticket.Header + '"') + ($Headers | ForEach-Object { 'header = "' + $_ + '"' })
	$lines = ($config -join "`n") | & curl.exe -K - -sS @CurlArgs -w "`n%{http_code}"
	if ($LASTEXITCODE -ne 0 -and $null -eq $lines) { throw "curl failed (exit $LASTEXITCODE): no answer from the site." }
	$lines = @($lines)
	$code = [int]($lines[-1])
	$body = if ($lines.Count -gt 1) { ($lines[0..($lines.Count - 2)] -join "`n") } else { '' }
	@{ Code = $code; Body = $body }
}

function Get-Json([string] $Body) {
	try { return $Body | ConvertFrom-Json } catch { return $null }
}

function Get-Message($Answer) {
	$j = Get-Json $Answer.Body
	if ($null -ne $j -and $j.PSObject.Properties['message']) { return [string]$j.message }
	return "HTTP $($Answer.Code)"
}

function Get-Sha256([string] $Path) {
	(Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

# A ticket from its file (deleted once read) or from the environment (cleared once read).
function Get-TicketText {
	param([string] $Path, [string] $Variable)
	if ('' -ne $Path) {
		if (-not (Test-Path -LiteralPath $Path)) { throw "The ticket file $Path is missing." }
		$text = Get-Content -LiteralPath $Path -Raw
		Remove-Item -LiteralPath $Path -Force
		return $text
	}
	$text = [Environment]::GetEnvironmentVariable($Variable)
	[Environment]::SetEnvironmentVariable($Variable, $null)
	if ($null -eq $text) { return '' }
	return $text
}

$Upload = Get-TicketText $UploadTicketFile 'WOOLTIMATE_UPLOAD_TICKET'
$Download = Get-TicketText $DownloadTicketFile 'WOOLTIMATE_DOWNLOAD_TICKET'
if ('' -eq $Upload) { throw 'Give -UploadTicketFile: the upload ticket of the target site (kind "package").' }
$up = Read-Ticket $Upload 'upload'
$sep = if ($up.Url.Contains('?')) { '&' } else { '?' }

# 1. The package on this computer: a saved one (-File), or downloaded once with A's ticket into a new folder of this
#    user's own temporary folder.
if ('' -eq $File) {
	if ('' -eq $Download) { throw 'Give -DownloadTicketFile (the download ticket of the source site) or -File (a saved package).' }
	$down = Read-Ticket $Download 'download'
	$base = if ($down.Name -cmatch '\Apkg_[a-f0-9]{16}\.zip\z') { $down.Name } else { 'package.zip' }
	$dir = Join-Path ([IO.Path]::GetTempPath()) ('wooltimate-package-' + [Guid]::NewGuid().ToString('N').Substring(0, 12))
	New-Item -ItemType Directory -Path $dir | Out-Null
	$File = Join-Path $dir $base
}
if (-not (Test-Path -LiteralPath $File) -or ('' -ne $up.Sha -and (Get-Sha256 $File) -ne $up.Sha)) {
	if ('' -eq $Download) { throw "The file $File is missing or is not the file of the upload ticket (its sha256 differs)." }
	$down = Read-Ticket $Download 'download'
	$part = "$File.part"
	Remove-Item -LiteralPath $part -Force -ErrorAction SilentlyContinue
	Write-Host 'Downloading the package from the source site...'
	$got = Invoke-Ticket $down @('-o', $part, $down.Url)
	if ($got.Code -ne 200) {
		Remove-Item -LiteralPath $part -Force -ErrorAction SilentlyContinue
		if ($got.Code -eq 0) {
			throw 'No connection to the source site (curl error above: certificate, network, proxy) - the ticket may be unused; fix the connection, write the same ticket into a file again (this script deleted it) and run again (Windows / a local test site: CRYPT_E_NO_REVOCATION_CHECK -> a .curlrc with ssl-no-revoke).'
		}
		throw "The download was refused: $(Get-Message $got) (a used or expired ticket: ask the source site for a new one)."
	}
	$sha = Get-Sha256 $part
	if ('' -ne $down.Sha -and $sha -ne $down.Sha) {
		Remove-Item -LiteralPath $part -Force
		throw 'The downloaded file does not match the sha256 of the download ticket; nothing was uploaded.'
	}
	Move-Item -LiteralPath $part -Destination $File -Force
}
$size = (Get-Item -LiteralPath $File).Length
$sha = Get-Sha256 $File
if (('' -ne $up.Sha -and $sha -ne $up.Sha) -or ($up.Size -gt 0 -and $size -ne $up.Size)) {
	throw "The upload ticket was issued for another file. Ask the target site for a ticket with size $size and sha256 $sha."
}
Write-Host "Package: $File ($size bytes, sha256 $sha) - keep it until the upload is done (-File resumes with it)."

# 2. Where the target site stands (a resumed upload continues there).
$state = Invoke-Ticket $up @($up.Url)
if ($state.Code -eq 0) { throw 'No connection to the target site (curl error above: certificate, network, proxy) - the upload ticket is unused; fix the connection, write the same ticket into a file again (this script deleted it) and run again.' }
if ($state.Code -ne 200) { throw "The upload ticket is not usable: $(Get-Message $state)" }
$j = Get-Json $state.Body
if ($null -ne $j -and $j.done) { Write-Output $state.Body; return }
$offset = if ($null -ne $j) { [long]$j.received } else { [long]0 }

# 3. The chunks; with every byte there, an empty PUT at offset = size (re)starts the finish.
$c = if ($Chunk -gt 0) { $Chunk } elseif ($up.Chunk -gt 0) { $up.Chunk } else { 4194304 }
$c = [Math]::Min($MaxChunk, [Math]::Max($MinChunk, $c))
$tmp = [IO.Path]::GetTempFileName()
$in = [IO.File]::OpenRead($File)
$tries = 0
try {
	while ($true) {
		$n = 0
		$w = [IO.File]::Create($tmp)
		if ($offset -lt $size) {
			$buf = New-Object byte[] $c
			[void]$in.Seek($offset, [IO.SeekOrigin]::Begin)
			$n = $in.Read($buf, 0, $c)
			if ($n -le 0) { $w.Close(); throw 'The chunk could not be read from the local file.' }
			$w.Write($buf, 0, $n)
		}
		$w.Close()
		$ans = Invoke-Ticket $up @('-X', 'PUT', '--data-binary', "@$tmp", ($up.Url + $sep + 'offset=' + $offset)) @('Content-Type: application/octet-stream')
		if ($ans.Code -eq 201) { Write-Output $ans.Body; break }
		if ($ans.Code -eq 200) {
			$r = Get-Json $ans.Body
			$offset = if ($null -ne $r) { [long]$r.next_offset } else { $offset + $n }
			Write-Host "Uploaded $offset of $size bytes"
			$tries = 0
			continue
		}
		if (++$tries -gt 10) { throw "The upload stopped: $(Get-Message $ans)" }
		# A network error or a passing server error: ask where the site stands, then go on from there.
		$transient = @(0, 500, 502, 503, 504) -contains $ans.Code
		if ($transient) { Start-Sleep -Seconds 3 }
		if ($ans.Code -eq 409 -or $transient) {
			$st = Get-Json (Invoke-Ticket $up @($up.Url)).Body
			if ($null -ne $st -and $st.done) { Write-Output ($st | ConvertTo-Json -Compress); break }
			if ($null -ne $st) { $offset = [long]$st.received }
			continue
		}
		if ($ans.Code -eq 413) {
			if ($c -le $MinChunk) { throw 'The target site refuses even the smallest chunk (HTTP 413).' }
			$c = [Math]::Max($MinChunk, [int]($c / 2))
			continue
		}
		throw "The upload was refused: $(Get-Message $ans)"
	}
} finally {
	$in.Close()
	Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
}
