@echo off
:: ============================================================
:: DESKTOP ONLY: creates/activates Ultimate Performance + min CPU 100%%
:: DO NOT RUN THIS ON A NOTEBOOK - battery drains fast, it runs hot,
:: with no real gain.
:: ============================================================
echo [DESKTOP] Importing Ultimate Performance...
powercfg /duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 >nul 2>&1

echo [DESKTOP] Locating the Ultimate Performance GUID...
set GUID=
for /f "tokens=4" %%i in ('powercfg /list ^| findstr /i "Ultimate"') do set GUID=%%i
if "%GUID%"=="" (
    echo Ultimate Performance was not created. Aborting.
    exit /b 1
)
echo GUID: %GUID%

echo [DESKTOP] Activating Ultimate Performance...
powercfg /setactive %GUID%

echo [DESKTOP] Min CPU 100%% + Max CPU 100%% (AC)...
powercfg /setacvalueindex %GUID% 54533251-82be-4824-96c1-47b60b740d00 893dee8e-2bef-41e0-89c6-b55d0929964c 100
powercfg /setacvalueindex %GUID% 54533251-82be-4824-96c1-47b60b740d00 bc5038f7-23e0-4960-96da-33abaf5935ec 100

echo [DESKTOP] System cooling policy = Active (AC)...
powercfg /setacvalueindex %GUID% 54533251-82be-4824-96c1-47b60b740d00 94d3a615-a899-4ac5-ae2b-e4d8f634367f 1

echo [DESKTOP] USB selective suspend + PCIe link state OFF...
call "%~dp0usb-pcie-no-suspend.bat"

echo [DESKTOP] Reactivating Ultimate Performance after the USB script...
powercfg /setactive %GUID%

echo [DESKTOP] Active plan:
powercfg /getactivescheme
