# Genjutsu local development environment - stop the services started by start.ps1.
# Only PIDs recorded in runtime\pids.txt are stopped; other software is never touched.
$root  = Split-Path -Parent $MyInvocation.MyCommand.Path
$rt    = Join-Path $root 'runtime'
$pids  = Join-Path $rt 'pids.txt'
$nginx = Join-Path $rt 'nginx-1.30.5'

# Graceful shutdowns first
if (Test-Path (Join-Path $nginx 'nginx.exe')) {
    & (Join-Path $nginx 'nginx.exe') -p "$nginx" -c "$root\nginx\nginx.conf" -s quit 2>$null
}
$rootPwFile = Join-Path $root 'secrets\mysql-root.txt'
$mysqladmin = Join-Path $rt 'mysql-8.4.11-winx64\bin\mysqladmin.exe'
if ((Test-Path $rootPwFile) -and (Test-Path $mysqladmin)) {
    $pw = (Get-Content $rootPwFile -Raw).Trim()
    & $mysqladmin --host=127.0.0.1 --port=3307 -uroot "--password=$pw" shutdown 2>$null
}
Start-Sleep -Seconds 2

if (Test-Path $pids) {
    foreach ($line in Get-Content $pids) {
        $id, $name = $line -split ' ', 2
        $proc = Get-Process -Id ([int]$id) -ErrorAction SilentlyContinue
        if ($proc) {
            Write-Host "[stop] $name (pid $id)"
            # /T also stops child processes (e.g. nginx workers)
            & taskkill.exe /PID $id /T /F | Out-Null
        }
    }
    Remove-Item $pids
}
Write-Host 'Stopped.'
