@echo off
setlocal
pushd "%~dp0" || exit /b 1
set "HLS=C:\AMDDesignTools\2025.2.1\Vitis\bin\vitis-run.bat"
if not exist "%HLS%" set "HLS=C:\AMDDesignTools\2025.2\Vitis\bin\vitis-run.bat"
if not exist "%HLS%" (
    echo Vitis launcher not found. Use the HLS console and source tcl/week2_verify.tcl
    popd
    pause
    exit /b 1
)
if not exist "build" mkdir "build"
set "LOG=build\week2_%RANDOM%_%RANDOM%.log"
echo Running 19 cases on whistle_fft followed by C synthesis. This may take a while.
echo Log file: %LOG%
call "%HLS%" --mode hls --tcl tcl/week2_verify.tcl >"%LOG%" 2>&1
set "RC=%ERRORLEVEL%"
type "%LOG%"
echo Vitis exit code: %RC%. Log saved to %LOG%.
popd
pause
exit /b %RC%
