@echo off
setlocal
pushd "%~dp0" || exit /b 1
echo Running the two HLS stages in a new directory. No board access.
py -3 scripts\run_all.py --hls-only
set "rc=%ERRORLEVEL%"
popd
echo HLS driver exit code %rc%
pause
exit /b %rc%
