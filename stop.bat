@echo off
setlocal
title BizSensAi Support Hub - stopping
cd /d "%~dp0"

rem Stops the web app (port 80, or 4173/4174 as fallback), dev server (5173) and AI helper (8787).
rem Only Node.js processes are stopped, so another program using one of these ports is never touched.
powershell -NoProfile -Command "$found = $false; foreach ($port in 80,4173,4174,5173,8787) { $ids = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique; foreach ($id in $ids) { $p = Get-Process -Id $id -ErrorAction SilentlyContinue; if ($p -and $p.ProcessName -eq 'node') { try { Stop-Process -Id $id -Force -ErrorAction Stop; Write-Host ('Stopped port ' + $port); $found = $true } catch {} } } }; if (-not $found) { Write-Host 'Nothing was running.' }"

echo BizSensAi Support Hub is stopped.
ping -n 4 127.0.0.1 >nul
exit /b 0
