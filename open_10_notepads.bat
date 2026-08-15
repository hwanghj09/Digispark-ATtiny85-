@echo off
chcp 65001 > nul

(
  for /l %%i in (1,1,50) do (
    echo 바보 바보 바보 바보 바보 바보 바보 바보 바보 바보
  )
) > babo.txt

start notepad babo.txt
