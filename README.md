# Install Software

## INSTALL SCOOP

```powershell
$env:HTTPS_PROXY="http://127.0.0.1:3128"
$env:HTTP_PROXY="http://127.0.0.1:3128"

[net.webrequest]::defaultwebproxy = new-object net.webproxy "http://127.0.0.1:3128"

iex (new-object net.webclient).downloadstring('https://get.scoop.sh')
refreshenv
scoop config proxy 127.0.0.1:3128
```

### install basics

```powershell
scoop install sudo starship ripgrep lessmsi gow dark chezmoi 7zip oh-my-posh

Register-PSRepository -Name powershellgallery-api-v2-remote -SourceLocation https://mirror.example.com/api/nuget/powershellgallery-api-v2-remote -InstallationPolicy Trusted
install-module PSReadLine -Force
install-module PowerShellGet
install-module posh-git
install-module Get-ChildItemColor
Uninstall-Module oh-my-posh -AllVersions
```

## chezmoi

```bash
chezmoi init https://github.com/hbre/dotfiles.git
chezmoi cd
git config user.email "hbre@users.noreply.github.com"
git config user.name "hbre"
```

### concfg

```powershell
scoop install concfg
refreshenv
concfg import powershell-default
```

## INSTALL oh-my-push

```powershell
iex (new-object net.webclient).downloadstring('https://get.scoop.sh')
scoop install https://github.com/JanDeDobbeleer/oh-my-posh3/releases/latest/download/oh-my-posh.json
```

## UPDATE

```powershell
scoop update oh-my-posh
```

## CLONE

```bash
git clone https://gist.github.com/hbre/78d425a92cfc338a84e55183fc863cc3 c:\\dev\\.hbre.gist
git clone https://gist.github.com/hbre/78d425a92cfc338a84e55183fc863cc3 d:\\dev\\.hbre.gist
git clone https://gist.github.com/hbre/78d425a92cfc338a84e55183fc863cc3 ~/dev/.hbre.gist
```

## APPEND TO gitconfig

```config
[includeIf "gitdir/i:D:/GitHub/"]
  path = D:/GitHub/.gitconfig.priv

[includeIf "gitdir/i:D:/dev/"]
  path = D:/dev/.gitconfig.managed

[include]
  path = D:/GitHub/dotfiles/.gitconfig
```

## APPEND TO gitconfig (C - DEV)

```
[include]
  path = c:/dev/.hbre.gist/.gitconfig
  
[alias]
  update-hbre-gist = "!cd c:/dev/.hbre.gist; git pull; cd -"
```

## ON OS X APPEND TO gitconfig

```
[include]
  path = ~/dev/.hbre.gist/.gitconfig
  
[alias]
  update-hbre-gist = "!cd ~/dev/.hbre.gist; git pull; cd -"
```

## INSTALL STUFF

```
dotnet tool install --global git-istage
dotnet tool install --global git-status-cli
```

## SET PROXY

```
git config --global http.https://*.github.com.proxy http://127.0.0.1:3128
```
