## CLONE ##
```bash
git clone https://gist.github.com/hbre/78d425a92cfc338a84e55183fc863cc3 c:\\dev\\.hbre.gist
git clone https://gist.github.com/hbre/78d425a92cfc338a84e55183fc863cc3 d:\\dev\\.hbre.gist
git clone https://gist.github.com/hbre/78d425a92cfc338a84e55183fc863cc3 ~/dev/.hbre.gist
```

## APPEND TO gitconfig

``` 
[include]
  path = d:/dev/.hbre.gist/.gitconfig
  
[alias]
  update-hbre-gist = "!cd d:/dev/.hbre.gist; git pull; cd -"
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

## INSTALL SCOOP

```powershell
[net.webrequest]::defaultwebproxy = new-object net.webproxy "http://127.0.0.1:3128"
iex (new-object net.webclient).downloadstring('https://get.scoop.sh')
refreshenv
scoop config proxy http://127.0.0.1:3128
scoop install concfg
refreshenv
concfg import powershell-default
```




