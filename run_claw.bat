@echo off
if not defined HOME set HOME=%USERPROFILE%
.\target\release\claw.exe %*
