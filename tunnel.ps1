$urlFile = "C:\Users\PC\Desktop\نظام ميزان القانوني العملاق\public_url.txt"
$oldUrl = ""
while ($true) {
    $output = ssh -o StrictHostKeyChecking=no -o ServerAliveInterval=10 -o ServerAliveCountMax=2 -R 80:127.0.0.1:8000 serveo.net 2>&1
    $urlLine = $output | Select-String -Pattern "https://[a-zA-Z0-9-]+\.serveousercontent\.com"
    if ($urlLine) {
        $url = $urlLine.Matches.Value
        if ($url -ne $oldUrl) {
            $url | Set-Content -Path $urlFile
            $oldUrl = $url
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] ✅ $url"
        }
    }
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] انقطع، إعادة المحاولة..."
    Start-Sleep -Seconds 2
}
