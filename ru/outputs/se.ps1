$ErrorActionPreference='Stop'
$d=Join-Path $PSScriptRoot 'Static_Evidence'
New-Item -ItemType Directory -Force $d|Out-Null
$u='http://192.168.56.10:8082'
foreach($n in 'sim_sample.py','sim_sample.yar','static-analysis.txt','yara-results.txt','static-hashes.txt'){
  iwr "$u/$n" -OutFile (Join-Path $d $n)
}
Get-ChildItem $d -File|Where-Object Name -ne 'host-hashes.csv'|Get-FileHash -Algorithm SHA256|Export-Csv (Join-Path $d 'host-hashes.csv') -NoTypeInformation
Write-Host 'STATIC EVIDENCE COPIED' -ForegroundColor Green
