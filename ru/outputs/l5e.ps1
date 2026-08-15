$ErrorActionPreference='Stop';$ProgressPreference='SilentlyContinue'
$d=Join-Path $PSScriptRoot 'Lab5_Substitute_Evidence';New-Item -ItemType Directory -Force $d|Out-Null
$u='http://192.168.56.10:8084'
foreach($n in 'evidence.dd','evidence.sha256','mmls.txt','file_listing.txt','deleted_listing.txt','bodyfile.txt','timeline.csv','recovered_deleted_credentials.txt','foremost.txt','carved_files.txt','lab5-hashes.txt'){
  try{iwr "$u/$n" -OutFile (Join-Path $d $n)}catch{Write-Warning "$n unavailable"}
}
Get-ChildItem $d -File|Where-Object Name -ne 'host-hashes.csv'|Get-FileHash -Algorithm SHA256|Export-Csv (Join-Path $d 'host-hashes.csv') -NoTypeInformation
Write-Host 'LAB5 SUBSTITUTE EVIDENCE COPIED' -ForegroundColor Green
