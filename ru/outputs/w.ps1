#Requires -RunAsAdministrator
#Requires -Modules Hyper-V
$ErrorActionPreference='Stop'

$iso='D:\MalwareLab\Downloads\Win10-Enterprise-LTSC-2021-Eval-x64.iso'
$url='https://software-download.microsoft.com/download/db/444969d5-f34g-4e03-ac9d-1f9786c69161/19044.1288.211006-0501.21h2_release_svc_refresh_CLIENT_LTSC_EVAL_x64FRE_en-us.iso'
$sha='E4AB2E3535BE5748252A8D5D57539A6E59BE8D6726345EE10E7AFD2CB89FEFB5'
$vm='Win-Sandbox'
$dir='D:\MalwareLab\VMs\Win-Sandbox'
$vhd="$dir\Win-Sandbox.vhdx"

Connect-VMNetworkAdapter -VMName Kali-Analyst -SwitchName MalwareLab-HostOnly
New-Item -ItemType Directory -Force -Path (Split-Path $iso),$dir|Out-Null

if(!(Test-Path $iso)){
  Write-Host 'Downloading official Windows 10 Enterprise LTSC evaluation ISO...'
  curl.exe -L --fail --retry 3 -o $iso $url
}
if((Get-FileHash $iso -Algorithm SHA256).Hash-ne$sha){
  throw 'Windows ISO hash check failed. The VM was not created.'
}

if(!(Get-VM $vm -ErrorAction SilentlyContinue)){
  New-VHD -Path $vhd -Dynamic -SizeBytes 40GB|Out-Null
  New-VM -Name $vm -Generation 2 -MemoryStartupBytes 4GB -VHDPath $vhd -SwitchName MalwareLab-HostOnly|Out-Null
  Set-VM -Name $vm -ProcessorCount 2 -AutomaticCheckpointsEnabled $false
  Set-VMFirmware -VMName $vm -EnableSecureBoot On -SecureBootTemplate MicrosoftWindows
  Add-VMDvdDrive -VMName $vm -Path $iso
  $dvd=Get-VMDvdDrive -VMName $vm
  Set-VMFirmware -VMName $vm -FirstBootDevice $dvd
}

Start-VM $vm -ErrorAction SilentlyContinue|Out-Null
Start-Process "$env:windir\System32\vmconnect.exe" -ArgumentList localhost,$vm
Write-Host 'Windows sandbox started on the isolated network.' -ForegroundColor Green
