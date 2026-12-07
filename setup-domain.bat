@echo off
rem One-time setup: makes http://automobiledesk.com open the demo on this computer.
rem Asks for administrator rights. Run "setup-domain.bat remove" to undo.
if /i "%~1"=="remove" (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup-domain.ps1" -Remove
) else (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup-domain.ps1"
)
