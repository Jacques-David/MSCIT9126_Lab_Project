#Requires -RunAsAdministrator
$ErrorActionPreference='Stop'
$ProgressPreference='SilentlyContinue'
$t='C:\Tools'
New-Item -ItemType Directory -Force $t|Out-Null
function Get-F($u,$o){Invoke-WebRequest $u -OutFile $o -UseBasicParsing}

Write-Host '[1/6] ProcMon'
Get-F 'https://download.sysinternals.com/files/ProcessMonitor.zip' "$t\procmon.zip"
Expand-Archive "$t\procmon.zip" "$t\ProcMon" -Force

Write-Host '[2/6] Python'
Get-F 'https://www.python.org/ftp/python/3.12.10/python-3.12.10-amd64.exe' "$t\python.exe"
Start-Process "$t\python.exe" -Wait -ArgumentList '/quiet InstallAllUsers=1 PrependPath=1 Include_test=0'

Write-Host '[3/6] Wireshark'
Get-F 'https://2.na.dl.wireshark.org/win64/all-versions/Wireshark-4.4.17-x64.exe' "$t\wireshark.exe"
Start-Process "$t\wireshark.exe" -Wait -ArgumentList '/S'

Write-Host '[4/6] RegShot'
$r=Invoke-RestMethod 'https://api.github.com/repos/Seabreg/Regshot/releases/latest'
$a=$r.assets|Where-Object name -Match '\.(zip|7z)$'|Select-Object -First 1
if(!$a){throw 'RegShot release archive not found.'}
Get-F $a.browser_download_url "$t\regshot.zip"
Expand-Archive "$t\regshot.zip" "$t\RegShot" -Force

Write-Host '[5/6] FakeNet-NG'
$r=Invoke-RestMethod 'https://api.github.com/repos/mandiant/flare-fakenet-ng/releases/latest'
$a=$r.assets|Where-Object name -Match '\.zip$'|Select-Object -First 1
if(!$a){throw 'FakeNet-NG release archive not found.'}
Get-F $a.browser_download_url "$t\fakenet.zip"
Expand-Archive "$t\fakenet.zip" "$t\FakeNet-NG" -Force
Add-MpPreference -ExclusionPath "$t\FakeNet-NG" -ErrorAction SilentlyContinue

Write-Host '[6/6] WinPmem memory acquisition'
$r=Invoke-RestMethod 'https://api.github.com/Velocidex/WinPmem/releases/latest'
$a=$r.assets|Where-Object name -Match 'winpmem.*\.exe$'|Select-Object -First 1
if(!$a){throw 'WinPmem executable not found.'}
Get-F $a.browser_download_url "$t\WinPmem.exe"

@(
  Get-ChildItem "$t\ProcMon" -Recurse -File
  Get-ChildItem "$t\RegShot" -Recurse -File
  Get-ChildItem "$t\FakeNet-NG" -Recurse -File
  Get-Item "$t\WinPmem.exe"
)|Get-FileHash -Algorithm SHA256|Export-Csv "$t\install-hashes.csv" -NoTypeInformation
Write-Host 'WINDOWS TOOLS COMPLETE' -ForegroundColor Green

