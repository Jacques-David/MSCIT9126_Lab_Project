#Requires -RunAsAdministrator
$x='Win-Sandbox';Connect-VMNetworkAdapter $x -SwitchName MalwareLab-HostOnly
Stop-VM $x -TurnOff -Force -ErrorAction SilentlyContinue
Checkpoint-VM $x -SnapshotName 'Clean - Tools Installed v2'
Write-Host 'Updated clean snapshot created.' -ForegroundColor Green
