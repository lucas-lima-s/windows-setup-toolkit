@echo off
:: ============================================================
:: Native sudo command (Windows 11 24H2+)
:: Lets you run "sudo command" without opening an elevated
:: PowerShell window. On versions before 24H2 the setting is
:: accepted but has no effect.
::
:: Enabled values:
::   0 = Off
::   1 = New window (Microsoft's default)
::   2 = Input disabled
::   3 = Inline
::
:: Inline (3) is the most convenient - closest to Linux's sudo.
:: ============================================================
echo Enabling native sudo (Inline mode)...
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Sudo" /v Enabled /t REG_DWORD /d 3 /f
echo Done. On Win11 24H2+: open a new terminal and test with `sudo whoami`.
