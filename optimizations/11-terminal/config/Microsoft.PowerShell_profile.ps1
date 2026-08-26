[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidUsingInvokeExpression', '', Justification = 'oh-my-posh and zoxide both document Invoke-Expression as their official init step')]
[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidUsingCmdletAliases', '', Justification = 'This profile intentionally rebinds ls/cat/grep/etc. to Git for Windows coreutils, not to PowerShell''s built-in aliases')]
param()

#f45873b3-b655-43a6-b217-97c00aa0db58 PowerToys CommandNotFound module
Import-Module -Name Microsoft.WinGet.CommandNotFound
#f45873b3-b655-43a6-b217-97c00aa0db58

oh-my-posh init pwsh --config ~/AppData/Local/Programs/oh-my-posh/themes/powerlevel10k_rainbow.omp.json | Invoke-Expression

if (Get-Module -ListAvailable CompletionPredictor -ErrorAction SilentlyContinue) {
    Import-Module CompletionPredictor -ErrorAction SilentlyContinue
}

if ([Environment]::UserInteractive -and -not [Console]::IsOutputRedirected -and $Host.Name -eq 'ConsoleHost') {
    Set-PSReadLineOption -PredictionSource HistoryAndPlugin -PredictionViewStyle ListView -ErrorAction SilentlyContinue
    Set-PSReadLineOption -HistorySearchCursorMovesToEnd -MaximumHistoryCount 10000 -ErrorAction SilentlyContinue
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete -ErrorAction SilentlyContinue
}

$env:Path += ';C:\Program Files\Git\bin;C:\Program Files\Git\usr\bin;C:\Program Files\Git\mingw64\bin'

Set-Alias sh 'C:\Program Files\Git\bin\bash.exe'
Set-Alias ls 'C:\Program Files\Git\usr\bin\ls.exe'
Set-Alias rm 'C:\Program Files\Git\usr\bin\rm.exe'
Set-Alias mv 'C:\Program Files\Git\usr\bin\mv.exe'
Set-Alias cat 'C:\Program Files\Git\usr\bin\cat.exe'
Set-Alias grep 'C:\Program Files\Git\usr\bin\grep.exe'
Set-Alias awk 'C:\Program Files\Git\usr\bin\awk.exe'
Set-Alias sed 'C:\Program Files\Git\usr\bin\sed.exe'

function ll {
    if (Get-Command eza -ErrorAction SilentlyContinue) { eza -l --icons --git @args }
    else { ls -l @args }
}

if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}

if ((Get-Module -ListAvailable PSFzf -ErrorAction SilentlyContinue) -and (Get-Command fzf -ErrorAction SilentlyContinue)) {
    Import-Module PSFzf -ErrorAction SilentlyContinue
    Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r' -ErrorAction SilentlyContinue
}
