@echo off
:: ============================================================
:: NOTEBOOK: ensures the Balanced plan (Microsoft's default) is active
:: + USB selective suspend OFF + PCIe link state OFF
:: Leaves adaptive brightness, hibernate, sleep, display-off timers,
:: and critical-battery notifications alone - all safe for a notebook.
:: ============================================================
echo [NOTEBOOK] Activating the Balanced plan...
powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e

echo [NOTEBOOK] Applying USB + PCIe...
call "%~dp0usb-pcie-no-suspend.bat"

echo [NOTEBOOK] Active plan:
powercfg /getactivescheme
