#Requires -RunAsAdministrator
Connect-VMNetworkAdapter Kali-Analyst -SwitchName 'Default Switch'
Start-VM Kali-Analyst -ErrorAction SilentlyContinue
Get-VMNetworkAdapter Kali-Analyst|Select-Object VMName,SwitchName
vmconnect localhost Kali-Analyst
