@echo off
:: ============================================================
:: Enables the Remote Desktop server (Windows 11 Pro/Enterprise)
:: Lets other machines connect to this PC via mstsc/RDP.
::
:: WARNING: does NOT work on Windows 11 Home (it only has the CLIENT).
:: Check your edition with `winver` first.
::
:: Forces Network Level Authentication for extra safety.
:: ============================================================
echo Enabling the Remote Desktop server...

:: Allow RDP connections
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server" /v fDenyTSConnections /t REG_DWORD /d 0 /f

:: Force Network Level Authentication (more secure)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" /v UserAuthentication /t REG_DWORD /d 1 /f

:: Open the Windows Firewall rule
netsh advfirewall firewall set rule group="remote desktop" new enable=Yes >nul

:: Ensure the Terminal Services service is automatic and running
sc config TermService start= auto >nul
sc start TermService >nul 2>&1

echo.
echo Done. To connect from another PC:
echo   mstsc /v:%COMPUTERNAME%
echo.
echo Remember: your user account needs a non-empty local password.
