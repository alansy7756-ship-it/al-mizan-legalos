@echo off
title بناء نسخة Windows - الميزان القانوني
cd /d "%~dp0"

echo ============================================
echo   بناء نسخة Windows - المنصة القانونية اليمنية
echo ============================================
echo.

:: التحقق من صلاحية المسؤول
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [خطأ] يجب تشغيل هذا الملف كـ (Run as administrator)
    echo.
    echo اضغط زر الفأرة الأيمن على الملف واختر "تشغيل كمسؤول"
    pause
    exit /b 1
)

echo [1/3] تثبيت أدوات C++ من Visual Studio Build Tools...
echo.

:: استخدام المثبت الموجود لتثبيت NativeDesktop workload
"C:\Program Files (x86)\Microsoft Visual Studio\Installer\setup.exe" modify --installPath "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools" --add Microsoft.VisualStudio.Workload.NativeDesktop --includeRecommended --passive --norestart

if %errorlevel% neq 0 (
    echo [تحذير] فشل تثبيت NativeDesktop. قد تحتاج لتثبيت Visual Studio 2022 يدوياً.
    echo افتح https://visualstudio.microsoft.com/downloads/ وحمل Build Tools
    echo ثم اختر "Desktop development with C++"
)

echo.
echo [2/3] بناء تطبيق Windows...
echo.

cd /d "%~dp0yemen_legal_platform"

:: تعيين متغيرات البيئة
set ANDROID_HOME=D:\Android\Sdk
set FLUTTER_STORAGE_BASE_URL=file:///C:/Users/PC/.gradle/flutter-engine-repo

flutter build windows --release

if %errorlevel% neq 0 (
    echo.
    echo [خطأ] فشل بناء تطبيق Windows
    echo تأكد من تثبيت Visual Studio 2022 مع عمل "Desktop development with C++"
    pause
    exit /b 1
)

echo.
echo [3/3] تم بنجاح!
echo.
echo ملف التثبيت موجود في:
echo %CD%\build\windows\runner\Release\
echo.
echo يمكنك توزيع المجلد Release مباشرة للمستخدمين.
echo.
pause
