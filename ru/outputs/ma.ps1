#Requires -RunAsAdministrator
$v='Win-Sandbox';$n='Lab4 - Memory After Execution'
Set-VM $v -CheckpointType Standard
if(!(Get-VMSnapshot $v -Name $n -ErrorAction SilentlyContinue)){
  Checkpoint-VM $v -SnapshotName $n
}
Write-Host 'AFTER-EXECUTION MEMORY STATE SAVED' -ForegroundColor Green
