@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Restart Network Location Awareness Service

if "%~1"=="admin" goto :run
echo [INFO] Requesting Administrator privileges...
powershell -NoProfile -Command "try { Start-Process -FilePath '%~f0' -ArgumentList 'admin' -Verb RunAs -ErrorAction Stop } catch { exit 1 }"
if !errorlevel! NEQ 0 (
    echo [WARN] Administrator elevation was cancelled or failed. Nothing was changed.
    pause
)
exit /b

:run
net session >nul 2>&1
if !errorlevel! NEQ 0 (
    echo [ERROR] Administrator rights are required. Nothing was changed.
    goto :FAIL
)

set "DEP_FILE=%TEMP%\NlaSvc-Dependents.txt"
echo [INFO] Recording running services that depend on NlaSvc...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$svc=Get-Service -Name NlaSvc -ErrorAction Stop; $deps=@($svc.DependentServices | Where-Object { $_.Status -eq 'Running' } | Select-Object -ExpandProperty Name); [System.IO.File]::WriteAllLines($env:DEP_FILE, [string[]]$deps); if ($deps.Count -gt 0) { Write-Host ('[INFO] Running dependents recorded: ' + ($deps -join ', ')) } else { Write-Host '[INFO] No running dependent services.' }"
if !errorlevel! NEQ 0 (
    echo [ERROR] Could not record dependent services, so nothing was stopped.
    echo [ERROR] Restart NlaSvc manually from services.msc if needed.
    goto :FAIL
)

echo [INFO] Stopping NlaSvc ^(dependent services stop with it^)...
net stop NlaSvc /y
set "STOP_EXIT=!errorlevel!"
if not "%STOP_EXIT%"=="0" echo [WARN] net stop reported exit code %STOP_EXIT% ^(the service may already be stopped^).

echo [INFO] Starting NlaSvc...
net start NlaSvc
set "START_EXIT=!errorlevel!"
sc query NlaSvc | find "RUNNING" >nul 2>&1
if !errorlevel! NEQ 0 (
    echo [ERROR] NlaSvc is not running after the restart attempt ^(net start exit code %START_EXIT%^).
    echo [ERROR] Start it manually from services.msc, then start its dependent services.
    goto :FAIL
)
echo [SUCCESS] NlaSvc is running.

echo [INFO] Restarting the dependent services that were running before...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$failed=0; if (Test-Path -LiteralPath $env:DEP_FILE) { foreach ($name in [System.IO.File]::ReadAllLines($env:DEP_FILE)) { if ([string]::IsNullOrWhiteSpace($name)) { continue }; try { Start-Service -Name $name -ErrorAction Stop; Write-Host ('[SUCCESS] Dependent service restarted: ' + $name) } catch { Write-Host ('[ERROR] Could not restart dependent service: ' + $name); $failed++ } }; Remove-Item -LiteralPath $env:DEP_FILE -Force -ErrorAction SilentlyContinue }; if ($failed -gt 0) { exit 1 } else { exit 0 }"
if !errorlevel! NEQ 0 (
    echo [WARN] NlaSvc restarted, but one or more dependent services did not.
    echo [WARN] Start them manually from services.msc.
    goto :FAIL
)

echo [SUCCESS] NlaSvc and its previously running dependents have been restarted.
timeout /t 5
exit /b 0

:FAIL
echo.
pause
exit /b 1
