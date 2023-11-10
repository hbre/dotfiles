# Import-Module Microsoft.PowerShell.Utility
# Import-Module Microsoft.PowerShell.Management

# $script:PSModuleAutoLoadingPreference = "ModuleQualified"

# $time = Measure-Command {
# Write-Host "PSModulePath...".PadLeft(70) -foregroundcolor green -NoNewline
# $p = [Environment]::GetEnvironmentVariable("PSModulePath")
# $p = "$PSScriptRoot\Modules\; $p"
# [Environment]::SetEnvironmentVariable("PSModulePath", $p)	
# }
# Write-Host "$($time.Milliseconds)ms"

$time = Measure-Command {
    $ChocolateyProfile = "$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"
    if (Test-Path($ChocolateyProfile)) {
        Write-Host "ChocolateyProfile...".PadLeft(70) -ForegroundColor green -NoNewline
        Import-Module "$ChocolateyProfile"
    }
    else {
        Write-Host "choco parts... ".PadLeft(70) -ForegroundColor green -NoNewline
        . "$PSScriptRoot\Scripts\Write-FunctionCallLogMessage.ps1"
        . "$PSScriptRoot\Scripts\Get-EnvironmentVariable.ps1"
        . "$PSScriptRoot\Scripts\Get-EnvironmentVariableNames.ps1"
        . "$PSScriptRoot\Scripts\Update-SessionEnvironment.ps1"
    }
}
Write-Host "$($time.Milliseconds)ms"


$time = Measure-Command {
    Write-Host "functions: define... ".PadLeft(70) -ForegroundColor green -NoNewline
    function Test-Administrator {
        $user = [Security.Principal.WindowsIdentity]::GetCurrent();
        (New-Object Security.Principal.WindowsPrincipal $user).IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)
    }

    function GitVersion() { 
        dotnet gitversion
        Write-Host "Hint: Shortcut klappt nur ohne Parameter, sonst dotnet gitversion... nutzen! " -ForegroundColor Green
    }

    function which($name) {
        Get-Command $name | Select-Object -ExpandProperty Definition
    }

    Set-Alias -Name ngen -Value "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\ngen.exe"
    Set-Alias -Name bc -Value "C:\Program Files\Beyond Compare 4\BCompare.exe"

    function hbr-change-njunit-logger {
        dotnet remove package JUnitTestLogger
        dotnet add package JunitXml.TestLogger
    }    

    function hbr-GIT_SET_CONFIG {
        Write-Host "git config: Set configuration..." -ForegroundColor green -NoNewline
        $time = Measure-Command {
            git.exe config --global push.default simple
            git.exe config --global core.ignorecase false
            git.exe config --global --bool pull.rebase true
            git.exe config --global core.autocrlf true
            git.exe config --global diff.colorMoved true
        }
        Write-Host "$($time.Milliseconds)ms"
    }

    function hbr-Enable-Proxy-localhost {
		$proxy = "http://127.0.0.1:3128"
		$no_proxy = "10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,127.0.0.1"
        [Environment]::SetEnvironmentVariable("http_proxy", $proxy)
        [Environment]::SetEnvironmentVariable("https_proxy", $proxy)
		[Environment]::SetEnvironmentVariable("HTTP_PROXY", $proxy)
        [Environment]::SetEnvironmentVariable("HTTPS_PROXY", $proxy)
        [Environment]::SetEnvironmentVariable("no_proxy", $no_proxy)
		[Environment]::SetEnvironmentVariable("NO_PROXY", $no_proxy)
        hbr-Show-Proxy
    }

    function hbr-Disable-Proxy {
        [Environment]::SetEnvironmentVariable("http_proxy", $null)
        [Environment]::SetEnvironmentVariable("https_proxy", $null)
		[Environment]::SetEnvironmentVariable("HTTP_PROXY", $null)
        [Environment]::SetEnvironmentVariable("HTTPS_PROXY", $null)
        [Environment]::SetEnvironmentVariable("no_proxy", $null)
		[Environment]::SetEnvironmentVariable("NO_PROXY", $null)
        hbr-Show-Proxy
    }

    function hbr-Show-Proxy {
       Write-Host " http_proxy $env:http_proxy"
	   Write-Host "https_proxy $env:https_proxy"
	   Write-Host " HTTP_PROXY $env:HTTP_PROXY"
	   Write-Host "HTTPS_PROXY $env:HTTPS_PROXY"
	   Write-Host "   NO_PROXY $env:NO_PROXY"
    } 
	

    function hbr-SyncPsModules {
        $path = $Env:PSModulePath.Split(';');
        $modules = "$PSScriptRoot\Modules"

        bc /solo $modules $path[0]
    }

    function hbr-Install-Modules {
        Install-Module CredentialManager -Force
        Install-Module Get-ChildItemColor -Force
        Install-Module OAuth2PS -Force
        Install-Module posh-git -Force
        Install-Module PPS -Force
        Install-Module PSReadLine -Force
    }
	
    function hbr-setup-pre-commit {
        $env:http_proxy="http://:3128"
        $env:https_proxy="http://:3128"        
        pre-commit autoupdate
        pre-commit install --install-hooks
        $env:https_proxy=""
        $env:http_proxy=""
    }
    function hbr-getdotfiles {
        $oldLoc = Get-Location
        Set-Location $PSScriptRoot
        git status
        Set-Location $oldLoc		
    }
	
    function hbr-vscodedotfiles {	
        code (Get-Item $PSScriptRoot).parent
    }
}
Write-Host "$($time.Milliseconds)ms"

