#Requires -RunAsAdministrator
$v='Win-Sandbox';$n='Lab4 - Memory Before Execution'
Set-VM $v -CheckpointType Standard
if(!(Get-VMSnapshot $v -Name $n -ErrorAction SilentlyContinue)){
  Checkpoint-VM $v -SnapshotName $n
}
Write-Host 'BEFORE-EXECUTION MEMORY STATE SAVED' -ForegroundColor Green
