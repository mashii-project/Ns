# Writes devenv\secrets\cdn-pass.conf, the part of the Nginx configuration that lets only
# signed-in players fetch the game's files (/cdn/). The secret is CDN_PASS_SECRET of server\.env
# (made here when it is missing); the website signs the pass with it (App\Support\CdnPass).
#   .\cdn-pass.ps1          write the check
#   .\cdn-pass.ps1 -Off     write an empty file (no check; also empty CDN_PASS_SECRET in .env)
param([switch]$Off)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$envFile = Join-Path (Split-Path -Parent $root) 'server\.env'
$out = Join-Path $root 'secrets\cdn-pass.conf'
New-Item -ItemType Directory -Force (Join-Path $root 'secrets') | Out-Null

if ($Off) {
    [IO.File]::WriteAllText($out, "# no check`n")
    Write-Host '[cdn]   pass check off'
    return
}

$text = [IO.File]::ReadAllText($envFile)
$m = [regex]::Match($text, '(?m)^CDN_PASS_SECRET=([0-9a-fA-F]*)\s*$')
$secret = if ($m.Success) { $m.Groups[1].Value } else { '' }
if ($secret -eq '') {
    $bytes = New-Object byte[] 32
    [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    $secret = -join ($bytes | ForEach-Object { $_.ToString('x2') })
    if ($m.Success) { $text = $text.Remove($m.Index, $m.Length).Insert($m.Index, "CDN_PASS_SECRET=$secret") }
    else { $text = $text.TrimEnd() + "`n`n# The game's files only for signed-in players (devenv\cdn-pass.ps1)`nCDN_PASS_SECRET=$secret`n" }
    [IO.File]::WriteAllText($envFile, $text)
    Write-Host '[cdn]   new CDN_PASS_SECRET written to server\.env'
}

$conf = @"
secure_link `$gj_cdn_sig,`$gj_cdn_exp;
secure_link_md5 "`$secure_link_expires $secret";
if (`$secure_link = "") { return 403; }
if (`$secure_link = "0") { return 403; }
if (`$http_sec_fetch_dest = "document") { return 403; }
"@
[IO.File]::WriteAllText($out, $conf + "`n")
Write-Host '[cdn]   pass check written'
