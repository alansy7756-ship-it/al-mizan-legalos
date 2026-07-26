@echo off
chcp 65001 >nul
"%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\setup.exe" modify --installPath "%ProgramFiles(x86)%\Microsoft Visual Studio\2022\BuildTools" --add Microsoft.VisualStudio.Workload.NativeDesktop --includeRecommended --quiet --norestart
echo Exit code: %ERRORLEVEL%
pause
