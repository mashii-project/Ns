# Restart the local pvp-server (dev), logs in devenv/logs.
$ws = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$p = Get-NetTCPConnection -LocalPort 3000 -State Listen -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty OwningProcess
if ($p) { Stop-Process -Id $p -Force; Start-Sleep -Milliseconds 500 }
Start-Process -FilePath node -ArgumentList 'index.js' -WorkingDirectory "$ws\pvp-server" -WindowStyle Hidden `
  -RedirectStandardOutput "$ws\devenv\logs\pvp-server.out.log" -RedirectStandardError "$ws\devenv\logs\pvp-server.err.log"
Start-Sleep -Seconds 1
(Invoke-WebRequest http://127.0.0.1:3000/health -UseBasicParsing).Content
