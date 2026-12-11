@echo off
title CHANAKYA - Windows voice control
if exist "%SystemRoot%\System32\VoiceAccess.exe" (
  start "" "%SystemRoot%\System32\VoiceAccess.exe"
) else (
  echo Opening Speech settings. Enable Voice access on Windows 11 22H2 or later.
  start "" ms-settings:easeofaccess-speechrecognition
  pause
)
