# Points automobiledesk.com at this computer (hosts file) so the demo opens at http://automobiledesk.com
# Run setup-domain.bat (asks for administrator rights once). Use "setup-domain.bat remove" to undo.
param([switch]$Remove)

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
  $argList = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
  if ($Remove) { $argList += ' -Remove' }
  Start-Process powershell -Verb RunAs -ArgumentList $argList
  exit
}

$hosts = "$env:SystemRoot\System32\drivers\etc\hosts"
$marker = '# BizSensAi Support Hub demo'
$entry = '127.0.0.1 automobiledesk.com www.automobiledesk.com'
$lines = Get-Content -Path $hosts

if ($Remove) {
  $lines | Where-Object { $_ -ne $marker -and $_ -ne $entry } | Set-Content -Path $hosts -Encoding ascii
  Write-Host 'Removed automobiledesk.com from this computer.'
} elseif ($lines -contains $entry) {
  Write-Host 'automobiledesk.com already points to this computer.'
} else {
  Add-Content -Path $hosts -Value "`r`n$marker`r`n$entry" -Encoding ascii
  Write-Host 'automobiledesk.com now points to this computer.'
}
ipconfig /flushdns | Out-Null
Start-Sleep -Seconds 3
