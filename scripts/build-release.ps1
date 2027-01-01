[CmdletBinding()]
param(
    [string]$BuildDirectory = "build/android",
    [string]$OutputDirectory = "prebuilt",
    [string]$AndroidNdk = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$ProjectDirectory = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot ".."))

if ([string]::IsNullOrWhiteSpace($AndroidNdk)) {
    $AndroidNdk = $env:ANDROID_NDK
    if ([string]::IsNullOrWhiteSpace($AndroidNdk)) { $AndroidNdk = $env:ANDROID_NDK_HOME }
    if ([string]::IsNullOrWhiteSpace($AndroidNdk)) { $AndroidNdk = $env:ANDROID_NDK_ROOT }
}
if ([string]::IsNullOrWhiteSpace($AndroidNdk) -or -not (Test-Path -LiteralPath $AndroidNdk -PathType Container)) {
    throw "Pass -AndroidNdk or set ANDROID_NDK/ANDROID_NDK_HOME/ANDROID_NDK_ROOT."
}
if (-not (Get-Command cmake -ErrorAction SilentlyContinue)) { throw "cmake is required." }

$BuildRoot = if ([System.IO.Path]::IsPathRooted($BuildDirectory)) { $BuildDirectory } else { Join-Path $ProjectDirectory $BuildDirectory }
$OutputRoot = if ([System.IO.Path]::IsPathRooted($OutputDirectory)) { $OutputDirectory } else { Join-Path $ProjectDirectory $OutputDirectory }
$Toolchain = Join-Path $AndroidNdk "build/cmake/android.toolchain.cmake"
$StripTool = Join-Path $AndroidNdk "toolchains/llvm/prebuilt/windows-x86_64/bin/llvm-strip.exe"
if (-not (Test-Path -LiteralPath $StripTool -PathType Leaf)) { throw "NDK llvm-strip.exe not found: $StripTool" }

foreach ($Abi in @("arm64-v8a", "x86_64")) {
    $AbiBuild = Join-Path $BuildRoot $Abi
    $AbiOutput = Join-Path (Join-Path $OutputRoot "android") $Abi
    New-Item -ItemType Directory -Force -Path $AbiBuild, $AbiOutput | Out-Null

    $Arguments = @(
        "-S", $ProjectDirectory,
        "-B", $AbiBuild,
        "-DCMAKE_TOOLCHAIN_FILE=$Toolchain",
        "-DANDROID_ABI=$Abi",
        "-DANDROID_PLATFORM=android-21",
        "-DANDROID_STL=c++_static",
        "-DSWEETEDITOR_BUILD_SHARED=ON",
        "-DSWEETEDITOR_BUILD_STATIC=OFF",
        "-DSWEETEDITOR_BUILD_ANDROID_JNI=ON",
        "-DSWEETEDITOR_BUILD_TESTS=OFF",
        "-DCMAKE_BUILD_TYPE=Release"
    )
    & cmake @Arguments
    if ($LASTEXITCODE -ne 0) { throw "CMake configure failed for $Abi." }
    & cmake --build $AbiBuild --config Release --parallel
    if ($LASTEXITCODE -ne 0) { throw "CMake build failed for $Abi." }

    $Library = Get-ChildItem -Path $AbiBuild -Filter "libsweeteditor.so" -File -Recurse | Select-Object -First 1
    if ($null -eq $Library) { throw "libsweeteditor.so was not produced for $Abi." }
    $Destination = Join-Path $AbiOutput "libsweeteditor.so"
    Copy-Item -LiteralPath $Library.FullName -Destination $Destination -Force
    & $StripTool --strip-unneeded $Destination
    if ($LASTEXITCODE -ne 0) { throw "NDK strip failed for $Abi." }
    Write-Host "Built $Destination"
}
