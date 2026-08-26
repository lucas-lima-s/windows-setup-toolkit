@echo off
:: ============================================================
:: Enables virtualization/dev features (Hyper-V, WSL, Containers, etc.)
:: DO NOT RUN THIS on a PC used only for browsing/gaming - these
:: features stay active at boot and use RAM.
::
:: What it enables:
::   - Microsoft-Hyper-V-All              (Microsoft's hypervisor)
::   - Microsoft-Windows-Subsystem-Linux  (WSL1)
::   - VirtualMachinePlatform             (WSL2 and others)
::   - HypervisorPlatform                 (lets VirtualBox/VMware coexist with Hyper-V)
::   - Containers                         (Docker Desktop)
::   - Containers-DisposableClientVM      (Windows Sandbox)
::   - NetFx3                             (.NET 3.5, some legacy apps)
:: ============================================================
echo Enabling virtualization/dev features...
echo This can take several minutes. A reboot is required at the end.

dism /online /enable-feature /featurename:Microsoft-Hyper-V-All /all /norestart
dism /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
dism /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
dism /online /enable-feature /featurename:HypervisorPlatform /all /norestart
dism /online /enable-feature /featurename:Containers /all /norestart
dism /online /enable-feature /featurename:Containers-DisposableClientVM /all /norestart
dism /online /enable-feature /featurename:NetFx3 /all /norestart

echo.
echo Done. REBOOT to activate.
echo After rebooting, install a WSL distro: wsl --install -d Ubuntu
