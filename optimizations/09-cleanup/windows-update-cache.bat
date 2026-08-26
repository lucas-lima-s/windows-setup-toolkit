@echo off
:: ============================================================
:: Clears SoftwareDistribution\Download (Windows Update cache)
:: Useful after heavy updates - can recover several GB.
:: ============================================================
echo Stopping wuauserv and bits...
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1

echo Removing the update cache...
rd /s /q "%SystemRoot%\SoftwareDistribution\Download" >nul 2>&1
md "%SystemRoot%\SoftwareDistribution\Download"

echo Restarting services...
net start bits >nul 2>&1
net start wuauserv >nul 2>&1

echo Done.
