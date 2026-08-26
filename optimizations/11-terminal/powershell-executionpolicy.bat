@echo off
:: ============================================================
:: PowerShell ExecutionPolicy = RemoteSigned
:: Local scripts run freely; scripts downloaded from the internet
:: must be signed or explicitly unblocked (Unblock-File) first.
:: For the more permissive Bypass policy, see setup-terminal.ps1 -Aggressive.
:: ============================================================
echo Setting PowerShell ExecutionPolicy = RemoteSigned (LocalMachine + CurrentUser)...
powershell.exe -NoProfile -Command "Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope LocalMachine -Force"
powershell.exe -NoProfile -Command "Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force"
echo Done.
powershell.exe -NoProfile -Command "Get-ExecutionPolicy -List"
