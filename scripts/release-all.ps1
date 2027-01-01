[CmdletBinding()]
param(
    [ValidateSet("build", "package", "status", "menu")]
    [string]$Action = "menu",
    [string]$Version = "",
    [string]$AndroidNdk = "",
    [string]$OutputDirectory = "build/artifacts",
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$ProjectDirectory = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot ".."))
$BuildScript = Join-Path $PSScriptRoot "build-release.ps1"
$PackageScript = Join-Path $PSScriptRoot "package-artifacts.ps1"

function Show-Menu {
    Write-Host "SweetEditor Android Release"
    Write-Host "1. Build Android native libraries"
    Write-Host "2. Package Android release"
    Write-Host "3. Show Android artifact status"
    Write-Host "0. Exit"
}
function Show-Status {
    foreach ($Abi in @("arm64-v8a", "x86_64")) {
        $Path = Join-Path (Join-Path (Join-Path $ProjectDirectory "prebuilt/android") $Abi) "libsweeteditor.so"
        if (Test-Path -LiteralPath $Path -PathType Leaf) {
            $Item = Get-Item -LiteralPath $Path
            Write-Host "$Abi : $($Item.Length) bytes : $Path"
        } else {
            Write-Host "$Abi : missing"
        }
    }
}
function Invoke-Build {
    $Arguments = @("-BuildDirectory", "build/android", "-OutputDirectory", "prebuilt")
    if (-not [string]::IsNullOrWhiteSpace($AndroidNdk)) { $Arguments += @("-AndroidNdk", $AndroidNdk) }
    & $BuildScript @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Android native build failed." }
}
function Invoke-Package {
    if ([string]::IsNullOrWhiteSpace($Version)) { throw "-Version is required for package action." }
    $Arguments = @("-Version", $Version, "-OutputDirectory", $OutputDirectory)
    if ($Force) { $Arguments += "-Force" }
    & $PackageScript @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Android package generation failed." }
}
switch ($Action) {
    "build" { Invoke-Build }
    "package" { Invoke-Package }
    "status" { Show-Status }
    "menu" {
        do {
            Show-Menu
            $Choice = Read-Host "Select action"
            switch ($Choice) {
                "1" { Invoke-Build }
                "2" { Invoke-Package }
                "3" { Show-Status }
                "0" { break }
                default { Write-Host "Unknown selection." }
            }
        } while ($Choice -ne "0")
    }
}
