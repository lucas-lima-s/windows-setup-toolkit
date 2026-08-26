@echo off
:: ============================================================
:: Disk Cleanup (cleanmgr) with the maximum preset
:: Covers: temp files, thumbnails, delivery optimization, error
:: reports, Windows.old, Windows Update cleanup, recycle bin, etc.
:: ============================================================
echo Running cleanmgr (preset 65535)...
echo On the first run, a UI will open to select checkboxes.
cleanmgr /sageset:65535
cleanmgr /sagerun:65535
echo Done.
