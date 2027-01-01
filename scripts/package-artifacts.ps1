[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$Version,
    [string]$PrebuiltSourceDirectory = "prebuilt",
    [string]$HeadersSourceDirectory = "include",
    [string]$OutputDirectory = "build/artifacts",
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$ProjectDirectory = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot ".."))
function Resolve-ProjectPath([string]$Path) {
    if ([System.IO.Path]::IsPathRooted($Path)) { return $Path }
    return [System.IO.Path]::GetFullPath((Join-Path $ProjectDirectory $Path))
}
$Prebuilt = Resolve-ProjectPath $PrebuiltSourceDirectory
$Headers = Resolve-ProjectPath $HeadersSourceDirectory
$Output = Resolve-ProjectPath $OutputDirectory
if (-not (Test-Path -LiteralPath (Join-Path $Headers "sweeteditor") -PathType Container)) { throw "Public headers not found." }
foreach ($Abi in @("arm64-v8a", "x86_64")) {
    $Library = Join-Path (Join-Path (Join-Path $Prebuilt "android") $Abi) "libsweeteditor.so"
    if (-not (Test-Path -LiteralPath $Library -PathType Leaf)) { throw "Missing Android $Abi library: $Library" }
}
New-Item -ItemType Directory -Force -Path $Output | Out-Null
$Archive = Join-Path $Output "SweetEditor-$Version-android.zip"
if ((Test-Path -LiteralPath $Archive) -and -not $Force) { throw "Archive already exists. Pass -Force to overwrite." }
$Temp = Join-Path ([System.IO.Path]::GetTempPath()) ([Guid]::NewGuid().ToString("N"))
$PackageRoot = Join-Path $Temp "SweetEditor-$Version-android"
try {
    New-Item -ItemType Directory -Force -Path (Join-Path $PackageRoot "include"), (Join-Path $PackageRoot "android") | Out-Null
    Copy-Item -LiteralPath (Join-Path $Headers "sweeteditor") -Destination (Join-Path $PackageRoot "include") -Recurse
    foreach ($Abi in @("arm64-v8a", "x86_64")) {
        $AbiDirectory = Join-Path (Join-Path $PackageRoot "android") $Abi
        New-Item -ItemType Directory -Force -Path $AbiDirectory | Out-Null
        Copy-Item -LiteralPath (Join-Path (Join-Path (Join-Path $Prebuilt "android") $Abi) "libsweeteditor.so") -Destination $AbiDirectory
    }
    foreach ($File in @("LICENSE", "README.md")) {
        $Source = Join-Path $ProjectDirectory $File
        if (Test-Path -LiteralPath $Source -PathType Leaf) { Copy-Item -LiteralPath $Source -Destination $PackageRoot }
    }
    $Metadata = [ordered]@{ name = "SweetEditor"; version = $Version; platform = "android"; abis = @("arm64-v8a", "x86_64") }
    $Metadata | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $PackageRoot "release.json") -Encoding utf8
    if (Test-Path -LiteralPath $Archive) { Remove-Item -LiteralPath $Archive -Force }
    Compress-Archive -Path $PackageRoot -DestinationPath $Archive -CompressionLevel Optimal
    Write-Host "Created $Archive"
}
finally {
    if (Test-Path -LiteralPath $Temp) { Remove-Item -LiteralPath $Temp -Recurse -Force }
}
