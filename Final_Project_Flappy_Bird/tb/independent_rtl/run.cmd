@echo off
setlocal
if "%~1"=="" exit /b 2
if "%~2"=="" exit /b 2
if exist "%~2" exit /b 2
set "src=%~f1"
set "tb=%~dp0"
mkdir "%~2" || exit /b 1
pushd "%~2" || exit /b 1
copy "%src%\*.v" . >nul || goto failed
copy "%src%\*.dat" . >nul || goto failed
xcopy "%src%\ip" ip\ /e /i /q || goto failed
for %%F in (lite.sv lite.prj vectors.py verify_lite.py) do copy "%tb%%%F" . >nul || goto failed
copy "%tb%..\golden_vectors\vectors.h" . >nul || goto failed
python -B vectors.py || goto failed
call xelab.bat xil_defaultlib.lite xil_defaultlib.glbl -prj lite.prj -L xil_defaultlib -L unisims_ver -L xpm -L floating_point_v7_1_21 -L floating_point_v7_0_26 -relax -s b7poll
if errorlevel 1 goto failed
call xsim.bat b7poll --noieeewarnings -runall -log poll.log
if errorlevel 1 goto failed
python -B verify_lite.py || goto failed
popd
exit /b 0
:failed
popd
exit /b 1
