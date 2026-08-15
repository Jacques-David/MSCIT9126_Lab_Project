#Requires -RunAsAdministrator
$v='Kali-Analyst'
Connect-VMNetworkAdapter $v -SwitchName MalwareLab-HostOnly
if((Get-VM $v).State -eq 'Off'){Start-VM $v|Out-Null}
Start-Process "$env:windir\System32\vmconnect.exe" -ArgumentList localhost,$v
Write-Host 'Kali started on the isolated switch.' -ForegroundColor Green
