#Requires -RunAsAdministrator
$v='Win-Sandbox'
$s=Get-VMSnapshot $v -Name 'Clean - Tools Installed v2'
Restore-VMSnapshot $s -Confirm:$false
Start-VM $v|Out-Null
Start-Process "$env:windir\System32\vmconnect.exe" -ArgumentList localhost,$v
Write-Host 'Lab 4 VM started.' -ForegroundColor Green
