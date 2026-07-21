#!/usr/bin/env bash
# Script to build and push all cloned repositories to the local registry
# Last updated: 2026-04-21

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/repos.conf"

if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "ERROR: Config file not found: $CONFIG_FILE" >&2
    exit 1
fi

TARGET_PATH=""
REGISTRY=""
IMAGE_TAG=""
REPOS=()
in_repos_list=false

while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line#"${line%%[![:space:]]*}"}"   # trim leading whitespace
    line="${line%"${line##*[![:space:]]}"}"   # trim trailing whitespace
    [[ -z "$line" || "$line" == \#* ]] && continue

    if [[ "$line" == TARGET_PATH=* ]]; then
        TARGET_PATH="${line#TARGET_PATH=}"
    elif [[ "$line" == REGISTRY=* ]]; then
        REGISTRY="${line#REGISTRY=}"
    elif [[ "$line" == IMAGE_TAG=* ]]; then
        IMAGE_TAG="${line#IMAGE_TAG=}"
    elif [[ "$line" == "REPOS=" ]]; then
        in_repos_list=true
    elif [[ "$in_repos_list" == true ]]; then
        REPOS+=("$line")
    fi
done < "$CONFIG_FILE"

if [[ -z "$TARGET_PATH" ]]; then
    TARGET_PATH="$(pwd)"
fi
if [[ -z "$REGISTRY" ]]; then
    echo "ERROR: REGISTRY is not set in $CONFIG_FILE" >&2
    exit 1
fi
if [[ -z "$IMAGE_TAG" ]]; then
    echo "ERROR: IMAGE_TAG is not set in $CONFIG_FILE" >&2
    exit 1
fi

echo "Starting build and push for ${#REPOS[@]} repositories..."
echo "Source directory : $TARGET_PATH"
echo "Registry         : $REGISTRY"
echo "Image tag        : $IMAGE_TAG"
echo ""

success_count=0
failed_count=0
failed_repos=()

for repo in "${REPOS[@]}"; do
    echo "========================================"
    echo "Repository: $repo"

    repo_path="$TARGET_PATH/$repo"
    if [[ ! -d "$repo_path" ]]; then
        echo "WARNING: Directory '$repo_path' not found, skipping..."
        failed_count=$((failed_count + 1))
        failed_repos+=("$repo")
        echo ""
        continue
    fi

    image_ref="$REGISTRY/${repo,,}:$IMAGE_TAG"

    # Build
    echo "Building: $image_ref"
    if (cd "$repo_path" && podman build -t "$image_ref" .); then
        echo "SUCCESS: Built $image_ref"
    else
        echo "FAILED: Build failed for $repo"
        failed_count=$((failed_count + 1))
        failed_repos+=("$repo")
        echo ""
        continue
    fi

    # Push
    echo "Pushing: $image_ref"
    if podman push "$image_ref"; then
        echo "SUCCESS: Pushed $image_ref"
        success_count=$((success_count + 1))
    else
        echo "FAILED: Push failed for $repo"
        failed_count=$((failed_count + 1))
        failed_repos+=("$repo")
    fi

    echo ""
done

echo "========================================"
echo "Build & Push Summary:"
echo "Total repositories     : ${#REPOS[@]}"
echo "Successfully completed : $success_count"
echo "Failed                 : $failed_count"

if [[ $failed_count -gt 0 ]]; then
    echo ""
    echo "Failed repositories:"
    for r in "${failed_repos[@]}"; do
        echo "  - $r"
    done
    exit 1
fi

echo ""
echo "All repositories built and pushed successfully!"