$time = Measure-Command {
    Write-Host "Environment: TERM, LESSCHARSET...".PadLeft(70) -ForegroundColor green -NoNewline
    [Environment]::SetEnvironmentVariable("TERM", "cygwin")
    [Environment]::SetEnvironmentVariable("LESSCHARSET", "utf-8")
		
    [Environment]::SetEnvironmentVariable('GIT_SSH', "C:\Windows\System32\OpenSSH\ssh.exe")
    
}
Write-Host "$($time.Milliseconds)ms"

$time = Measure-Command {
    Write-Host "nuke, dotnet, ... ".PadLeft(70) -ForegroundColor green -NoNewline
    Register-ArgumentCompleter -Native -CommandName nuke -ScriptBlock {
        param($commandName, $wordToComplete, $cursorPosition)
        nuke :complete "$wordToComplete" | ForEach-Object {
            [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
        }
    }
    # PowerShell parameter completion shim for the dotnet CLI 
    Register-ArgumentCompleter -Native -CommandName dotnet -ScriptBlock {
        param($commandName, $wordToComplete, $cursorPosition)
        dotnet complete --position $cursorPosition "$wordToComplete" | ForEach-Object {
            [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
        }
    }
}
Write-Host "$($time.Milliseconds)ms"


$time = Measure-Command { 
    Write-Host "Get-ChildItemColor... ".PadLeft(70) -ForegroundColor green -NoNewline
    Import-Module Get-ChildItemColor  
            
    Set-Alias l Get-ChildItemColor -Option AllScope
    Set-Alias dir Get-ChildItemColor -Option AllScope
    Set-Alias ls Get-ChildItemColorFormatWide -Option AllScope
    Set-Alias ll Get-ChildItemColor -Option AllScope
}
Write-Host "$($time.Milliseconds)ms"

$time = Measure-Command {
    Write-Host "posh-git... ".PadLeft(70) -ForegroundColor green -NoNewline
      
    Import-Module posh-git
}
Write-Host "$($time.Milliseconds)ms"
        
# $time = Measure-Command {
# 
#     Write-Host "lab completion (from https://github.com/lighttiger2505/lab)... ".PadLeft(70) -foregroundcolor green -NoNewline
#     lab completion powershell | Out-String | Invoke-Expression
# }
# Write-Host "$($time.Milliseconds)ms"

$time = Measure-Command {
    Write-Host "glab completion... (from https://github.com/profclems/glab#scoop) ".PadLeft(70) -ForegroundColor green -NoNewline
    glab completion --shell powershell | Out-String | Invoke-Expression
}
Write-Host "$($time.Milliseconds)ms"

# $time = Measure-Command {
#     Write-Host "oh-my-posh... ".PadLeft(70) -ForegroundColor green -NoNewline
    
# oh-my-posh init pwsh | Invoke-Expression    
# Set-PoshPrompt hbr
# }
# Write-Host "$($time.Milliseconds)ms"


Write-Host "Set-PSReadLineOption... ".PadLeft(70) -ForegroundColor green -NoNewline
$time = Measure-Command {
    Import-Module PsReadLine
	
    Get-Module PsReadLine
    Set-PSReadlineKeyHandler -Key Tab -Function MenuComplete
    Set-PSReadLineOption -PredictionViewStyle ListView -PredictionSource History -HistoryNoDuplicates 
}
Write-Host "$($time.Milliseconds)ms"

Write-Host "starship init powershell... ".PadLeft(70) -ForegroundColor green -NoNewline
$time = Measure-Command {
    function Invoke-Starship-PreCommand {
        $shortuser = $env:USERNAME
        if ($shortuser -eq "USERNAME") {
            $shortuser = "user-placeholder"
        }
        $hostName = $env:COMPUTERNAME
        if ($hostName.StartsWith("LAPTOP")) {
            $hostName = "host-placeholder"
        }
        $host.ui.Write("`e]0; PS> $shortuser@$hostName`: $pwd `a")
    }
 
    $ENV:STARSHIP_CONFIG = "$($ENV:USERPROFILE)\GitHub\dotfiles\starship.toml"
    Invoke-Expression (&starship init powershell)    
}
Write-Host "$($time.Milliseconds)ms"

