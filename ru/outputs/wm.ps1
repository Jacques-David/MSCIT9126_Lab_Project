#Requires -RunAsAdministrator
$v='Win-Sandbox'
if((Get-VM $v).State -ne 'Off'){Stop-VM $v -TurnOff -Force}
Set-VMMemory $v -DynamicMemoryEnabled $true -MinimumBytes 1GB -StartupBytes 2GB -MaximumBytes 3GB -Buffer 10
Start-VM $v
vmconnect localhost $v
