# Install Software

Dotfiles und Setup für Linux, macOS und Windows, verwaltet mit [chezmoi](https://chezmoi.io).

- **Windows:** siehe [windows.install.md](windows.install.md) (winget, scoop, Proxy, PowerShell, pre-commit).

## Neuer Rechner (Linux und macOS)

### Default dotfiles folder
```bash
chezmoi init https://github.com/hbre/dotfiles.git
```

### special clone location
```bash
git clone https://github.com/hbre/dotfiles.git ~/repos/dotfiles
mkdir -p ~/.local/share && ln -s ~/repos/dotfiles ~/.local/share/chezmoi
chezmoi init
chezmoi diff
chezmoi apply
```

Der Symlink sorgt dafür, dass `chezmoi` ohne `--source` das Repo unter `~/repos/dotfiles` nutzt. Er muss vor `chezmoi init` existieren, sonst legt chezmoi am Standardpfad ein leeres Repo an.
Ohne Symlink geht es auch mit `sourceDir = "/home/<user>/repos/dotfiles"` in `~/.config/chezmoi/chezmoi.toml`.

Danach reicht `chezmoi update`, um Änderungen aus dem Repo zu holen und anzuwenden.

## chezmoi-Fragen

`chezmoi init` fragt beim ersten Lauf ab (nach Änderungen an `.chezmoi.toml.tmpl` einmal erneut `chezmoi init`):

- `workstation`: Workstation oder Dev-Rechner mit vollem Setup (fzf, direnv, Kiro, ...). Nein heißt Server: nur Basis-Zsh mit Prompt.
- `managed`: verwalteter Rechner (z. B. Work-Laptop) mit eingeschränktem Paketset. Davon hängt das Brewfile ab.
- `docker`, `podman`: Container-Engines, unabhängig voneinander (keine, eine oder beide). Steuern die Pakete im Brewfile. Mit `docker` wird außerdem `~/.docker/cli-plugins/docker-compose` verlinkt, sobald das brew-Paket installiert ist, also nach `brew bundle` noch einmal `chezmoi apply` ausführen.
- `gitlab`: Firmen-GitLab benutzen. Davon hängen Git-Credentials und glab ab.
- `proxy`: Proxy-URL, z. B. `http://proxy.example.com:3128`. Leer lassen für keinen Proxy. Danach fragt `noproxy` nach, die Ausnahmen (kommagetrennt). Die Werte landen in PowerShell-Profil, `pip.ini`, `.npmrc` und `.gitconfig`.
- `pipindex`, `npmregistry`: Paket-Index-URLs, z. B. eines Firmen-Mirrors. Leer lassen für die öffentlichen Standard-Index.
- `gitlab`: Firmen-GitLab. Dann fragt `companydomain` und `gitlabprefix` nach.
- `fullname`: dein Name für Git-Commits (`user.name`).
- `username`: Standard-Benutzername. Der Prompt zeigt den Benutzernamen nicht an, solange er mit diesem Wert beginnt, nicht auf eine Ziffer endet und mindestens 5 Zeichen lang ist. Vorschlag ist der aktuelle Login-Name.
- E-Mail: vollständige Adresse oder nur der GitHub-Benutzername. Ohne `@` wird `<name>@users.noreply.github.com` daraus.
- iTerm2 ja/nein, Workstation ja/nein.

Die Werte stehen nur lokal in `~/.config/chezmoi/chezmoi.toml`, nicht im Repo.

Die Git-Identität (`user.name`, `user.email`) kommt aus `chezmoi init`. Im Repo selbst kannst du sie bei Bedarf lokal überschreiben:

```bash
git -C ~/repos/dotfiles config user.email "<deine-E-Mail>"
git -C ~/repos/dotfiles config user.name "<dein Name>"
```

Config für `zsh`, `pwsh`, Homebrew und `glab` wird nur angelegt, wenn das jeweilige Programm installiert ist, ebenso die Git-Einträge für `git-lfs`, `gh` und `glab`. Nach einer Neuinstallation `chezmoi apply` erneut ausführen.

## Zsh

Die Basis-Config läuft auf allen Rechnern, auch auf Servern. `dot_zshrc.tmpl` enthält nur Umgebung, History und Shell-Optionen und lädt aus `dot_config/zsh/` die Module `completion.zsh`, `keys.zsh`, `plugins.zsh` und `prompt.zsh`. Bash ist genauso aufgebaut (`dot_config/bash/`). Auf Workstations kommen Extras aus `dot_config/zsh/workstation.zsh.tmpl` dazu.

Auf Servern installierst du Zsh und die beiden Plugins über den Paketmanager. Die Pfade findet die Config automatisch:

```bash
sudo apt install zsh zsh-autosuggestions zsh-syntax-highlighting    # Debian, Ubuntu, Mint
sudo dnf install zsh zsh-autosuggestions zsh-syntax-highlighting    # Fedora
sudo pacman -S zsh zsh-autosuggestions zsh-syntax-highlighting      # Arch
chsh -s "$(command -v zsh)"
```

### Prompt

Bash, Zsh und PowerShell nutzen denselben zweizeiligen Prompt mit farbigen Segmenten, ohne zusätzliche Tools (kein oh-my-posh, starship oder posh-git): [prompt.bash](dot_config/bash/prompt.bash.tmpl), [prompt.zsh](dot_config/zsh/prompt.zsh.tmpl) und [prompt.ps1](dot_config/powershell/prompt.ps1.tmpl). Für die Pfeile und das Branch-Symbol braucht das Terminal eine Nerd Font.

## Homebrew (macOS und Linux)

Das Brewfile wird von chezmoi nach `~/.config/homebrew/Brewfile` gerendert. Es enthält Blöcke für alle Rechner, Docker, Podman, Managed, Managed mac, privat und privat mac; auf verwalteten Rechnern kommen nur die erlaubten Pakete.

```bash
brew bundle --file=~/.config/homebrew/Brewfile        # installieren
brew bundle check --file=~/.config/homebrew/Brewfile  # nur prüfen
```

## PowerShell (pwsh)

Das Profil liegt in `~/.config/powershell/profile.ps1` und lädt den gemeinsamen Prompt.

## dotnet-Tools

```sh
dotnet tool install --global csharpier
dotnet tool install --global diffenginetray
dotnet tool install --global dotnet-ef
dotnet tool install --global dotnet-rimraf
dotnet tool install --global dotnet-typegen
dotnet tool install --global dotnetcampus.updatealldotnettools
dotnet tool install --global entityframeworkcore.generator
dotnet tool install --global git-istage
dotnet tool install --global git-status-cli
dotnet tool install --global gitversion.tool
dotnet tool install --global jetbrains.dotcover.globaltool
dotnet tool install --global linq2db.cli
dotnet tool install --global microsoft.sqlpackage
dotnet tool install --global microsoft.web.librarymanager.cli
dotnet tool install --global nuke.globaltool
```

## Security

Das Repo enthält keine Zugangsdaten. Tokens landen im Schlüsselbund des Systems, nicht in dieser Config. Für GitLab auf Rechnern mit `gitlab`-Flag meldet sich `glab` selbst an:

```bash
glab auth login --hostname <gitlabhost>
```
