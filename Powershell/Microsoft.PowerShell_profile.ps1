$time = Measure-Command {
    Write-Host "PSModulePath..." -foregroundcolor green -NoNewline
    $p = [Environment]::GetEnvironmentVariable("PSModulePath")
    $p = "D:\github\dotfiles\Powershell\Modules\;$p"
    [Environment]::SetEnvironmentVariable("PSModulePath", $p)
}
Write-Host $time.TotalSeconds

$time = Measure-Command {
    Write-Host "choco parts... " -foregroundcolor green -NoNewline
    . "D:\github\dotfiles\Powershell\Scripts\Write-FunctionCallLogMessage.ps1"
    . "D:\github\dotfiles\Powershell\Scripts\Get-EnvironmentVariable.ps1"
    . "D:\github\dotfiles\Powershell\Scripts\Get-EnvironmentVariableNames.ps1"
    . "D:\github\dotfiles\Powershell\Scripts\Update-SessionEnvironment.ps1"
}
Write-Host $time.TotalSeconds

$time = Measure-Command {
    Write-Host "functions: define... " -foregroundcolor green -NoNewline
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

    Set-Alias ngen "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\ngen.exe"

    function hbr-GIT_SET_CONFIG {
        Write-Host "git config: Set configuration..." -foregroundcolor green -NoNewline
        $time = Measure-Command {
            git.exe config --global push.default simple
            git.exe config --global core.ignorecase false
            git.exe config --global --bool pull.rebase true
            git.exe config --global core.autocrlf true
            git.exe config --global diff.colorMoved true
        }
        Write-Host $time.TotalSeconds
    }

    function hbr-Proxy-Enable {
        [Environment]::SetEnvironmentVariable("http_proxy", "127.0.0.1:8081", "User")
        [Environment]::SetEnvironmentVariable("https_proxy", "127.0.0.1:8081", "User")
        [Environment]::SetEnvironmentVariable("no_proxy", "internal.example.com", "User")
        Proxy-Print
    }

    function hbr-Proxy-Disable {
        [Environment]::SetEnvironmentVariable("http_proxy", $null, "User")
        [Environment]::SetEnvironmentVariable("https_proxy", $null, "User")
        [Environment]::SetEnvironmentVariable("no_proxy", $null, "User")
        Proxy-Print
    }

    function hbr-Proxy-Print {
        [Environment]::GetEnvironmentVariable("http_proxy", "User")
        [Environment]::GetEnvironmentVariable("https_proxy", "User")
        [Environment]::GetEnvironmentVariable("no_proxy", "User")
    } 
}
Write-Host $time.TotalSeconds


$time = Measure-Command {
    Write-Host "Environment: TERM, LESSCHARSET..." -foregroundcolor green -NoNewline
    [Environment]::SetEnvironmentVariable("TERM", "cygwin")
    [Environment]::SetEnvironmentVariable("LESSCHARSET", "utf-8")
		
    [Environment]::SetEnvironmentVariable('GIT_SSH', "C:\Windows\System32\OpenSSH\ssh.exe")
    
}
Write-Host $time.TotalSeconds



$time = Measure-Command {
    Write-Host "ChocolateyProfile..." -foregroundcolor green -NoNewline
    $ChocolateyProfile = "$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"
    if (Test-Path($ChocolateyProfile)) {
        Import-Module "$ChocolateyProfile"
    }
}
Write-Host $time.TotalSeconds


$time = Measure-Command {
    Write-Host "nuke... " -foregroundcolor green -NoNewline
    Register-ArgumentCompleter -Native -CommandName nuke -ScriptBlock {
        param($commandName, $wordToComplete, $cursorPosition)
        nuke :complete "$wordToComplete" | ForEach-Object {
            [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
        }
    }
}
Write-Host $time.TotalSeconds

$time = Measure-Command {
    Write-Host "Get-ChildItemColor... " -foregroundcolor green -NoNewline
    Import-Module Get-ChildItemColor
        
    Set-Alias l Get-ChildItemColor -option AllScope
    Set-Alias dir Get-ChildItemColor -option AllScope
    Set-Alias ls Get-ChildItemColorFormatWide -option AllScope
    Set-Alias ll Get-ChildItemColor -option AllScope
}
Write-Host $time.TotalSeconds


$time = Measure-Command {
    Write-Host "posh-git... " -foregroundcolor green -NoNewline
    Import-Module posh-git
        
    $GitPromptSettings.DefaultPromptPath.ForegroundColor = 0x28B463
    $GitPromptSettings.DefaultPromptWriteStatusFirst = $true
	
    if (Test-Administrator) {
        Write-Host "(Elevated) " -NoNewline -ForegroundColor 0xFF0000
    }
}
Write-Host $time.TotalSeconds


$time = Measure-Command {
    Write-Host "lab completion... " -foregroundcolor green -NoNewline
    Set-PSReadlineKeyHandler -Key Tab -Function MenuComplete
    lab completion powershell | Out-String | Invoke-Expression
}
Write-Host $time.TotalSeconds


$time = Measure-Command {
    Write-Host "glab completion... " -foregroundcolor green -NoNewline
    Set-PSReadlineKeyHandler -Key Tab -Function MenuComplete
    glab completion --shell powershell | Out-String | Invoke-Expression
}
Write-Host $time.TotalSeconds

# Write-Host "oh-my-posh... " -foregroundcolor green -NoNewline
# $time = Measure-Command {
#     Import-Module oh-my-posh
#     $DefaultUser = 'USERNAME@host-placeholder'    
#     Set-PoshPrompt Agnoster
# }

# Write-Host $time.TotalSeconds
