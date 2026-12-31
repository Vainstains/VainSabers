#Requires -Version 5.1
<#
.SYNOPSIS
    Build VainSabers for multiple Beat Saber versions.

.DESCRIPTION
    Calls `dotnet publish` once per GameVersion, passing both GameVersion and
    BeatSaberDir as MSBuild properties so you do NOT need to edit
    VainSabers.csproj.user between builds.

    GameVersion selects the manifest version and dependencies.
    BeatSaberDir must point at the root Beat Saber folder for that version
      (contains Beat Saber_Data/Managed and Plugins).

.PARAMETER Versions
    List of game versions to build. Defaults to all three supported versions.

.PARAMETER BSInstancesDir
    Folder that contains one sub-folder per version (BSManager default).
    Defaults to BSManager/BSInstances under your home directory.

.PARAMETER Configuration
    Release or Debug.

.PARAMETER OutputRoot
    Where to copy versioned zips. Defaults to ./ReleaseVers.

.EXAMPLE
    .\BuildAll.ps1
    # builds 1.40.8, 1.44.1 and 1.47.0 using BSManager layout

.EXAMPLE
    .\BuildAll.ps1 -Versions @("1.40.8") -Configuration Debug -BSInstancesDir "D:\BeatSaber\Vanilla"

.EXAMPLE
    # single version without the script:
    dotnet publish VainSabers -c Release -p:GameVersion=1.44.1 -p:BeatSaberDir="C:/Users/dbasp/BSManager/BSInstances/1.44.1"
#>
[CmdletBinding()]
param(
    [ValidateSet("1.40.8", "1.44.1", "1.47.0")][string[]]$Versions = @("1.40.8", "1.44.1", "1.47.0"),
    [string]$BSInstancesDir = (Join-Path $HOME "BSManager/BSInstances"),
    [ValidateSet("Release","Debug")][string]$Configuration = "Release",
    [string]$OutputRoot = ""
)

$ErrorActionPreference = "Stop"
$repoRoot = $PSScriptRoot
$proj = Join-Path $repoRoot "VainSabers\VainSabers.csproj"

if (-not (Test-Path $proj)) {
    Write-Error "Could not find $proj"
    exit 1
}

if ([string]::IsNullOrWhiteSpace($OutputRoot)) {
    $OutputRoot = Join-Path $repoRoot "ReleaseVers"
}
New-Item -ItemType Directory -Force -Path $OutputRoot | Out-Null

foreach ($ver in $Versions) {
    $bsDir = Join-Path $BSInstancesDir $ver

    # Allow BSInstancesDir to be a single game dir (no version subfolder)
    if ($Versions.Count -eq 1 -and (Test-Path (Join-Path $BSInstancesDir "Beat Saber_Data"))) {
        $bsDir = $BSInstancesDir
    }

    if (-not (Test-Path $bsDir)) {
        throw "[$ver] BeatSaberDir not found: $bsDir (set -BSInstancesDir or install that version via BSManager/Steam)."
    }
    if (-not (Test-Path (Join-Path $bsDir "Beat Saber_Data\Managed\Main.dll"))) {
        throw "[$ver] Main.dll not found under $bsDir."
    }

    Write-Host "`n=== Building $ver ($Configuration) against $bsDir ===" -ForegroundColor Cyan

    # Refuse a mismatched install instead of generating an incorrectly labelled build.
    $versionFile = Join-Path $bsDir "BeatSaberVersion.txt"
    if (Test-Path $versionFile) {
        $installedVersion = (Get-Content $versionFile -Raw).Trim().Split('_')[0]
        if ($installedVersion -ne $ver) {
            throw "Requested $ver but $bsDir contains Beat Saber $installedVersion."
        }
    }

    $args = @(
        "publish", $proj,
        "-c", $Configuration,
        "-r", "win-x64",
        "-p:GameVersion=$ver",
        "-p:BeatSaberDir=$bsDir",
        "-p:DisableCopyToGame=true",
        "-p:DisableZipRelease=$($Configuration -ne 'Release')"
    )
    Write-Host "dotnet $($args -join ' ')" -ForegroundColor DarkGray
    & dotnet @args
    if ($LASTEXITCODE -ne 0) {
        throw "Build failed for $ver (exit $LASTEXITCODE)"
    }

    # Outputs and intermediate files are isolated by GameVersion in Directory.Build.props.
    $versionOutput = Join-Path $repoRoot "VainSabers/bin/$ver/$Configuration"
    if ($Configuration -eq "Debug") {
        Write-Host "  Debug output: $versionOutput" -ForegroundColor Green
        continue
    }

    $zip = Get-ChildItem -Recurse -Filter "*.zip" -Path $versionOutput |
        Where-Object { $_.BaseName -match "-bs$([regex]::Escape($ver))(-|$)" } |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $zip) {
        throw "Build succeeded but no release zip found for $ver in $versionOutput."
    }
    $dest = Join-Path $OutputRoot $zip.Name
    Copy-Item $zip.FullName $dest -Force
    Write-Host "  -> Copied $($zip.Name) to $dest" -ForegroundColor Green
}

Write-Host "Done. Versioned outputs in $OutputRoot" -ForegroundColor Cyan
Get-ChildItem $OutputRoot -ErrorAction SilentlyContinue | Format-Table Name, Length, LastWriteTime
