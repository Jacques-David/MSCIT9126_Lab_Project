#Requires -RunAsAdministrator
#Requires -Modules Hyper-V

$ErrorActionPreference = 'Stop'
$vmName = 'Kali-Analyst'
$switchName = 'Default Switch'
$source = 'C:\Users\damin\Documents\Codex\2026-08-09\ru\outputs\provision-kali-tools.sh'
$destination = '/home/kali/provision-kali-tools.sh'

if (-not (Get-VM -Name $vmName -ErrorAction SilentlyContinue)) {
    throw "VM not found: $vmName"
}
if (-not (Get-VMSwitch -Name $switchName -ErrorAction SilentlyContinue)) {
    throw "Hyper-V switch not found: $switchName"
}

Connect-VMNetworkAdapter -VMName $vmName -SwitchName $switchName
if ((Get-VM -Name $vmName).State -eq 'Off') {
    Start-VM -Name $vmName | Out-Null
}

Write-Host 'Kali now has temporary internet access for software installation.' -ForegroundColor Yellow
Write-Host 'Waiting briefly for Kali Guest Services...'
Start-Sleep -Seconds 25
try {
    Copy-VMFile -Name $vmName -SourcePath $source -DestinationPath $destination -FileSource Host -CreateFullPath
    Write-Host "Provisioning script copied to $destination" -ForegroundColor Green
} catch {
    Write-Warning "Guest Services could not copy the file yet: $($_.Exception.Message)"
    Write-Host 'Use the copy/paste fallback shown in Codex.'
}
Read-Host 'Press Enter to close'
