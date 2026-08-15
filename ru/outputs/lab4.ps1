#Requires -RunAsAdministrator
$ErrorActionPreference='Stop'
$p=(Get-ChildItem C:\Tools\ProcMon -Filter Procmon64.exe -Recurse|Select-Object -First 1).FullName
$r=(Get-ChildItem C:\Tools\RegShot -Filter *.exe -Recurse|Where-Object Name -Match 'regshot.*64'|Select-Object -First 1).FullName
$m='C:\Tools\winpmem_mini_x64_rc2.exe'
$py=(Get-ChildItem 'C:\Program Files' -Filter python.exe -Recurse -ErrorAction SilentlyContinue|Select-Object -First 1).FullName
if(!$p-or!$r-or!$py-or!(Test-Path $m)){throw 'A required lab tool is missing.'}

Start-Process $p -ArgumentList '/AcceptEula /Quiet /Minimized /BackingFile C:\baseline.pml'
Start-Process $r
Write-Host 'REGSHOT: set Output path C:\, then 1st shot > Shot' -ForegroundColor Yellow
Read-Host 'Press Enter when the 1st shot finishes'

Write-Host 'Capturing memory_before.raw...'
& $m C:\memory_before.raw

Write-Host 'Executing isolated teaching sample...' -ForegroundColor Yellow
& $py C:\sample\sim_sample.py|Tee-Object C:\sample\console.txt

& $p /Terminate
Write-Host 'REGSHOT: 2nd shot > Shot, choose HTML, Comment regshot_diff, then Compare' -ForegroundColor Yellow
Read-Host 'Press Enter after the comparison opens'

Write-Host 'Capturing memory_after.raw...'
& $m C:\memory_after.raw
Get-FileHash C:\sample\sim_sample.py -Algorithm SHA256|Format-List|Out-File C:\sample\sha256.txt
reg.exe query 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run' /v SystemHelper > C:\sample\registry.txt
Write-Host 'LAB 4 CAPTURE COMPLETE' -ForegroundColor Green
