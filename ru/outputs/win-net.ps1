#Requires -RunAsAdministrator
$n=(Get-NetAdapter|Where-Object Status -eq Up|Select-Object -First 1).Name
Set-NetIPInterface -InterfaceAlias $n -Dhcp Disabled
Get-NetIPAddress -InterfaceAlias $n -AddressFamily IPv4 -ErrorAction SilentlyContinue|Remove-NetIPAddress -Confirm:$false
New-NetIPAddress -InterfaceAlias $n -IPAddress 192.168.56.20 -PrefixLength 24|Out-Null
Set-DnsClientServerAddress -InterfaceAlias $n -ServerAddresses 192.168.56.10
Write-Host 'Windows IP: 192.168.56.20' -ForegroundColor Green

