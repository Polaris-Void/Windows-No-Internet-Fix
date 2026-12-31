@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Restart Network Location Awareness Service

:: --- Privilege Check ---
:: If this copy already runs as administrator, no UAC prompt is shown
:: at all. Otherwise the script relaunches itself elevated; the path
:: travels through an environment variable, never interpolated into
:: the PowerShell command text, so an apostrophe (or "!", "%", "&")
:: in the folder path cannot break or alter the command. The
:: "elevated" argument marks the relaunched copy: if it still has no
:: admin rights, it reports that instead of requesting UAC forever.
:: The admin test uses WindowsPrincipal, not "net session", so a
:: disabled Server service cannot block an already-elevated copy.
powershell -NoProfile -Command "if (([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { exit 0 } else { exit 1 }" >nul 2>&1
if not errorlevel 1 goto :ADMIN_OK
if "%~1"=="elevated" goto :ELEVATION_FAILED
if "%~1"=="admin" goto :ELEVATION_FAILED
echo [INFO] Requesting Administrator privileges...
set "POLARIS_SELF=%~f0"
:: Wait for the elevated copy and propagate its exit code, so a
:: caller checking this process sees the real result (0/1/2),
:: not an unconditional 0. Exit 1223 is a private sentinel for
:: "UAC was cancelled/failed" (mapped back to 1 below), so it is
:: not confused with the elevated copy itself exiting 1.
powershell -NoProfile -Command "try { $p=Start-Process -FilePath $env:POLARIS_SELF -ArgumentList 'elevated' -Verb RunAs -Wait -PassThru -ErrorAction Stop; $p.WaitForExit(); if ($null -eq $p.ExitCode) { exit 1 }; exit $p.ExitCode } catch { exit 1223 }"
set "ELEV_EXIT=%ERRORLEVEL%"
if "%ELEV_EXIT%"=="1223" goto :ELEVATION_CANCELLED
exit /b %ELEV_EXIT%

:ELEVATION_FAILED
echo [ERROR] Administrator rights are required. Nothing was changed.
pause
exit /b 1

:ELEVATION_CANCELLED
echo [WARN] Administrator elevation was cancelled or failed. Nothing was changed.
pause
exit /b 1

:ADMIN_OK
:: Captured while delayed expansion is still off, so a "!" pair in
:: %TEMP% is not re-scanned as a variable when DEP_FILE is built.
set "SavedTEMP=%TEMP%"
setlocal EnableExtensions EnableDelayedExpansion
set "WAS_STOPPED=0"

:: --- Confirmation (before any service is touched) ---
echo This restarts the Network Location Awareness service ^(NlaSvc^).
echo Services that depend on it stop with it and are started again
echo afterwards. Expect a brief network interruption.
echo.
choice /C YN /N /M "Restart NlaSvc now? [Y/N] "
if !errorlevel! NEQ 1 (
    echo [INFO] Cancelled. Nothing was changed.
    timeout /t 5 2>nul
    exit /b 2
)
echo.

:: Random temporary file name (not a fixed, predictable path).
set "DEP_FILE=!SavedTEMP!\NlaSvc-Dependents-!RANDOM!!RANDOM!.txt"
echo [INFO] Recording running or paused services that depend on NlaSvc...
:: Records every running, starting, paused or resuming dependent, including indirect
:: ones (services depending on a dependent), in dependency order.
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; try { $root=Get-Service -Name NlaSvc; $seen=@{}; $list=New-Object System.Collections.Generic.List[string]; $queue=New-Object System.Collections.Queue; $queue.Enqueue($root); while ($queue.Count -gt 0) { $cur=$queue.Dequeue(); foreach ($dep in @($cur.DependentServices)) { if (-not $seen.ContainsKey($dep.Name)) { $seen[$dep.Name]=$true; if ($dep.Status -eq 'Running' -or $dep.Status -eq 'StartPending' -or $dep.Status -eq 'Paused' -or $dep.Status -eq 'ContinuePending') { $list.Add($dep.Name) }; $queue.Enqueue($dep) } } }; [System.IO.File]::WriteAllLines($env:DEP_FILE, [string[]]$list); if ($list.Count -gt 0) { Write-Host ('[INFO] Running/paused dependents recorded: ' + ($list -join ', ')) } else { Write-Host '[INFO] No running or paused dependent services.' } } catch { Write-Host ('[ERROR] ' + $_.Exception.Message); exit 1 }"
if !errorlevel! NEQ 0 (
    echo [ERROR] Could not record dependent services, so nothing was stopped.
    echo [ERROR] Restart NlaSvc manually from services.msc if needed.
    goto :FAIL
)

