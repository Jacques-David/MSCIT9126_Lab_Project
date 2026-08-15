#Requires -RunAsAdministrator
$u='http://192.168.56.1:8000'
New-Item -ItemType Directory -Force C:\sample|Out-Null
Invoke-WebRequest "$u/sim_sample.py" -OutFile C:\sample\sim_sample.py -UseBasicParsing
$py=(Get-ChildItem 'C:\Program Files' -Filter python.exe -Recurse|Select-Object -First 1).FullName
& $py C:\sample\sim_sample.py|Tee-Object C:\sample\network-console.txt
