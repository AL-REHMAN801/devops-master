#!/bin/bash
# PowerShell script to push to GitHub  

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  GitHub Push Script (No Prompts)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Configure git to store credentials
Write-Host "[1/6] Configuring git credential storage..." -ForegroundColor Yellow
git config --global credential.helper store
Write-Host "✓ Credential storage configured" -ForegroundColor Green
Write-Host ""

# Check current status
Write-Host "[2/6] Checking repository status..." -ForegroundColor Yellow
git status
Write-Host ""

# Add all files
Write-Host "[3/6] Adding all files..." -ForegroundColor Yellow
git add -A
Write-Host "✓ Files added" -ForegroundColor Green
Write-Host ""

# Commit changes
Write-Host "[4/6] Committing changes..." -ForegroundColor Yellow
$commitMessage = Read-Host "Enter commit message (or press Enter for default)"
if ([string]::IsNullOrWhiteSpace($commitMessage)) {
    $commitMessage = "Update: DevOps master project - $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
}
git commit -m "$commitMessage"
Write-Host "✓ Changes committed" -ForegroundColor Green
Write-Host ""

# Check and set remote
Write-Host "[5/6] Checking remote configuration..." -ForegroundColor Yellow
$remoteUrl = git remote get-url origin 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "Adding remote origin..." -ForegroundColor Yellow
    git remote add origin https://github.com/AL-REHMAN801/devops-master.git
} else {
    Write-Host "Remote origin: $remoteUrl" -ForegroundColor Cyan
}
Write-Host ""

# Ensure main branch
Write-Host "[6/6] Pushing to GitHub..." -ForegroundColor Yellow
$currentBranch = git branch --show-current
if ([string]::IsNullOrWhiteSpace($currentBranch)) {
    git checkout -b main
    $currentBranch = "main"
}
Write-Host "Current branch: $currentBranch" -ForegroundColor Cyan
Write-Host ""

# Push to GitHub
Write-Host "Pushing to GitHub..." -ForegroundColor Magenta
git push -u origin $currentBranch

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  ✓ Successfully pushed to GitHub!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Repository URL: https://github.com/AL-REHMAN801/devops-master" -ForegroundColor Cyan
} else {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Red
    Write-Host "  ✗ Push failed!" -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "This might be the first push. Please:" -ForegroundColor Yellow
    Write-Host "1. Make sure you have a GitHub Personal Access Token" -ForegroundColor Yellow
    Write-Host "2. When prompted, enter:" -ForegroundColor Yellow
    Write-Host "   - Username: AL-REHMAN801" -ForegroundColor Cyan
    Write-Host "   - Password: [Your Personal Access Token]" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "See GITHUB_PUSH_GUIDE.md for detailed instructions" -ForegroundColor Magenta
}

Write-Host ""
Write-Host "Press any key to exit..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
