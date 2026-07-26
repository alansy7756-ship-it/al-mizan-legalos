@echo off
title بناء تطبيق ويندوز - الميزان القانوني
chcp 65001 >nul
setlocal enabledelayedexpansion

echo ============================================================
echo    بناء تطبيق ويندوز - الميزان القانوني
echo    Al-Meezan Al-Qanuni - Windows Desktop Build
echo ============================================================
echo.

:: التحقق من صلاحيات المشرف
net session >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [⚠] يجب تشغيل هذا الملف كـ Administrator
    echo.
    echo الطريقة:
    echo 1. اضغط زر اليمين على هذا الملف
    echo 2. اختر "Run as administrator"
    echo 3. وافق على نافذة UAC
    echo.
    pause
    exit /b 1
)

echo [√] صلاحيات المشرف: متوفرة
echo.

:: التحقق من وجود MSBuild
where msbuild >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ℹ] Visual Studio Build Tools غير موجودة - جاري التثبيت...
    echo.
    echo [📦] سيتم تحميل وتثبيت VS Build Tools (قد يستغرق 15-30 دقيقة)
    echo.
    
    :: محاولة التثبيت عبر Chocolatey (موجود مسبقاً)
    choco install visualstudio2022buildtools -y --package-parameters "--add Microsoft.VisualStudio.Workload.NativeDesktop --includeRecommended --passive --norestart"
    
    if %ERRORLEVEL% NEQ 0 (
        echo.
        echo [✗] فشل التثبيت التلقائي. قم بالتثبيت يدوياً:
        echo 1. افتح الرابط: https://visualstudio.microsoft.com/downloads/
        echo 2. حمل "Build Tools for Visual Studio 2022"
        echo 3. شغل المثبت واختر: "Desktop development with C++"
        echo 4. اضغط Install
        echo 5. أعد تشغيل هذا الملف بعد اكتمال التثبيت
        echo.
        pause
        exit /b 1
    )
    
    echo [√] تم تثبيت VS Build Tools
    echo.
)

:: التحقق من وجود CL.exe
where cl >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [⚠] أدوات C++ لم تكتمل. جاري إكمال التثبيت...
    "%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\setup.exe" modify --installPath "%ProgramFiles(x86)%\Microsoft Visual Studio\2022\BuildTools" --add Microsoft.VisualStudio.Workload.NativeDesktop --includeRecommended --passive --norestart
    echo.
    echo [ℹ] انتظر حتى يكتمل التثبيت ثم أعد تشغيل هذا الملف
    pause
    exit /b 1
)

echo [√] أدوات C++: متوفرة
echo.
echo [ℹ] جاري بناء التطبيق...
echo.

call flutter clean
if %ERRORLEVEL% NEQ 0 (
    echo [✗] فشل في تنظيف المشروع
    pause
    exit /b 1
)

call flutter pub get
if %ERRORLEVEL% NEQ 0 (
    echo [✗] فشل في تحميل الحزم
    pause
    exit /b 1
)

echo.
call flutter build windows --release
if %ERRORLEVEL% NEQ 0 (
    echo [✗] فشل في بناء التطبيق
    pause
    exit /b 1
)

echo.
echo ============================================================
echo  [√] تم بناء التطبيق بنجاح!
echo.
echo  📁 ملف الإخراج:
echo  build\windows\x64\runner\Release\yemen_legal_platform.exe
echo.
echo  📏 الحجم المتوقع: ~40-60MB
echo ============================================================
echo.
pause
