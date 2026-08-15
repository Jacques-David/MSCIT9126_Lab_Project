#Requires -RunAsAdministrator
$v='Win-Sandbox'
$iso='D:\MalwareLab\Downloads\Win10-Enterprise-LTSC-2021-Eval-x64.iso'
Stop-VM $v -TurnOff -Force -ErrorAction SilentlyContinue
$d=Get-VMDvdDrive $v
if(!$d){$d=Add-VMDvdDrive $v -Path $iso -Passthru}else{$d=Set-VMDvdDrive $d -Path $iso -Passthru}
Set-VMFirmware $v -FirstBootDevice $d
Start-Process "$env:windir\System32\vmconnect.exe" -ArgumentList localhost,$v
