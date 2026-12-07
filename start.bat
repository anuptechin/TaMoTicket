@echo off
setlocal
title BizSensAi Support Hub - starting
cd /d "%~dp0"

where node >nul 2>&1
if errorlevel 1 (
  echo [x] Node.js is not installed. Install it from https://nodejs.org and run this again.
  pause
  exit /b 1
)

rem Pick the address: automobiledesk.com when setup-domain.bat has been run, otherwise localhost.
rem Pick the port: 80 (no port in the address); if another program already uses 80, fall back to 4173.
for /f "delims=" %%a in ('powershell -NoProfile -Command "$h = Select-String -Path ($env:SystemRoot + '\System32\drivers\etc\hosts') -Pattern '^\s*127\.0\.0\.1\s+automobiledesk\.com' -Quiet; function Busy($p) { [bool](Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction SilentlyContinue) }; function Ours($p) { try { (Invoke-WebRequest -UseBasicParsing -TimeoutSec 2 ('http://127.0.0.1:' + $p + '/')).Content -match 'BizSensAi' } catch { $false } }; $port = 80; $run = 0; if (Busy 80) { if (Ours 80) { $run = 1 } else { $port = 4173; if (Busy 4173) { if (Ours 4173) { $run = 1 } else { $port = 4174 } } } }; if ($h) { 'APPHOST=automobiledesk.com' } else { 'APPHOST=localhost' }; 'PORT=' + $port; 'RUNNING=' + $run"') do set "%%a"

if "%PORT%"=="80" (set "URL=http://%APPHOST%") else (set "URL=http://%APPHOST%:%PORT%")

if "%RUNNING%"=="1" (
  echo BizSensAi Support Hub is already running at %URL%
  start "" "%URL%"
  exit /b 0
)

if not exist "node_modules\" (
  echo [1/3] Installing dependencies ^(first run only, needs internet^)...
  call npm install --no-audit --no-fund
  if errorlevel 1 goto :failed
)

rem Rebuild only when the build is missing or older than the source / settings.
powershell -NoProfile -Command "$d='dist\index.html'; if (-not (Test-Path $d)) { exit 1 }; $t=(Get-Item $d).LastWriteTime; $newer = Get-ChildItem -Recurse -File src,public,index.html,.env,vite.config.ts,tailwind.config.js -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -gt $t } | Select-Object -First 1; if ($newer) { exit 1 } else { exit 0 }"
if errorlevel 1 (
  echo [2/3] Building the app...
  call npm run build
  if errorlevel 1 goto :failed
) else (
  echo [2/3] Build is up to date.
)

echo [3/3] Starting servers...
start "BizSensAi AI helper" /min cmd /c "npx tsx server/index.ts"
start "BizSensAi Support Hub" /min cmd /c "npx vite preview --host 127.0.0.1 --port %PORT% --strictPort"

rem Wait up to 60 seconds for the web app to answer.
powershell -NoProfile -Command "for ($i=0; $i -lt 60; $i++) { try { Invoke-WebRequest -UseBasicParsing -TimeoutSec 2 'http://127.0.0.1:%PORT%/' | Out-Null; exit 0 } catch { Start-Sleep -Seconds 1 } }; exit 1"
if errorlevel 1 (
  echo [x] The web app did not start. Check the minimised "BizSensAi Support Hub" window for errors.
  pause
  exit /b 1
)

start "" "%URL%"
echo.
echo BizSensAi Support Hub is running at %URL%
if "%APPHOST%"=="localhost" echo Tip: run setup-domain.bat once to open it as http://automobiledesk.com instead.
echo Press Shift+D in the app for the Demo Director. Run stop.bat to stop.
ping -n 6 127.0.0.1 >nul
exit /b 0

:failed
echo.
echo [x] Something went wrong above. Fix it and run start.bat again.
pause
exit /b 1
