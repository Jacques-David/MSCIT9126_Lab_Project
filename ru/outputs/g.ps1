#Requires -RunAsAdministrator
$v='Kali-Analyst'
Stop-VM $v -TurnOff -Force -ErrorAction SilentlyContinue
Get-VMNetworkAdapter $v -ErrorAction SilentlyContinue|Remove-VMNetworkAdapter
Add-VMNetworkAdapter $v -SwitchName MalwareLab-HostOnly -Name LabNIC
Start-VM $v|Out-Null
Start-Process "$env:windir\System32\vmconnect.exe" -ArgumentList localhost,$v
Write-Host 'Kali network adapter repaired.' -ForegroundColor Green
