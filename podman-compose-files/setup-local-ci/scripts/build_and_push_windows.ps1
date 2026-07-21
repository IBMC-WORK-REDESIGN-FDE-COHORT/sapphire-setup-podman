# Script to build and push all cloned repositories to the local registry
# Last updated: 2026-04-21

$ErrorActionPreference = "Stop"

# Load config
$configFile = "$PSScriptRoot\repos.conf"
if (-not (Test-Path $configFile)) {
    Write-Error "Config file not found: $configFile"
    exit 1
}

$TARGET_PATH = ""
$REGISTRY = ""
$IMAGE_TAG = ""
$REPOS = @()
$inReposList = $false

foreach ($line in Get-Content $configFile) {
    $line = $line.Trim()
    if ($line -eq "" -or $line.StartsWith("#")) { continue }
    if ($line.StartsWith("TARGET_PATH=")) {
        $TARGET_PATH = $line.Substring("TARGET_PATH=".Length).Trim()
    } elseif ($line.StartsWith("REGISTRY=")) {
        $REGISTRY = $line.Substring("REGISTRY=".Length).Trim()
    } elseif ($line.StartsWith("IMAGE_TAG=")) {
        $IMAGE_TAG = $line.Substring("IMAGE_TAG=".Length).Trim()
    } elseif ($line -eq "BUILD_REPOS=") {
        $inReposList = $true
    } elseif ($inReposList) {
        $REPOS += $line
    }
}

if ($TARGET_PATH -eq "") {
    $TARGET_PATH = (Get-Location).Path
}
if ($REGISTRY -eq "") {
    Write-Error "REGISTRY is not set in $configFile"
    exit 1
}
if ($IMAGE_TAG -eq "") {
    Write-Error "IMAGE_TAG is not set in $configFile"
    exit 1
}

Write-Host "Starting build and push for $($REPOS.Count) repositories..."
Write-Host "Source directory : $TARGET_PATH"
Write-Host "Registry         : $REGISTRY"
Write-Host "Image tag        : $IMAGE_TAG"
Write-Host ""

$successCount = 0
$failedCount = 0
$failedRepos = @()

foreach ($repo in $REPOS) {
    Write-Host "========================================"
    Write-Host "Repository: $repo"

    $repoPath = Join-Path $TARGET_PATH $repo
    if (-not (Test-Path $repoPath)) {
        Write-Host "WARNING: Directory '$repoPath' not found, skipping..."
        $failedCount++
        $failedRepos += $repo
        Write-Host ""
        continue
    }

    $imageRef = "$REGISTRY/$($repo.ToLower()):$IMAGE_TAG"

    # Build
    Write-Host "Building: $imageRef"
    Push-Location $repoPath
    podman build -t $imageRef .
    $buildExit = $LASTEXITCODE
    Pop-Location
    if ($buildExit -ne 0) {
        Write-Host "FAILED: Build failed for $repo (exit code $buildExit)"
        $failedCount++
        $failedRepos += $repo
        Write-Host ""
        continue
    }
    Write-Host "SUCCESS: Built $imageRef"

    # Push
    Write-Host "Pushing: $imageRef"
    podman push $imageRef
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAILED: Push failed for $repo (exit code $LASTEXITCODE)"
        $failedCount++
        $failedRepos += $repo
        Write-Host ""
        continue
    }
    Write-Host "SUCCESS: Pushed $imageRef"
    $successCount++

    Write-Host ""
}

Write-Host "========================================"
Write-Host "Build & Push Summary:"
Write-Host "Total repositories     : $($REPOS.Count)"
Write-Host "Successfully completed : $successCount"
Write-Host "Failed                 : $failedCount"

if ($failedCount -gt 0) {
    Write-Host ""
    Write-Host "Failed repositories:"
    foreach ($r in $failedRepos) {
        Write-Host "  - $r"
    }
    exit 1
}

Write-Host ""
Write-Host "All repositories built and pushed successfully!"
