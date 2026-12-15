# Windows: Installation

Zurück zur [README](README.md). Die Schritte hier gelten nur für Windows (PowerShell, winget, scoop, Proxy).

## winget

```powershell
winget install Git.Git
winget install Google.Chrome
winget install JetBrains.Gateway
winget install TortoiseGit.TortoiseGit
winget install DEVCOM.JetBrainsMonoNerdFont
```

## scoop

```powershell
$env:HTTPS_PROXY="<proxy-url>"
$env:HTTP_PROXY="<proxy-url>"

[net.webrequest]::defaultwebproxy = new-object net.webproxy "<proxy-url>"

iex (new-object net.webclient).downloadstring('https://get.scoop.sh')
refreshenv
scoop config proxy <proxy-host:port>

scoop install sudo ripgrep lessmsi gow dark chezmoi 7zip
scoop bucket add extras
```

Die Proxy-Zeilen brauchst du nur hinter dem Firmen-Proxy. Ohne Proxy einfach weglassen. `<proxy-url>` ist dieselbe URL, die du bei `chezmoi init` eingetragen hast (z. B. `http://proxy.example.com:3128`).

## chezmoi auf Windows

Das Repo liegt unter `~/repos/dotfiles` (oder einem anderen Pfad). Den Pfad gibst du chezmoi einmal in der Config an, statt einen Symlink zu setzen:

```powershell
chezmoi init --source "$HOME\repos\dotfiles"
chezmoi diff
chezmoi apply
```

Danach reicht `chezmoi update`. Die Fragen aus `chezmoi init` beantwortest du für Windows genauso wie auf Linux und macOS. Zsh-Dateien und das Brewfile werden unter Windows ignoriert.

## PowerShell-Module

Das Profil liegt in `Documents/PowerShell/Microsoft.PowerShell_profile.ps1` und lädt den gemeinsamen Prompt aus `~/.config/powershell/prompt.ps1`.

```powershell
# nur mit eigenem PowerShell-Repository (Firmen-Mirror), sonst weglassen
Register-PSRepository -Name <repo-name> -SourceLocation <psrepository-url> -InstallationPolicy Trusted
install-module PSReadLine -Force
install-module PowerShellGet
install-module Get-ChildItemColor
```

## pre-commit

```powershell
winget install OpenJS.NodeJS.LTS
winget install Python.Python.3.10

pip install --upgrade pip
pip install pre-commit

$env:HTTPS_PROXY="<proxy-url>"
$env:HTTP_PROXY="<proxy-url>"

pre-commit install
pre-commit run -a
```
