@echo off
chcp 65001 >nul
title تشغيل نسخة الويب - الميزان القانوني
echo ============================================================
echo    تشغيل نسخة الويب محلياً - الميزان القانوني
echo ============================================================
echo.
echo [ℹ] تأكد من بناء نسخة الويب أولاً:
echo flutter build web --release
echo.
if not exist "build\web\index.html" (
    echo [⚠] لم يتم بناء نسخة الويب بعد. جاري البناء...
    call flutter build web --release
)
echo.
echo [√] يتم تشغيل السيرفر المحلي على:
echo http://localhost:8000
echo.
echo اضغط Ctrl+C للإيقاف
echo ============================================================
echo.
cd build\web
python -m http.server 8000
pause
