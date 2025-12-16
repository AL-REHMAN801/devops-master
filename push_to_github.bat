@echo off
REM ====================================================
REM GitHub Push Script - No Credential Prompts
REM ====================================================

echo.
echo Configuring Git credentials storage...
git config --global credential.helper store

echo.
echo Current repository status:
cmd /c git status > nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: Not a git repository
    pause
    exit /b 1
)

echo.
echo Step 1: Adding all files...
git add -A

echo.
echo Step 2: Committing changes...
git commit -m "DevOps master project update - %date% %time%"
if %ERRORLEVEL% EQU 0 (
    echo Commit successful!
) else (
    echo No changes to commit or commit failed
)

echo.
echo Step 3: Checking remote configuration...
git remote get-url origin > nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo Adding remote origin...
    git remote add origin https://github.com/AL-REHMAN801/devops-master.git
) else (
    echo Remote origin already configured
)

echo.
echo Step 4: Pushing to GitHub...
echo.
echo IMPORTANT: If this is your first push, you'll need to enter:
echo   Username: AL-REHMAN801
echo   Password: [Your GitHub Personal Access Token]
echo.
echo Get your token from: https://github.com/settings/tokens
echo.

git push -u origin main
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo SUCCESS! Code pushed to GitHub!
    echo ========================================
    echo Repository: https://github.com/AL-REHMAN801/devops-master
    goto :end
)

echo.
echo Main branch push failed, trying master...
git push -u origin master
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo SUCCESS! Code pushed to GitHub!
    echo ========================================
    echo Repository: https://github.com/AL-REHMAN801/devops-master
    goto :end
)

echo.
echo ========================================
echo PUSH FAILED!
echo ========================================
echo.
echo This is likely the first push. Please ensure:
echo 1. You have created the repository on GitHub
echo 2. You have a Personal Access Token ready
echo 3. See GITHUB_PUSH_GUIDE.md for detailed instructions
echo.

:end
echo.
pause
