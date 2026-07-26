$ErrorActionPreference = "Stop"
$rootDir = "C:\Users\PC\Desktop\نظام ميزان القانوني العملاق"

Write-Host "============================================"
Write-Host "  بناء نسخة Windows - المنصة القانونية اليمنية"
Write-Host "============================================"
Write-Host ""

Write-Host "[1/3] تثبيت أدوات C++ من Visual Studio Build Tools..."
Write-Host ""

$setup = "C:\Program Files (x86)\Microsoft Visual Studio\Installer\setup.exe"
$args = @(
    "modify",
    "--installPath", "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools",
    "--add", "Microsoft.VisualStudio.Workload.NativeDesktop",
    "--includeRecommended",
    "--passive",
    "--norestart"
)

Write-Host "تشغيل: $setup $args"
$proc = Start-Process -FilePath $setup -ArgumentList $args -NoNewWindow -Wait -PassThru
Write-Host "كود الخروج: $($proc.ExitCode)"

if ($proc.ExitCode -ne 0) {
    Write-Host "[تحذير] فشل تثبيت NativeDesktop ($($proc.ExitCode)). قد تحتاج لتثبيت Visual Studio يدوياً."
}

Write-Host ""
Write-Host "[2/3] بناء تطبيق Windows..."
Write-Host ""

$flutterDir = Join-Path $rootDir "yemen_legal_platform"
Set-Location -LiteralPath $flutterDir

$env:ANDROID_HOME = "D:\Android\Sdk"
$env:FLUTTER_STORAGE_BASE_URL = "file:///C:/Users/PC/.gradle/flutter-engine-repo"

flutter build windows --release

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "[خطأ] فشل بناء تطبيق Windows"
    Write-Host "تأكد من تثبيت Visual Studio 2022 مع عمل 'Desktop development with C++'"
    Read-Host "اضغط Enter للخروج"
    exit 1
}

Write-Host ""
Write-Host "[3/3] تم بنجاح!"
Write-Host ""
Write-Host "ملف التثبيت موجود في:"
Write-Host "$flutterDir\build\windows\runner\Release\"
Write-Host ""
Read-Host "اضغط Enter للخروج"
