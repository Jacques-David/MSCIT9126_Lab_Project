#Requires -RunAsAdministrator
$v='Win-Sandbox';Connect-VMNetworkAdapter $v -SwitchName 'Default Switch';Enable-VMIntegrationService $v -Name 'Guest Service Interface'
$p="$HOME\Documents\Codex\2026-08-09\ru\outputs\reg.ps1";$ok=$false
foreach($n in 1..12){try{Copy-VMFile $v $p 'C:\reg.ps1' -FileSource Host -CreateFullPath -Force;$ok=$true;break}catch{Start-Sleep 5}}
if(!$ok){throw 'Copy failed'};Write-Host 'Copied C:\reg.ps1' -ForegroundColor Green

