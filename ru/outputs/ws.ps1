#Requires -RunAsAdministrator
$v='Win-Sandbox'
Connect-VMNetworkAdapter $v -SwitchName MalwareLab-HostOnly
Start-VM $v -ErrorAction SilentlyContinue
vmconnect localhost $v
