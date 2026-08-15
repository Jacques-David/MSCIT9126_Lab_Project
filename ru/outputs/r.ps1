#Requires -RunAsAdministrator
$ErrorActionPreference='Stop';$ProgressPreference='SilentlyContinue';$t='C:\Tools'
Invoke-WebRequest 'https://sourceforge.net/projects/regshot/files/latest/download' -OutFile "$t\regshot.7z" -UseBasicParsing
New-Item -ItemType Directory -Force "$t\RegShot"|Out-Null
tar.exe -xf "$t\regshot.7z" -C "$t\RegShot"
$q=Invoke-RestMethod 'https://api.github.com/repos/mandiant/flare-fakenet-ng/releases/latest'
$a=$q.assets|Where-Object name -Match '\.zip$'|Select-Object -First 1
Invoke-WebRequest $a.browser_download_url -OutFile "$t\fakenet.zip" -UseBasicParsing
Expand-Archive "$t\fakenet.zip" "$t\FakeNet-NG" -Force
Add-MpPreference -ExclusionPath "$t\FakeNet-NG" -ErrorAction SilentlyContinue
$q=Invoke-RestMethod 'https://api.github.com/repos/Velocidex/WinPmem/releases/latest'
$a=$q.assets|Where-Object name -Match 'go-winpmem.*signed\.exe$'|Select-Object -First 1
Invoke-WebRequest $a.browser_download_url -OutFile "$t\WinPmem.exe" -UseBasicParsing
Write-Host 'WINDOWS TOOLS COMPLETE' -ForegroundColor Green
