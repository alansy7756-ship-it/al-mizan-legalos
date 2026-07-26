@echo off
title الميزان القانوني - 📡 نفق عام
chcp 65001 >nul
color 0A
echo ╔══════════════════════════════════════╗
echo ║   ⚖️  الميزان القانوني - نفق عام   ║
echo ╚══════════════════════════════════════╝
echo.
echo [*] جاري التشغيل...
cd /d "%~dp0"
python tunnel_manager.py
pause
