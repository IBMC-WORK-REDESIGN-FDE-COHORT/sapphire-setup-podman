# Script to clone all repositories from IBMC-HCD-DPDE-SAPPHIRE-FITCONNECT organization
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
    } elseif ($line -eq "CLONE_REPOS=") {
        $inReposList = $true
    } elseif ($inReposList) {
        if ($line -match "^[A-Z_]+=") { $inReposList = $false; continue }
        $REPOS += $line
    }
}

if ($TARGET_PATH -eq "") {
    $TARGET_PATH = (Get-Location).Path
}

Write-Host "Starting to clone $($REPOS.Count) repositories..."
Write-Host "Target directory: $TARGET_PATH"
Write-Host ""

$successCount = 0
$failedCount = 0
$failedRepos = @()

foreach ($repo in $REPOS) {
    Write-Host "----------------------------------------"
    Write-Host "Cloning: $repo"

    $repoPath = Join-Path $TARGET_PATH $repo
    if (Test-Path $repoPath) {
        Write-Host "WARNING: Directory '$repoPath' already exists, skipping..."
        $successCount++
    } else {
        git clone "$BASE_URL/$repo.git" $repoPath
        if ($LASTEXITCODE -ne 0) {
            Write-Host "FAILED: Could not clone $repo (exit code $LASTEXITCODE)"
            $failedCount++
            $failedRepos += $repo
        } else {
            Write-Host "SUCCESS: Cloned $repo"
            $successCount++
        }
    }
    Write-Host ""
}

Write-Host "========================================"
Write-Host "Clone Summary:"
Write-Host "Total repositories : $($REPOS.Count)"
Write-Host "Cloned / existing  : $successCount"
Write-Host "Failed             : $failedCount"

if ($failedCount -gt 0) {
    Write-Host ""
    Write-Host "Failed repositories:"
    foreach ($r in $failedRepos) {
        Write-Host "  - $r"
    }
    exit 1
}

Write-Host ""
Write-Host "All repositories cloned successfully!"
