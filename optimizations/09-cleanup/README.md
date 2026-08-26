# 09-cleanup

Disk / WinSxS / update-cache cleanup. **Run it once** after applying everything else. Takes
5–15 minutes total.

## Files

| File | What it does | Recovers |
|---|---|---|
| `disk-cleanup.bat` | `cleanmgr /sagerun:65535` (maximum preset) | Varies, usually 1–3 GB |
| `component-store-cleanup.bat` | `DISM /StartComponentCleanup /ResetBase` (shrinks WinSxS) | 3–10 GB after a run of updates |
| `windows-update-cache.bat` | Clears `SoftwareDistribution\Download` | Varies, can be several GB after a large update |
| `enable-storage-sense.reg` | Recurring Storage Sense on (Recycle Bin > 30 days) | Ongoing cleanup |

## Suggested order

1. `windows-update-cache.bat` (frees disk space for DISM to work with)
2. `component-store-cleanup.bat` (5–15 min)
3. `disk-cleanup.bat` (the UI opens once to select checkboxes)
4. `enable-storage-sense.reg` (installs ongoing cleanup)

## Not included

- Clearing Prefetch — harmful; Windows takes weeks to relearn its launch-time optimizations.
- A `deltree`-based cleanup batch — that MS-DOS command no longer exists on Windows.
- Automatic cleanup of Downloads — the `128` key is **commented out** in the `.reg`; uncomment
  it if you want it.

## Reversal

- `enable-storage-sense.reg`: Settings → System → Storage → Storage Sense → Off.
- DISM `/ResetBase` is irreversible by design (but harmless once a machine is past its initial
  setup).