:: Was NlaSvc running at all? (0 = Running, 2 = Stopped, 3 = other)
powershell -NoProfile -Command "$s=(Get-Service -Name NlaSvc -ErrorAction SilentlyContinue).Status; if ($s -eq 'Running') { exit 0 } elseif ($s -eq 'Stopped') { exit 2 } else { exit 3 }"
set "WAS_EXIT=!errorlevel!"
if "%WAS_EXIT%"=="2" (
    echo [INFO] NlaSvc is already stopped; it will simply be started.
    set "WAS_STOPPED=1"
    goto :START_SERVICE
)
if not "%WAS_EXIT%"=="0" echo [WARN] NlaSvc is in a transitional state; a stop will still be attempted and verified.

echo [INFO] Stopping NlaSvc ^(dependent services stop with it^)...
net stop NlaSvc /y
set "STOP_EXIT=!errorlevel!"
if not "%STOP_EXIT%"=="0" echo [WARN] net stop reported exit code %STOP_EXIT%; verifying the real state...

:: The stop MUST be verified before starting again. Without this, a
:: failed stop followed by "already started" would look like success
:: even though no restart (and no settings reload) ever happened.
set /a WAIT=0
:WAIT_STOPPED
powershell -NoProfile -Command "if ((Get-Service -Name NlaSvc -ErrorAction SilentlyContinue).Status -eq 'Stopped') { exit 0 } else { exit 1 }"
if !errorlevel! EQU 0 goto :STOPPED_OK
set /a WAIT+=1
if !WAIT! GEQ 15 goto :STOP_FAILED
timeout /t 1 /nobreak >nul 2>&1
goto :WAIT_STOPPED

:STOP_FAILED
echo [ERROR] NlaSvc did not stop, so no restart took place.
echo [ERROR] Nothing was reloaded. Check the service in services.msc.
call :RestartDependents
goto :FAIL

:STOPPED_OK
echo [SUCCESS] NlaSvc stopped.

:START_SERVICE
echo [INFO] Starting NlaSvc...
net start NlaSvc
set "START_EXIT=!errorlevel!"
set /a WAIT=0
:WAIT_RUNNING
powershell -NoProfile -Command "if ((Get-Service -Name NlaSvc -ErrorAction SilentlyContinue).Status -eq 'Running') { exit 0 } else { exit 1 }"
if !errorlevel! EQU 0 goto :RUNNING_OK
set /a WAIT+=1
if !WAIT! GEQ 15 goto :START_FAILED
timeout /t 1 /nobreak >nul 2>&1
goto :WAIT_RUNNING

:START_FAILED
echo [ERROR] NlaSvc is not running after the restart attempt ^(net start exit code %START_EXIT%^).
echo [ERROR] Start it manually from services.msc.
echo [INFO] Trying to start the recorded dependent services anyway...
call :RestartDependents
if !errorlevel! NEQ 0 echo [WARN] Some dependent services could not be started either; they are named above.
goto :FAIL

:RUNNING_OK
echo [SUCCESS] NlaSvc is running.

echo [INFO] Restarting the dependent services that were running or paused before...
call :RestartDependents
if !errorlevel! NEQ 0 (
    echo [WARN] NlaSvc restarted, but one or more dependent services did not.
    echo [WARN] Start them manually from services.msc.
    goto :FAIL
)
del "!DEP_FILE!" >nul 2>&1

if "%WAS_STOPPED%"=="1" (
    echo [SUCCESS] NlaSvc was already stopped and has been started; its
    echo [SUCCESS] previously running or paused dependents have been restarted.
) else (
    echo [SUCCESS] NlaSvc restart verified ^(stopped, then running^) and its
    echo [SUCCESS] previously running or paused dependents have been restarted.
)
timeout /t 5 2>nul
exit /b 0

:FAIL
if exist "!DEP_FILE!" (
    echo [INFO] Dependent services recorded before the restart attempt:
    type "!DEP_FILE!"
    del "!DEP_FILE!" >nul 2>&1
)
echo.
pause
exit /b 1

:: --- Subroutines ---

:RestartDependents
:: Starts every recorded dependent, retrying in passes so a service
:: whose own dependency starts later in the list still gets started.
:: Returns 0 only if every recorded service is running at the end.
powershell -NoProfile -Command "$pending=@(); if (Test-Path -LiteralPath $env:DEP_FILE) { $pending=@([System.IO.File]::ReadAllLines($env:DEP_FILE) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }) }; for ($pass=1; $pass -le 3 -and $pending.Count -gt 0; $pass++) { $still=@(); foreach ($name in $pending) { try { Start-Service -Name $name -ErrorAction Stop; $deadline=(Get-Date).AddSeconds(10); while ((Get-Service -Name $name).Status -ne 'Running' -and (Get-Date) -lt $deadline) { Start-Sleep -Milliseconds 500 }; if ((Get-Service -Name $name).Status -eq 'Running') { Write-Host ('[SUCCESS] Dependent service restarted: ' + $name) } else { $still += $name } } catch { $still += $name } }; $pending=$still }; foreach ($name in $pending) { Write-Host ('[ERROR] Could not restart dependent service: ' + $name) }; if ($pending.Count -gt 0) { exit 1 } else { exit 0 }"
exit /b !errorlevel!
