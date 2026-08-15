#Requires -RunAsAdministrator
$v='Win-Sandbox';$p="$HOME\Documents\Codex\2026-08-09\ru\outputs\win-net.ps1"
Copy-VMFile $v $p 'C:\n.ps1' -FileSource Host -CreateFullPath -Force
Connect-VMNetworkAdapter $v -SwitchName MalwareLab-HostOnly
Connect-VMNetworkAdapter Kali-Analyst -SwitchName MalwareLab-HostOnly
Write-Host 'Both VMs isolated; copied C:\n.ps1' -ForegroundColor Green

