# Genjutsu local development environment - start all services.
# Everything runs from this folder; nothing is installed system-wide.
#   MySQL     127.0.0.1:3307
#   Nginx     http://127.0.0.1:8080  (web + AMF + clan/crew API)
#   PHP-CGI   127.0.0.1:9101-9104    (FastCGI pool behind Nginx)
#   Mailpit   SMTP 127.0.0.1:1026, UI http://127.0.0.1:8026
#   Chat      http://127.0.0.1:3002
#   PvP       http://127.0.0.1:3000/pvp
#   WS-Proxy  127.0.0.1:3010 (browser client sockets, /ws-proxy/ behind Nginx)
#   Scheduler php artisan schedule:work (background jobs)
# Started PIDs are recorded in runtime\pids.txt so stop.ps1 only stops what we started.
param([switch]$NoNode)

$ErrorActionPreference = 'Stop'
$root  = Split-Path -Parent $MyInvocation.MyCommand.Path
$ws    = Split-Path -Parent $root
$rt    = Join-Path $root 'runtime'
$logs  = Join-Path $root 'logs'
$pids  = Join-Path $rt 'pids.txt'
$php   = 'C:\laragon\bin\php\php-8.6.0-Win32-vs18-x64'   # always the newest PHP release (php.net)
$mysql = Join-Path $rt 'mysql-8.4.11-winx64'
$nginx = Join-Path $rt 'nginx-1.30.5'
New-Item -ItemType Directory -Force $logs, (Join-Path $nginx 'temp'), (Join-Path $nginx 'logs') | Out-Null

function Test-Port([int]$port) {
    $c = New-Object Net.Sockets.TcpClient
    try { $c.Connect('127.0.0.1', $port); return $true } catch { return $false } finally { $c.Dispose() }
}

function Start-Service2([string]$name, [string]$file, [string]$argList, [string]$workDir, [switch]$Redirect) {
    $params = @{ FilePath = $file; ArgumentList = $argList; WorkingDirectory = $workDir; WindowStyle = 'Hidden'; PassThru = $true }
    if ($Redirect) {
        $params.RedirectStandardOutput = Join-Path $logs "$name.out.log"
        $params.RedirectStandardError  = Join-Path $logs "$name.err.log"
    }
    $p = Start-Process @params
    Add-Content -Path $pids -Value "$($p.Id) $name"
    Write-Host "[start] $name (pid $($p.Id))"
}

if (-not (Test-Port 3307)) {
    Start-Service2 'mysql' (Join-Path $mysql 'bin\mysqld.exe') "--defaults-file=`"$root\mysql.ini`"" $mysql
} else { Write-Host '[skip]  mysql already running' }

if (-not (Test-Port 8026)) {
    Start-Service2 'mailpit' (Join-Path $rt 'mailpit\mailpit.exe') '--smtp 127.0.0.1:1026 --listen 127.0.0.1:8026' $rt -Redirect
} else { Write-Host '[skip]  mailpit already running' }

# php-cgi on Windows serves one request at a time, so run a small pool.
$env:PHP_FCGI_MAX_REQUESTS = '0'
foreach ($p in 9101..9104) {
    if (-not (Test-Port $p)) {
        Start-Service2 "php-cgi-$p" (Join-Path $php 'php-cgi.exe') "-b 127.0.0.1:$p -c `"$php\php.ini`"" $php
    }
}

# The game's files only for signed-in players: Nginx includes this file (cdn-pass.ps1).
& (Join-Path $root 'cdn-pass.ps1')

if (-not (Test-Port 8080)) {
    Start-Service2 'nginx' (Join-Path $nginx 'nginx.exe') "-p `"$nginx`" -c `"$root\nginx\nginx.conf`"" $nginx
} else { Write-Host '[skip]  nginx already running' }

# Laravel scheduler: clan season rollover, invite rewards, PvP activity, game events.
$schedulerUp = $false
if (Test-Path $pids) {
    foreach ($line in Get-Content $pids) {
        $parts = $line -split ' ', 2
        if ($parts.Count -eq 2 -and $parts[1] -eq 'scheduler' -and (Get-Process -Id ([int]$parts[0]) -ErrorAction SilentlyContinue)) { $schedulerUp = $true }
    }
}
if (-not $schedulerUp) {
    Start-Service2 'scheduler' (Join-Path $php 'php.exe') "-c `"$php\php.ini`" artisan schedule:work" (Join-Path $ws 'server') -Redirect
} else { Write-Host '[skip]  scheduler already running' }

if (-not $NoNode) {
    # Node services start only once they exist in the workspace.
    if ((Test-Path (Join-Path $ws 'pvp-server\index.js')) -and -not (Test-Port 3000)) { Start-Service2 'pvp-server' 'node' 'index.js' (Join-Path $ws 'pvp-server') -Redirect }
    if ((Test-Path (Join-Path $ws 'socket-proxy\index.js')) -and -not (Test-Port 3010)) { Start-Service2 'socket-proxy' 'node' 'index.js' (Join-Path $ws 'socket-proxy') -Redirect }
}

Start-Sleep -Seconds 4
foreach ($s in @(@('MySQL',3307),@('Nginx',8080),@('Mailpit',8026),@('PvP',3000),@('WS-Proxy',3010))) {
    $state = if (Test-Port $s[1]) { 'UP' } else { 'DOWN' }
    Write-Host ("  {0,-8} {1,-5} :{2}" -f $s[0], $state, $s[1])
}
