@echo off
:: ============================================================
:: DISM /StartComponentCleanup /ResetBase
:: Shrinks WinSxS after updates. Can recover 3-10 GB.
:: ResetBase makes earlier patches non-removable (fine on a
:: PC that was just reinstalled).
:: ============================================================
echo Cleaning up the Component Store (WinSxS)...
echo This can take 5-15 minutes. Do not close this window.
DISM /Online /Cleanup-Image /StartComponentCleanup /ResetBase
DISM /Online /Cleanup-Image /SPSuperseded
echo Done.
