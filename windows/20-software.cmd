@echo off
powershell -NoProfile -NoLogo -ExecutionPolicy Bypass -File "%~dp020-software.ps1" %* || pause
