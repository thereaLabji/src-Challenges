$ErrorActionPreference = "Stop"
$ModuleDir = Join-Path $PSScriptRoot "magisk"
$OutDir = Join-Path $PSScriptRoot "dist"
$Stage = Join-Path $env:TEMP ("phantom-magisk-" + [guid]::NewGuid().ToString("N"))
$Zip = Join-Path $OutDir "Secrip-PHANTOM-0.3.0-dev-Magisk.zip"

if (-not (Test-Path (Join-Path $ModuleDir "module.prop"))) {
    throw "magisk/module.prop not found. Run this script from the Secrip-PHANTOM project directory."
}
New-Item -ItemType Directory -Force -Path $OutDir, $Stage | Out-Null
try {
    Get-ChildItem -LiteralPath $ModuleDir -Force | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $Stage -Recurse -Force
    }
    if (Test-Path $Zip) { Remove-Item -LiteralPath $Zip -Force }
    Compress-Archive -Path (Join-Path $Stage "*") -DestinationPath $Zip -CompressionLevel Optimal
    $listing = & tar -tf $Zip
    if ($LASTEXITCODE -ne 0) { throw "Could not inspect generated ZIP." }
    if ($listing -notcontains "module.prop") { throw "Invalid ZIP: module.prop is not at archive root." }
    Get-FileHash -Algorithm SHA256 -LiteralPath $Zip
    Write-Host "Created: $Zip" -ForegroundColor Green
    Write-Host "NOTE: This is a development module. Review its scripts before installing."
}
finally {
    if (Test-Path $Stage) { Remove-Item -LiteralPath $Stage -Recurse -Force }
}
