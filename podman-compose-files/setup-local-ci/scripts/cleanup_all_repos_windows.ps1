# Script to remove all cloned repositories from IBMC-HCD-DPDE-SAPPHIRE-FITCONNECT organization
# Last updated: 2026-04-21

$ErrorActionPreference = "Stop"

# Load config
$configFile = "$PSScriptRoot\repos.conf"
if (-not (Test-Path $configFile)) {
    Write-Error "Config file not found: $configFile"
    exit 1
}

$BASE_URL = ""
$TARGET_PATH = ""
$REPOS = @()
$inReposList = $false

foreach ($line in Get-Content $configFile) {
    $line = $line.Trim()
    if ($line -eq "" -or $line.StartsWith("#")) { continue }
    if ($line.StartsWith("BASE_URL=")) {
        $BASE_URL = $line.Substring("BASE_URL=".Length).Trim()
    } elseif ($line.StartsWith("TARGET_PATH=")) {
        $TARGET_PATH = $line.Substring("TARGET_PATH=".Length).Trim()
    } elseif ($line -eq "CLEANUP_REPOS=") {
        $inReposList = $true
    } elseif ($inReposList) {
        if ($line -match "^[A-Z_]+=") { $inReposList = $false; continue }
        $REPOS += $line
    }
}

if ($TARGET_PATH -eq "") {
    $TARGET_PATH = (Get-Location).Path
}

Write-Host "WARNING: This will delete all cloned repositories!"
Write-Host "Target directory: $TARGET_PATH"
Write-Host ""
Write-Host "Repositories to be deleted:"
foreach ($repo in $REPOS) {
    $repoPath = Join-Path $TARGET_PATH $repo
    if (Test-Path $repoPath) {
        Write-Host "  - $repo"
    }
}
Write-Host ""

$confirmation = Read-Host "Are you sure you want to continue? (yes/no)"

if ($confirmation -ne "yes") {
    Write-Host "Cleanup cancelled."
    exit 0
}

Write-Host ""
Write-Host "Starting cleanup..."
Write-Host ""

$deletedCount = 0
$notFoundCount = 0
$failedCount = 0
$failedRepos = @()

foreach ($repo in $REPOS) {
    Write-Host "----------------------------------------"
    Write-Host "Processing: $repo"

    $repoPath = Join-Path $TARGET_PATH $repo
    if (-not (Test-Path $repoPath)) {
        Write-Host "WARNING: Directory '$repoPath' not found, skipping..."
        $notFoundCount++
    } else {
        try {
            Remove-Item -Recurse -Force $repoPath
            Write-Host "SUCCESS: Deleted $repo"
            $deletedCount++
        } catch {
            Write-Host "FAILED: Could not delete $repo"
            $failedCount++
            $failedRepos += $repo
        }
    }
    Write-Host ""
}

Write-Host "========================================"
Write-Host "Cleanup Summary:"
Write-Host "Total repositories    : $($REPOS.Count)"
Write-Host "Successfully deleted  : $deletedCount"
Write-Host "Not found             : $notFoundCount"
Write-Host "Failed                : $failedCount"

if ($failedCount -gt 0) {
    Write-Host ""
    Write-Host "Failed to delete:"
    foreach ($r in $failedRepos) {
        Write-Host "  - $r"
    }
    exit 1
}

Write-Host ""
Write-Host "Cleanup completed successfully!"
