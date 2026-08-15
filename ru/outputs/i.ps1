#Requires -RunAsAdministrator
Connect-VMNetworkAdapter -VMName Kali-Analyst -SwitchName MalwareLab-HostOnly
Write-Host 'Kali isolated.' -ForegroundColor Green
