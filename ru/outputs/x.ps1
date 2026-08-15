#Requires -RunAsAdministrator
$v='Win-Sandbox'
Connect-VMNetworkAdapter $v -SwitchName 'Default Switch'
Enable-VMIntegrationService $v -Name 'Guest Service Interface'
if((Get-VM $v).State-eq'Off'){Start-VM $v|Out-Null}
$src="$HOME\Documents\Codex\2026-08-09\ru\outputs\win-tools.ps1"
$ok=$false
foreach($n in 1..12){
  try{Copy-VMFile $v $src 'C:\t.ps1' -FileSource Host -CreateFullPath -Force;$ok=$true;break}catch{Start-Sleep 5}
}
if(!$ok){throw 'Guest copy failed.'}
Write-Host 'Copied C:\t.ps1' -ForegroundColor Green
