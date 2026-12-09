@echo off
rem build.bat  -  assemble the game (or a test program) with NASM
rem   build.bat               builds MARIO.COM from src\mario.asm
rem   build.bat t3_engine     builds T3_ENGINE.COM from tests\t3_engine.asm
if "%1"=="" goto game
nasm -f bin tests\%1.asm -i src/ -o %1.COM
goto result
:game
nasm -f bin src\mario.asm -i src/ -o MARIO.COM
:result
if errorlevel 1 (echo BUILD FAILED) else (echo BUILD OK)
