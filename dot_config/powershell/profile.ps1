# Homebrew (macOS, Linuxbrew): only if installed. "pwsh" is required, else brew may print sh syntax.
foreach ($brew in '/opt/homebrew/bin/brew', '/home/linuxbrew/.linuxbrew/bin/brew', '/usr/local/bin/brew') {
    if (Test-Path $brew) {
        & $brew shellenv pwsh | Out-String | Invoke-Expression
        break
    }
}

# Prompt shared with Windows, built-in PowerShell only (no oh-my-posh)
. "$HOME/.config/powershell/completion.ps1"
. "$HOME/.config/powershell/prompt.ps1"
