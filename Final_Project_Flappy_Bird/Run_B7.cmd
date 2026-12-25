@echo off
setlocal
pushd "%~dp0" || exit /b 1
echo B7 builds in a fresh directory. No board will be programmed.
echo Keep this window open. Several FPGA builds can take hours.
if defined B7_PYTHON goto custom
where py.exe >nul 2>nul
if not errorlevel 1 (
    py -3 -V >nul 2>nul
    if not errorlevel 1 goto launcher
)
for %%V in (2025.2.1 2025.2) do for /D %%D in ("C:\AMDDesignTools\%%V\tps\win64\python-3*") do if exist "%%D\python.exe" set "B7_PYTHON=%%D\python.exe"
if defined B7_PYTHON goto custom
python -V >nul 2>nul
if errorlevel 1 goto missing
python scripts\run_all.py
goto done
:launcher
py -3 scripts\run_all.py
goto done
:custom
"%B7_PYTHON%" scripts\run_all.py
goto done
:missing
echo Python 3.9 or later is required. Set B7_PYTHON to the full path of python.exe.
popd
pause
exit /b 1
:done
set "RC=%ERRORLEVEL%"
echo Build driver exit code %RC%
popd
pause
exit /b %RC%
