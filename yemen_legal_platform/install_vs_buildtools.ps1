# تثبيت Visual Studio Build Tools مع أدوات C++ لتطبيق ويندوز
Write-Host "============================================================" -ForegroundColor Yellow
Write-Host "  تثبيت أدوات بناء تطبيقات ويندوز - الميزان القانوني" -ForegroundColor Yellow
Write-Host "============================================================" -ForegroundColor Yellow
Write-Host ""

# التحقق من صلاحيات المشرف
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "❌ يجب تشغيل هذا الملف كـ Administrator" -ForegroundColor Red
    Write-Host ""
    Write-Host "الرجاء إغلاق هذا الملف وفتحه مرة أخرى كـ Administrator:" -ForegroundColor Yellow
    Write-Host "1. اضغط زر اليمين على الملف" -ForegroundColor White
    Write-Host "2. اختر 'Run with PowerShell'" -ForegroundColor White
    Write-Host "3. وافق على نافذة UAC" -ForegroundColor White
    pause
    exit
}

Write-Host "✅ صلاحيات المشرف: متوفرة" -ForegroundColor Green
Write-Host ""

# التثبيت باستخدام Chocolatey
Write-Host "📦 جاري تثبيت Visual Studio 2022 Build Tools..." -ForegroundColor Cyan
Write-Host "⚠️  هذا قد يستغرق 15-30 دقيقة حسب سرعة الإنترنت" -ForegroundColor Yellow
Write-Host ""

try {
    choco install visualstudio2022buildtools -y --package-parameters "--add Microsoft.VisualStudio.Workload.NativeDesktop --includeRecommended --passive --norestart" 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ تم التثبيت بنجاح!" -ForegroundColor Green
    } else {
        Write-Host "⚠️  شغّل ملف build_windows.bat بعد اكتمال التثبيت يدوياً" -ForegroundColor Yellow
    }
}
catch {
    Write-Host "❌ فشل التثبيت: $_" -ForegroundColor Red
}

Write-Host ""
Write-Host "بعد اكتمال التثبيت، شغّل الملف:" -ForegroundColor Yellow
Write-Host "  build_windows.bat" -ForegroundColor White
pause
