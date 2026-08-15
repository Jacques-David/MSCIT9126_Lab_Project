#Requires -RunAsAdministrator
#Requires -Modules Hyper-V
$ErrorActionPreference='Stop'

$vm='Win-Sandbox'
$iso='D:\MalwareLab\Downloads\Win10-Enterprise-LTSC-2021-Eval-x64.iso'
$dir='D:\MalwareLab\VMs\Win-Sandbox'
$vhd="$dir\Win-Sandbox.vhdx"

Stop-VM $vm -TurnOff -Force -ErrorAction SilentlyContinue
Get-VMHardDiskDrive $vm -ErrorAction SilentlyContinue|Remove-VMHardDiskDrive
if(Test-Path $vhd){Move-Item $vhd "$vhd.failed-$(Get-Date -Format yyyyMMddHHmmss)"}
New-VHD $vhd -Dynamic -SizeBytes 40GB|Out-Null

$image=Mount-DiskImage $iso -PassThru
try{
  $letter=($image|Get-Volume).DriveLetter
  $wim="$letter`:\sources\install.wim"
  if(!(Test-Path $wim)){$wim="$letter`:\sources\install.esd"}
  if(!(Test-Path $wim)){throw 'Windows image not found in ISO.'}

  $disk=Mount-VHD $vhd -PassThru|Get-Disk
  try{
    Initialize-Disk $disk.Number -PartitionStyle GPT
    $efi=New-Partition $disk.Number -Size 100MB -GptType '{c12a7328-f81f-11d2-ba4b-00a0c93ec93b}' -AssignDriveLetter
    Format-Volume -Partition $efi -FileSystem FAT32 -NewFileSystemLabel SYSTEM -Confirm:$false|Out-Null
    New-Partition $disk.Number -Size 16MB -GptType '{e3c9e316-0b5c-4db8-817d-f92df00215ae}'|Out-Null
    $win=New-Partition $disk.Number -UseMaximumSize -AssignDriveLetter
    Format-Volume -Partition $win -FileSystem NTFS -NewFileSystemLabel Windows -Confirm:$false|Out-Null
    $target="$($win.DriveLetter):\"
    dism.exe /Apply-Image /ImageFile:$wim /Index:1 /ApplyDir:$target
    if($LASTEXITCODE){throw "DISM failed: $LASTEXITCODE"}
    bcdboot.exe "$target`Windows" /s "$($efi.DriveLetter):" /f UEFI
    if($LASTEXITCODE){throw "BCDBoot failed: $LASTEXITCODE"}
  }finally{
    Dismount-VHD $vhd -ErrorAction SilentlyContinue
  }
}finally{
  Dismount-DiskImage $iso -ErrorAction SilentlyContinue
}

Add-VMHardDiskDrive $vm -ControllerType SCSI -ControllerNumber 0 -ControllerLocation 0 -Path $vhd
Get-VMDvdDrive $vm -ErrorAction SilentlyContinue|Remove-VMDvdDrive
$boot=Get-VMHardDiskDrive $vm
Set-VMFirmware $vm -FirstBootDevice $boot -EnableSecureBoot On -SecureBootTemplate MicrosoftWindows
Connect-VMNetworkAdapter -VMName $vm -SwitchName MalwareLab-HostOnly
Start-VM $vm|Out-Null
Start-Process "$env:windir\System32\vmconnect.exe" -ArgumentList localhost,$vm
Write-Host 'Forced Windows installation completed.' -ForegroundColor Green
