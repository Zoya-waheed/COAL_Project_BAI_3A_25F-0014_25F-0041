@echo off
rem run.bat  -  start DOSBox with the project folder mounted as drive C:
rem   run.bat                 runs MARIO.COM
rem   run.bat T3_ENGINE.COM   runs a test program
rem Change the path below if DOSBox is installed somewhere else.
set DOSBOX="C:\Program Files (x86)\DOSBox-0.74-3\DOSBox.exe"
set PROG=%1
if "%PROG%"=="" set PROG=MARIO.COM
cd /d %~dp0
%DOSBOX% -conf dosbox_mario.conf -c "mount c ." -c "c:" -c "%PROG%"
