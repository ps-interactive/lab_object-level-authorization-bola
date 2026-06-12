#!/bin/bash

# Exit immediately if any command exits with a non-zero status
set -e

# ========================================== #
# CONFIGURATION                              #
# ========================================== #
LABS_DIR="$HOME/learning/labs"
PROJECT_DIR="$LABS_DIR/bola"
LOCAL_M2_REPO_DIR="$LABS_DIR/local-maven-repo-bola"
ZIP_OUT="$PROJECT_DIR/deps.zip"

# ========================================== #
# 1. CLEANUP PREVIOUS BUILD                  #
# ========================================== #
echo "Cleaning up previous dependencies..."
if [ -d "$LOCAL_M2_REPO_DIR" ]; then
    rm -rf "$LOCAL_M2_REPO_DIR"
fi

# Also remove old zip file if it exists inside the project
rm -f "$ZIP_OUT"

# ========================================== #
# 2. RUN MAVEN BUILD                         #
# ========================================== #
echo "Navigating to project directory..."
cd "$PROJECT_DIR"

echo "Running Maven dependency packaging..."
mvn clean package spring-boot:repackage -Dmaven.repo.local="$LOCAL_M2_REPO_DIR"

# ========================================== #
# 3. COMPRESS DEPENDENCIES                   #
# ========================================== #
echo "Navigating to local maven repo..."
cd "$LOCAL_M2_REPO_DIR"

echo "Zipping dependencies into $ZIP_OUT..."
# Using .* ensures you catch hidden files if any exist, or simple "." for current dir
zip -r "$ZIP_OUT" .

# ========================================== #
# 4. GIT AUTOMATION                          #
# ========================================== #
echo "Returning to project directory for Git push..."
cd "$PROJECT_DIR"

# Check if there are actually changes to stage/commit to avoid empty commit errors
if [[ -n $(git status --porcelain) ]]; then
    echo "Staging changes..."
    git add .

    echo "Committing changes..."
    git commit -m "Prepped local deps.zip"

    echo "Pushing upstream to origin main..."
    git push origin main
else
    echo "No changes detected. Skipping git push."
fi

echo "Process completed successfully!"