$u='http://192.168.56.1:8000'
New-Item -ItemType Directory -Force C:\sample|Out-Null
Invoke-WebRequest "$u/sim_sample.py" -OutFile C:\sample\sim_sample.py -UseBasicParsing
Invoke-WebRequest "$u/lab4.ps1" -OutFile C:\lab4.ps1 -UseBasicParsing
Invoke-WebRequest "$u/winpmem_mini_x64_rc2.exe" -OutFile C:\Tools\winpmem_mini_x64_rc2.exe -UseBasicParsing
& C:\lab4.ps1
