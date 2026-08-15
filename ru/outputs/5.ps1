#Requires -RunAsAdministrator
$py=(Get-ChildItem 'C:\Program Files' -Filter python.exe -Recurse -ErrorAction Stop|Select-Object -First 1).FullName
if(!(Get-NetFirewallRule -DisplayName LabEvidenceServer -ErrorAction SilentlyContinue)){
  New-NetFirewallRule -DisplayName LabEvidenceServer -Direction Inbound -Protocol TCP -LocalPort 8080 -Action Allow|Out-Null
}
Set-Location C:\
Write-Host 'EVIDENCE SERVER READY - leave this window open' -ForegroundColor Green
& $py -m http.server 8080 --bind 192.168.56.20
