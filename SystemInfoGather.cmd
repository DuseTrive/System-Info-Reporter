@echo off
rem Runs System Info Gather (Tester.vbs from this folder) and keeps the window open at the end.
rem Right-click and choose "Run as administrator" for commands that need admin rights.
rem Tester.vbs is found from this file's own folder: an elevated window starts in C:\Windows\System32, so a relative path would fail.
cscript //nologo "%~dp0Tester.vbs"
echo.
pause
