# Register-AutoCleanTask.ps1
# Configures AutoClean Buddy background maintenance task (2x per week)

[CmdletBinding()]
param (
    [string]$AppExecutable = "$PSScriptRoot\..\..\tools\autoclean_buddy_cli.py"
)

$TaskName = "AutoCleanBuddy_WeeklyMaintenance"
$Description = "Mantenimiento automatizado y seguro de archivos temporales y caches para AutoClean Buddy."

Write-Host "Configurando tarea programada para AutoClean Buddy..." -ForegroundColor Cyan

# Action to execute
$Action = New-ScheduledTaskAction `
    -Execute "python.exe" `
    -Argument "`"$AppExecutable`" clean --dry-run"

# Trigger: Wednesday and Sunday at 03:00 AM
$TriggerWed = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Wednesday -At "03:00"
$TriggerSun = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Sunday -At "03:00"

# Settings: Idle only, stop on battery, low priority
$Settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries:$false `
    -StopIfGoingOnBatteries `
    -DontStopIfGoingOnBatteries:$false `
    -StartWhenAvailable `
    -RunOnlyIfIdle `
    -IdleDuration (New-TimeSpan -Minutes 10) `
    -IdleWaitTimeout (New-TimeSpan -Hours 2) `
    -Priority 7

try {
    Register-ScheduledTask `
        -TaskName $TaskName `
        -Action $Action `
        -Trigger @($TriggerWed, $TriggerSun) `
        -Settings $Settings `
        -Description $Description `
        -Force | Out-Null

    Write-Host "[OK] Tarea '$TaskName' registrada exitosamente." -ForegroundColor Green
    Write-Host "Frecuencia: Miercoles y Domingos a las 03:00 AM (Solo con equipo inactivo y conectado a corriente)." -ForegroundColor Yellow
} catch {
    Write-Error "Fallo al registrar la tarea: $_"
}
