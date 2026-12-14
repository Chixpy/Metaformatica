@echo off
setlocal enabledelayedexpansion

set "CONTFALLOS=0"

for /r %%f in (Build.bat) do (
  if exist "%%f" (
    echo.
    echo ===================================
    echo Executing: %%f
    echo ===================================

    pushd "%%~dpf"
    call "%%~f"
    set "ERR=!ERRORLEVEL!"
    popd

    if !ERR! neq 0 (
      set /a CONTFALLOS+=1
      echo [FAILED] %%f
    )
  )
)

echo.

if !CONTFALLOS! equ 0 (
  echo [OK] ¡All compiled!
) else (
  echo [ERROR] !CONTFALLOS! programs with errors.
  pause
)

exit /b !CONTFALLOS!
