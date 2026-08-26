@echo off
:: ============================================================
:: Applies gaming-profile.nip via Profile Inspector (-silentImport).
:: Use this to REPLICATE the profile (reinstall / new machine).
:: Prerequisite: NVIDIA Profile Inspector extracted into
:: nvidiaProfileInspector\ next to this script (see backup-current.bat
:: and the README in this folder for the download link).
:: ============================================================
set "NPI=%~dp0nvidiaProfileInspector\nvidiaProfileInspector.exe"
set "NIP=%~dp0gaming-profile.nip"
if not exist "%NPI%" (
    echo [ERROR] Profile Inspector not found: %NPI%
    echo Download it from https://github.com/Orbmu2k/nvidiaProfileInspector
    echo and extract it into that folder.
    exit /b 1
)
if not exist "%NIP%" (
    echo [ERROR] Profile not found: %NIP%
    exit /b 1
)
echo Importing "%NIP%" ...
"%NPI%" -silentImport "%NIP%"
echo Done. Reopen Profile Inspector to confirm, or run ..\capture-state.ps1.
