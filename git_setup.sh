#!/bin/bash

# Exit immediately if any command exits with a non-zero status
set -e

REMOTE_REPO="https://github.com/ps-interactive/lab_object-level-authorization-bola.git"

# Initialize the local repository
git init

# (Optional but recommended) Change the default branch name to 'main'
git checkout -b main

# Stage all of your current project files
git add .

# Create your first local commit
git commit -m "Initial local commit"

git remote add origin $REMOTE_REPO
