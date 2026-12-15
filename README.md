# Install Software

## Überall

### chezmoi.io

dotfiles Manager. Beim ersten `chezmoi init` wird gefragt, ob es ein Work-Rechner ist (`work`); davon hängen Brewfile, Git-Config und Proxy ab.
Auf Work-Rechnern fragt `chezmoi init` zusätzlich nach der Firmen-Domain und nur noch den Host-Präfixen (GitLab, mirror, Proxy) und den `no_proxy`-Domains. Die Werte stehen nur lokal in `~/.config/chezmoi/chezmoi.toml`, nicht im Repo. Nach Änderungen an `.chezmoi.toml.tmpl` einmal `chezmoi init` wiederholen.

```bash
chezmoi init https://github.com/hbre/dotfiles.git
chezmoi cd
git config user.email "hbre@users.noreply.github.com"
git config user.name "hbre"
```

### Prompt

Zsh und PowerShell nutzen einen Prompt ohne zusätzliche Tools (kein oh-my-posh, starship oder posh-git), so dass er auch auf Work-Rechnern ohne Installation läuft: [dot_zshrc.tmpl](dot_zshrc.tmpl) und [dot_config/powershell/prompt.ps1](dot_config/powershell/prompt.ps1). Für das Branch-Symbol wird eine Nerd Font im Terminal gebraucht.

## macOS / Linux

### Homebrew

Das Brewfile wird von chezmoi nach `~/.config/homebrew/Brewfile` gerendert. Es enthält Blöcke für alle Rechner, Work, Work mac, privat und privat mac; auf Work-Rechnern kommen nur die dienstlich erlaubten Pakete.

```bash
brew bundle --file=~/.config/homebrew/Brewfile        # installieren
brew bundle check --file=~/.config/homebrew/Brewfile  # nur prüfen
```

### PowerShell (pwsh)

Das Profil liegt in `~/.config/powershell/profile.ps1` und lädt den gemeinsamen Prompt.

## Windows

### winget

```powershell
winget install Git.Git
winget install Google.Chrome
winget install JetBrains.Gateway
winget install TortoiseGit.TortoiseGit
winget install DEVCOM.JetBrainsMonoNerdFont
```

### scoop.sh

```powershell
$env:HTTPS_PROXY="http://127.0.0.1:3128"
$env:HTTP_PROXY="http://127.0.0.1:3128"

[net.webrequest]::defaultwebproxy = new-object net.webproxy "http://127.0.0.1:3128"

iex (new-object net.webclient).downloadstring('https://get.scoop.sh')
refreshenv
scoop config proxy 127.0.0.1:3128

scoop install sudo ripgrep lessmsi gow dark chezmoi 7zip
scoop bucket add extras
```

### PowerShell-Module

Profil: `Documents/PowerShell/Microsoft.PowerShell_profile.ps1`, lädt ebenfalls den gemeinsamen Prompt aus `~/.config/powershell/prompt.ps1`.

```powershell
# if mirror
Register-PSRepository -Name powershellgallery-api-v2-remote -SourceLocation https://<mirror-host>/api/nuget/powershellgallery-api-v2-remote -InstallationPolicy Trusted
# endif mirror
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

$env:HTTPS_PROXY="http://127.0.0.1:3128"
$env:HTTP_PROXY="http://127.0.0.1:3128"

pre-commit install
pre-commit run -a
```

## INSTALL STUFF

```sh
dotnet tool install --global csharpier
dotnet tool install --global diffenginetray
dotnet tool install --global dotnet-ef
dotnet tool install --global dotnet-rimraf
dotnet tool install --global dotnet-typegen
dotnet tool install --global dotnetcampus.updatealldotnettools
dotnet tool install --global entityframeworkcore.generator
dotnet tool install --global git-istage
dotnet tool install --global git-istage
dotnet tool install --global git-status-cli
dotnet tool install --global gitversion.tool
dotnet tool install --global jetbrains.dotcover.globaltool
dotnet tool install --global linq2db.cli
dotnet tool install --global microsoft.sqlpackage
dotnet tool install --global microsoft.web.librarymanager.cli
dotnet tool install --global nuke.globaltool
```

### work machine

```sh
dotnet tool install --global placeholder-tool
```

## security

chezmoi secret keyring set --service=mirror --user=<gitlabuser>
chezmoi secret keyring set --service=gitlab --user=<gitlabuser>
