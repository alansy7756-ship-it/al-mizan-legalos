@echo off
cd /d "%~dp0"
echo Installing NativeDesktop workload for BuildTools...
"C:\Program Files (x86)\Microsoft Visual Studio\Installer\setup.exe" modify --installPath "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools" --add Microsoft.VisualStudio.Workload.NativeDesktop --includeRecommended --passive --norestart
echo Exit code: %errorlevel%
