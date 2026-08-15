#Requires -RunAsAdministrator
#Requires -Modules Hyper-V

$ErrorActionPreference = 'Stop'
$vmName = 'Kali-Analyst'
$switchName = 'MalwareLab-HostOnly'

Connect-VMNetworkAdapter -VMName $vmName -SwitchName $switchName
Write-Host 'Kali-Analyst is isolated on MalwareLab-HostOnly.' -ForegroundColor Green
Write-Host 'No internet access is provided by this switch.'
Read-Host 'Press Enter to close'
