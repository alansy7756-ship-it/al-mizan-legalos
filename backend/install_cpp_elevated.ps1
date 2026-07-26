$taskName = "InstallVSCppTools"
$scriptPath = "C:\Users\PC\Desktop\نظام ميزان القانوني العملاق\install_cpp_tools.bat"
$action = New-ScheduledTaskAction -Execute $scriptPath
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddSeconds(10)
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable
$principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -Principal $principal -Force
Start-ScheduledTask -TaskName $taskName
Write-Output "Scheduled task created. Waiting for completion..."
Start-Sleep 10
while ((Get-ScheduledTask -TaskName $taskName).State -ne "Ready") {
    Start-Sleep 5
}
Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
Write-Output "Task completed."
