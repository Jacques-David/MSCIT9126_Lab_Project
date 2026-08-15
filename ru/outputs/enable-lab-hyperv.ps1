$ErrorActionPreference = 'Stop'

$features = @(
    'Microsoft-Hyper-V-All',
    'VirtualMachinePlatform'
)

foreach ($feature in $features) {
    Write-Host "Enabling $feature..."
    Enable-WindowsOptionalFeature -Online -FeatureName $feature -All -NoRestart
}

Write-Host ''
Write-Host 'Hyper-V prerequisites enabled. Restart Windows before continuing.' -ForegroundColor Green
Read-Host 'Press Enter to close'
