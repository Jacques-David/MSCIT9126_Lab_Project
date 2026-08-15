#Requires -RunAsAdministrator
$v='Win-Sandbox'
Connect-VMNetworkAdapter $v -SwitchName MalwareLab-HostOnly
if((Get-VM $v).State-ne'Off'){Stop-VM $v -TurnOff -Force}
if(!(Get-VMSnapshot $v -Name 'Clean - Tools Installed' -ErrorAction SilentlyContinue)){
  Checkpoint-VM $v -SnapshotName 'Clean - Tools Installed'
}
Write-Host 'Windows isolated; clean snapshot created.' -ForegroundColor Green
