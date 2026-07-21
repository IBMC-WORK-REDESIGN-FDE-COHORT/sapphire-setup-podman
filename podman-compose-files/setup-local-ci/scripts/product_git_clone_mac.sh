#!/bin/bash

# Script to clone all repositories from IBMC-HCD-DPDE-SAPPHIRE-FITCONNECT organization
# Base directory: /Users/swararoy/2026/DPDE/SAPPHIRE_FITCONNECT_CODEBASE_HOME
# Last updated: 2026-04-21

set -e  # Exit on error

BASE_URL="https://github.ibm.com/IBMC-HCD-DPDE-SAPPHIRE-FITCONNECT"
REPOS=(
    "sapphire-partner-service-search"
    "sapphire-notification-api"
    "sapphire-wellness-mcp"
    "sapphire-kafka-streams-consumer"
    "recommendation-workflow-service"
    "sapphire-wellness-partner-service"
    "sapphire-bff-api"
    "sapphire-embedding-service"
    "sapphire-charting-api"
    "sapphire-wellness-coach"
    "sapphire-k6-bootstrap"
    "Sapphire"
    "sapphire-setup-podman"
    "sapphire-user-service"
    "sapphire-kafka-pipeline"
    "sapphire-user-mcp"
    "sapphire-recommendation-engine"
    "sapphire-user-wellness-summary"
    "sapphire-business-onboarding-service"
    "sapphire-event-ingestion-api"
    "sapphire-wellness-knowledge-agent"
)

echo "Starting to clone ${#REPOS[@]} repositories..."
echo "Target directory: $(pwd)"
echo ""

SUCCESS_COUNT=0
FAILED_COUNT=0
FAILED_REPOS=()

for repo in "${REPOS[@]}"; do
    echo "----------------------------------------"
    echo "Cloning: $repo"
    
    if [ -d "$repo" ]; then
        echo "⚠️  Directory $repo already exists, skipping..."
        ((SUCCESS_COUNT++))
    else
        if git clone "${BASE_URL}/${repo}.git" "$repo"; then
            echo "✅ Successfully cloned $repo"
            ((SUCCESS_COUNT++))
        else
            echo "❌ Failed to clone $repo"
            ((FAILED_COUNT++))
            FAILED_REPOS+=("$repo")
        fi
    fi
    echo ""
done

echo "========================================"
echo "Clone Summary:"
echo "Total repositories: ${#REPOS[@]}"
echo "Successfully cloned/existing: $SUCCESS_COUNT"
echo "Failed: $FAILED_COUNT"

if [ $FAILED_COUNT -gt 0 ]; then
    echo ""
    echo "Failed repositories:"
    for failed_repo in "${FAILED_REPOS[@]}"; do
        echo "  - $failed_repo"
    done
    exit 1
fi

echo ""
echo "✅ All repositories cloned successfully!"

# Made with Bob
