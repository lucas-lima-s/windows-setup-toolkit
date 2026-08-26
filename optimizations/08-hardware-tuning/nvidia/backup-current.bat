@echo off
:: ============================================================
:: Backs up the current NVIDIA profile (run BEFORE changing anything).
:: Profile Inspector -exportCustomized: exports the customized profiles
:: to a timestamped .nip file NEXT TO THE EXECUTABLE, then exits.
:: The same command, run AFTER applying the settings in the GUI,
:: produces the definitive gaming-profile.nip (valid by construction).
::
:: NVIDIA Profile Inspector is not bundled in this repository (see the
:: README in this folder) - download it from
:: https://github.com/Orbmu2k/nvidiaProfileInspector and extract it
:: into the nvidiaProfileInspector\ folder next to this script.
:: ============================================================
set "NPI=%~dp0nvidiaProfileInspector\nvidiaProfileInspector.exe"
if not exist "%NPI%" (
    echo [ERROR] Profile Inspector not found at:
    echo   %NPI%
    echo Download it from https://github.com/Orbmu2k/nvidiaProfileInspector
    echo and extract it into that folder.
    exit /b 1
)
echo Exporting the current customized profiles...
"%NPI%" -exportCustomized
echo.
echo Done. The .nip was saved next to the executable:
echo   %~dp0nvidiaProfileInspector\
echo Move/rename it into this folder (e.g. gaming-profile.nip or backup-YYYYMMDD.nip).
