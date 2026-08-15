$ErrorActionPreference='Stop'
$d=Join-Path $PSScriptRoot 'Network_Evidence'
New-Item -ItemType Directory -Force $d|Out-Null
$u='http://192.168.56.10:8081'
foreach($n in 'network_lab.pcap','network-simulator.log','network_summary.tsv','network_hashes.txt'){
  Write-Host "Copying $n..."
  Invoke-WebRequest "$u/$n" -OutFile (Join-Path $d $n)
}
$f=Get-ChildItem $d -File|Where-Object Name -ne 'host-hashes.csv'
$f|Get-FileHash -Algorithm SHA256|Export-Csv (Join-Path $d 'host-hashes.csv') -NoTypeInformation
Write-Host 'NETWORK EVIDENCE COPIED' -ForegroundColor Green
