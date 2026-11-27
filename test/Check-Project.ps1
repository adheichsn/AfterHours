# Run from PowerShell: powershell -NoProfile -File .\tests\Check-Project.ps1
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
function Invoke-Checked($Tool, [string[]]$Arguments) {
    & $Tool @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Tool failed: $LASTEXITCODE" }
}
$project = Get-Content default.project.json -Raw | ConvertFrom-Json
if (-not $project.tree.'$ignoreUnknownInstances') { throw 'Root protection missing' }
$services = @($project.tree.PSObject.Properties.Name | Where-Object { -not $_.StartsWith('$') } | Sort-Object)
if (($services -join ',') -ne 'ReplicatedStorage,ServerScriptService,StarterPlayer') { throw 'Unexpected mapped service' }
New-Item -ItemType Directory -Force build | Out-Null
Invoke-Checked rojo @('sourcemap','default.project.json','--output','sourcemap.json')
Invoke-Checked rojo @('build','default.project.json','--output','build/AFTERHOURS_CODE_ONLY.rbxlx')
Invoke-Checked stylua @('--check','src')
Invoke-Checked selene @('src')
Write-Host '[AFTERHOURS] Tool checks passed. CODE_ONLY build is not the playable map.'
