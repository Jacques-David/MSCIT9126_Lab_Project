#Requires -RunAsAdministrator
Connect-VMNetworkAdapter Win-Sandbox -SwitchName MalwareLab-HostOnly
Write-Host 'Windows internet disconnected.' -ForegroundColor Green
