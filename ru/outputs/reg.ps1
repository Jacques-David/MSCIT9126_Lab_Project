#Requires -RunAsAdministrator
$t='C:\Tools';$ProgressPreference='SilentlyContinue'
iwr 'https://downloads.sourceforge.net/project/regshot/regshot/1.9.0/Regshot-1.9.0.7z' -o "$t\regshot.7z" -UseBasicParsing
New-Item -ItemType Directory -Force "$t\RegShot"|Out-Null
tar.exe -xf "$t\regshot.7z" -C "$t\RegShot"
$e=gci "$t\RegShot" -r *.exe
if(!$e){throw 'RegShot extraction failed'}
$e|% FullName
Write-Host 'REGSHOT COMPLETE' -ForegroundColor Green

