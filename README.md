# Install Software

## windows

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

scoop install sudo starship ripgrep lessmsi gow dark chezmoi 7zip oh-my-posh
scoop bucket add extras
```

## Überall

### chezmoi.io

dotfiles Manager

```bash
chezmoi init https://github.com/hbre/dotfiles.git
chezmoi cd
git config user.email "hbre@users.noreply.github.com"
git config user.name "hbre"
```

### powershell prompt

```powershell
# if mirror
Register-PSRepository -Name powershellgallery-api-v2-remote -SourceLocation https://mirror.example.com/api/nuget/powershellgallery-api-v2-remote -InstallationPolicy Trusted
# endif mirror
Uninstall-Module oh-my-posh -AllVersions
install-module PSReadLine -Force
install-module PowerShellGet
install-module posh-git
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

# security

chezmoi secret keyring set --service=mirror --user=USERNAME
chezmoi secret keyring set --service=gitlab --user=USERNAME
