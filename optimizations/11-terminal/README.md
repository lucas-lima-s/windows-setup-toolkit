# 11-terminal

A replicable terminal setup: Windows Terminal + PowerShell profile + Oh My Posh + font +
Linux-style commands + modern tools, with VSCode-matching keybindings mirrored between Windows
Terminal and VSCode. Running `setup-terminal.ps1` on a new machine reproduces all of it.

> Unlike the other folders (registry tweaks), this one **installs software and copies
> dotfiles** — that's why it's **opt-in** and is **not** called by `apply-all.ps1`.

## Quick start

```powershell
powershell.exe -ExecutionPolicy Bypass -File .\setup-terminal.ps1
```

The script elevates to admin, backs up existing files (`_backup\`), sets the PowerShell
execution policy, installs via winget (Oh My Posh, Git, and the modern tools), installs the
FiraCode Nerd Font, installs the PowerShell modules, copies `settings.json`/the profile into
place, adjusts VSCode's `keybindings.json`, and runs a checklist. Flags: `-SkipModernTools`,
`-SkipVSCode`, `-Unattended`, `-Aggressive` (see the security note below).

## Everything this package changes on the system

> Full list for transparency (this package gets distributed). Everything is **reversible** via
> `_backup\` (see "Reversal"). Each item notes its **scope** and whether it needs **admin**.

### 1. Software installed (winget)

| Package (winget ID) | Action | Scope |
|---|---|---|
| `JanDeDobbeleer.OhMyPosh` | install/upgrade | user |
| `Git.Git` | install/upgrade (provides the Linux coreutils) | machine (UAC may prompt) |
| `eza-community.eza` | install | user¹ |
| `sharkdp.bat` | install | user¹ |
| `BurntSushi.ripgrep.MSVC` | install | user¹ |
| `sharkdp.fd` | install | user¹ |
| `junegunn.fzf` | install | user¹ |
| `ajeetdsouza.zoxide` | install | user¹ |

¹ Skipped with `-SkipModernTools`.

### 2. Font

- **FiraCode Nerd Font** installed via `oh-my-posh font install FiraCode`.

### 3. PowerShell modules (PSGallery, CurrentUser scope)

- `CompletionPredictor`, `Microsoft.WinGet.CommandNotFound`, `PSReadLine`, `PSFzf`.
- Enables the **NuGet** provider and marks **PSGallery as Trusted** (needed to install without
  a prompt).

### 4. Files overwritten (backed up automatically first)

| File | Path |
|---|---|
| Windows Terminal settings | `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json` |
| PowerShell profile | `$PROFILE.CurrentUserCurrentHost` (e.g. `Documents\PowerShell\Microsoft.PowerShell_profile.ps1`) |
| VSCode keybindings² | `%APPDATA%\Code\User\keybindings.json` |

² Skipped with `-SkipVSCode`. Backups are timestamped under `_backup\`.

**The WT `settings.json` ends up with:** the **Sonokai Shusia** color scheme (plus JetBrains
Darcula and Ubuntu-18.04), the **FiraCode Nerd Font**, `elevate: false` by default, and the full
keymap (see "Shortcuts"). **`ctrl+v` is `unbound`** (block paste via PSReadLine) and the
terminal's own paste moves to **`ctrl+shift+v`**.

**The profile ends up:** launching Oh My Posh (the `powerlevel10k_rainbow` theme), importing
`Microsoft.WinGet.CommandNotFound`, configuring PSReadLine (`MenuComplete` on Tab, a 10k-entry
history, `HistoryAndPlugin`/`ListView` prediction), putting Git on PATH plus Linux-style aliases
(`sh ls rm mv cat grep awk sed`), `ll` via `eza` when available, and — if installed —
`zoxide` (`z`), `PSFzf` (`Ctrl+R`/`Ctrl+T`), and `CompletionPredictor`.

**The VSCode `keybindings.json` ends up with:** `ctrl+n` → new file, `ctrl+alt+o` → Go to Symbol
in Workspace, `ctrl+1..8` → tab 1..8, `ctrl+9` → last tab.

### 5. ExecutionPolicy

- By default, `powershell-executionpolicy.bat` sets **RemoteSigned** on `LocalMachine`
  (**needs admin**) and `CurrentUser`. With `-Aggressive`, the script sets **Bypass** instead —
  see the security note below.

### 6. PATH and launchers

- Creates `..\..\bin\term.cmd` and `terminal.cmd` (in `Toolkit\bin`).
- Adds `Toolkit\bin` to the **user PATH** (User scope, no admin needed).

### 7. Not persistent (runtime only / offered at the end)

- `setup-terminal.ps1` **auto-elevates** (UAC) at startup.
- To take effect: **reopen Windows Terminal** (settings/profile) and **restart Explorer**
  (for the launchers' PATH entry).

> **Security note (read this before running it on a machine you share):** by default this
> package now ships `elevate: false` and **RemoteSigned**, matching Windows' own defaults. The
> `-Aggressive` flag restores the author's original, more convenient-but-less-safe choices:
> every terminal profile opens elevated, and ExecutionPolicy is set to **Bypass**. Use it only
> on a machine you fully control.

## Files

| File | What it does | Effectiveness |
|---|---|---|
| `setup-terminal.ps1` | Full replicator (backup + install + copy + VSCode + validation) | HIGH |
| `powershell-executionpolicy.bat` | ExecutionPolicy = RemoteSigned (moved from `10-developer`) | HIGH |
| `config/windows-terminal-settings.json` | WT settings (Sonokai Shusia scheme, FiraCode Nerd Font, `elevate: false`, full keymap) | HIGH |
| `config/Microsoft.PowerShell_profile.ps1` | Modernized profile (Oh My Posh, Linux aliases, zoxide/fzf/eza guarded) | HIGH |
| `config/powerlevel10k_rainbow.omp.json` | Pinned Oh My Posh theme (a copy, for reproducibility) | MEDIUM |

## What gets captured

- **Windows Terminal**: the **Sonokai Shusia** color scheme (plus JetBrains Darcula and
  Ubuntu-18.04), the **FiraCode Nerd Font**, `elevate: false` by default, 140×30 initial size.
- **PowerShell profile**: Oh My Posh with the `powerlevel10k_rainbow` theme,
  `Microsoft.WinGet.CommandNotFound`, PSReadLine (`HistoryAndPlugin` + `ListView`), Git on PATH
  plus **Linux-style aliases** (`sh ls rm mv cat grep awk sed`, `ll`).
- **Modern tools** (alongside the aliases, under their own names): `eza`, `bat`, `rg`
  (ripgrep), `fd`, `fzf`, `zoxide`.

## Shortcuts — Windows Terminal

| Key | Action | Key | Action |
|---|---|---|---|
| `ctrl+n` | new tab | `ctrl+w` | close tab |
| `ctrl+1`..`ctrl+8` | go to tab 1..8 | `ctrl+9` | go to the **9th** tab |
| `ctrl+tab` / `ctrl+shift+tab` | next / previous tab | `ctrl+shift+n` | new window |
| `alt+shift+d` | split pane | `ctrl+shift+w` | close pane |
| `alt+←↑↓→` | move focus between panes | `alt+shift+←↑↓→` | resize pane |
| `ctrl+=` / `ctrl+-` / `ctrl+0` | zoom in / out / reset | `ctrl+shift+p` | command palette |
| `ctrl+shift+f` | find | `ctrl+c` | copy |
| `ctrl+v` | paste (PSReadLine, block) | `ctrl+shift+v` | paste (terminal, for cmd/bash) |

> Windows Terminal has no "last tab" action, so `ctrl+9` literally goes to the **9th** tab.
> `ctrl+t` is deliberately left **unbound** — it's fzf's `Ctrl+T` file search.

**Caveat:** WT now intercepts `ctrl+w`, `ctrl+1..9`, `ctrl+n`, etc. — TUI apps running inside WT
(e.g. `vim`, where `ctrl+w` is a window prefix) stop receiving those keys, and `ctrl+n` stops
navigating PSReadLine's history.

## Shortcuts — VSCode (applied to `keybindings.json`, with a backup first)

| Key | Becomes | Was |
|---|---|---|
| `ctrl+n` | new file | "Go to Symbol in Workspace" |
| `ctrl+alt+o` | Go to Symbol in Workspace | previously on `ctrl+n` |
| `ctrl+1`..`ctrl+8` | go to tab 1..8 (`openEditorAtIndex`) | focused an editor group |
| `ctrl+9` | last tab in the group | focused group 9 |

> **Trade-off:** `ctrl+1..9` stops **focusing editor groups**. If VSCode Settings Sync is on,
> this change propagates to your other machines on its own.

## Opening Windows Terminal in a folder from Explorer (the `term` shortcut)

Type **`term`** (or `terminal`) into Explorer's address bar to open Windows Terminal (default
profile, theme, keymap) **in the current folder**. It's the same idea as typing `cmd`, but for
this terminal setup.

- Launchers: `..\..\bin\term.cmd` and `terminal.cmd` (in `Toolkit\bin`, outside `optimizations`),
  containing `@start "" wt -d "%cd%"`.
- `setup-terminal.ps1` creates these `.cmd` files (if missing) and adds `Toolkit\bin` to the
  **user PATH**. Afterward you need to **restart Explorer** (or sign out/in) for the address bar
  to pick up the new PATH.
- The name `cmd` was deliberately avoided — it would shadow the system's real `cmd.exe`.

## Linux-style aliases (kept)

`ls cat grep rm mv awk sed sh` keep pointing at Git for Windows' bundled coreutils. The modern
tools sit **alongside** them (`eza`, `bat`, `rg`, `fd`) without shadowing the aliases. Only `ll`
switches to `eza --icons --git` when it's available (falling back to `ls -l` otherwise).

## Multiline paste executing line by line — cause and fix

Symptom: pasting a multi-line command turns every line break into an Enter key press, so the
command runs halfway through, one line at a time.

**Real cause (documented in `about_PSReadLine_Functions`):** there are two different ways to
paste, and `Ctrl+V` was bound to the wrong one.

- PSReadLine's **`Paste`** function pastes the **entire buffer at once** — the parser receives
  everything together, multiline structure intact, and only runs it on Enter.
- Windows Terminal's own **`paste`** action injects characters **one at a time**, and every
  `\n` sends the buffer to the parser → **line by line**.

The default `settings.json` bound `ctrl+v` to Windows Terminal's `paste` action, which
intercepted `Ctrl+V` before PSReadLine ever saw it — breaking multiline paste the same way
regardless of what the profile did.

**Fix applied** (in `config/windows-terminal-settings.json`):

```jsonc
{ "command": "unbound",   "keys": "ctrl+v" }        // Ctrl+V goes to PSReadLine (block paste)
{ "command": "paste",     "keys": "ctrl+shift+v" }  // the terminal's own paste moves to Ctrl+Shift+V (cmd/bash)
```

Result: **Ctrl+V** pastes multiline content as a single block (PSReadLine); **Ctrl+Shift+V**
keeps the terminal's own paste available for shells without PSReadLine.

## Reversal

Restore from `_backup\` (timestamped files):

```powershell
# Windows Terminal
Copy-Item .\_backup\windows-terminal-settings-<timestamp>.json "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json" -Force
# Profile
Copy-Item .\_backup\powershell-profile-<timestamp>.ps1 $PROFILE.CurrentUserCurrentHost -Force
# VSCode keybindings
Copy-Item .\_backup\vscode-keybindings-<timestamp>.json "$env:APPDATA\Code\User\keybindings.json" -Force
```
