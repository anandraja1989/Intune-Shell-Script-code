$taskName = "Watermark - Bilight"
$scriptFolder = "$env:APPDATA\Watermark"
$scriptPath = Join-Path $scriptFolder "watermark.ps1"

# Create script folder
New-Item -ItemType Directory -Force -Path $scriptFolder | Out-Null

# Copy watermark.ps1 to user's AppData
Copy-Item -Path "$PSScriptRoot\watermark.ps1" -Destination $scriptPath -Force

# Remove old task if exists
Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue

# Create scheduled task to launch script in hidden mode
$action = New-ScheduledTaskAction -Execute "powershell.exe" `
  -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command `"Start-Process powershell -WindowStyle Hidden -ArgumentList '-ExecutionPolicy Bypass -File \""$scriptPath\""'"`

$trigger = New-ScheduledTaskTrigger -AtLogOn
$principal = New-ScheduledTaskPrincipal -UserId "$env:USERNAME" -LogonType Interactive -RunLevel Limited

Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $principal
