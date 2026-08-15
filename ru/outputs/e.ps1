$ErrorActionPreference='Stop'
$d=Join-Path $PSScriptRoot 'Lab4_Evidence'
New-Item -ItemType Directory -Force $d|Out-Null
$u='http://192.168.56.20:8080'
$f=@{
  'baseline.pml'='baseline.pml'
  'sim_sample.py'='sample/sim_sample.py'
  'console.txt'='sample/console.txt'
  'sha256.txt'='sample/sha256.txt'
  'registry.txt'='sample/registry.txt'
}
foreach($n in $f.Keys){
  Write-Host "Copying $n..."
  Invoke-WebRequest "$u/$($f[$n])" -OutFile (Join-Path $d $n)
}
$files=Get-ChildItem $d -File|Where-Object Name -ne 'evidence-hashes.csv'
$files|Get-FileHash -Algorithm SHA256|Export-Csv (Join-Path $d 'evidence-hashes.csv') -NoTypeInformation
Write-Host 'LAB 4 EVIDENCE COPIED' -ForegroundColor Green
