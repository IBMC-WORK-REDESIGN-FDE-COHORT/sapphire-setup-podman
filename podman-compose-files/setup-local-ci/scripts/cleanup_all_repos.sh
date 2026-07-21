#!/bin/bash

# Script to remove all cloned repositories from IBMC-HCD-DPDE-SAPPHIRE-FITCONNECT organization
# Base directory: /Users/swararoy/2026/DPDE/SAPPHIRE_FITCONNECT_CODEBASE_HOME
# Last updated: 2026-04-21

set -e  # Exit on error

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

echo "⚠️  WARNING: This will delete all cloned repositories!"
echo "Target directory: $(pwd)"
echo ""
echo "Repositories to be deleted:"
for repo in "${REPOS[@]}"; do
    if [ -d "$repo" ]; then
        echo "  - $repo"
    fi
done
echo ""

read -p "Are you sure you want to continue? (yes/no): " confirmation

if [ "$confirmation" != "yes" ]; then
    echo "Cleanup cancelled."
    exit 0
fi

echo ""
echo "Starting cleanup..."
echo ""

DELETED_COUNT=0
NOT_FOUND_COUNT=0
FAILED_COUNT=0
FAILED_REPOS=()

for repo in "${REPOS[@]}"; do
    echo "----------------------------------------"
    echo "Processing: $repo"
    
    if [ ! -d "$repo" ]; then
        echo "⚠️  Directory $repo not found, skipping..."
        ((NOT_FOUND_COUNT++))
    else
        if rm -rf "$repo"; then
            echo "✅ Successfully deleted $repo"
            ((DELETED_COUNT++))
        else
            echo "❌ Failed to delete $repo"
            ((FAILED_COUNT++))
            FAILED_REPOS+=("$repo")
        fi
    fi
    echo ""
done

echo "========================================"
echo "Cleanup Summary:"
echo "Total repositories: ${#REPOS[@]}"
echo "Successfully deleted: $DELETED_COUNT"
echo "Not found: $NOT_FOUND_COUNT"
echo "Failed: $FAILED_COUNT"

if [ $FAILED_COUNT -gt 0 ]; then
    echo ""
    echo "Failed to delete:"
    for failed_repo in "${FAILED_REPOS[@]}"; do
        echo "  - $failed_repo"
    done
    exit 1
fi

echo ""
echo "✅ Cleanup completed successfully!"

# Made with Bob
