# Shared PowerShell prompt for Windows, macOS and Linux (dot-sourced by both profiles).
# Built-in PowerShell only, no modules or tools: same look as the zsh prompt in dot_zshrc.tmpl.
#
#   (venv) ~/path  main ! ? ≡1 ⇡2  ✘ 1 ✦2 3s
#   ❯

$script:PromptEsc = [char]27
$script:PromptBranchIcon = [char]0xE0A0   # needs a Nerd Font

function script:Get-PromptColor([int]$Color, [string]$Text) {
    "$($script:PromptEsc)[38;5;${Color}m$Text$($script:PromptEsc)[0m"
}

# Duration of the last command as "1h2m", "3m4s", "5s"; empty below 1s
function script:Get-PromptDuration {
    $last = Get-History -Count 1
    if (-not $last) { return '' }
    $s = [int]($last.EndExecutionTime - $last.StartExecutionTime).TotalSeconds
    if ($script:PromptLastHistoryId -eq $last.Id) { return '' }   # nothing ran since last prompt
    $script:PromptLastHistoryId = $last.Id
    if ($s -ge 3600) { '{0}h{1}m' -f [math]::Floor($s / 3600), [math]::Floor(($s % 3600) / 60) }
    elseif ($s -ge 60) { '{0}m{1}s' -f [math]::Floor($s / 60), ($s % 60) }
    elseif ($s -ge 1) { "${s}s" }
    else { '' }
}

# Branch and status from one "git status" call: + staged, ! unstaged, ? untracked, ≡n stash, ⇡n ⇣n ahead/behind
function script:Get-PromptGit {
    if (-not (Get-Command git -CommandType Application -ErrorAction SilentlyContinue)) { return '' }
    $lines = git status --porcelain=v2 --branch 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $lines) { return '' }

    $branch = ''; $oid = ''; $ahead = 0; $behind = 0
    $staged = $false; $unstaged = $false; $untracked = $false
    foreach ($l in $lines) {
        if ($l.StartsWith('# branch.head ')) { $branch = $l.Substring(14) }
        elseif ($l.StartsWith('# branch.oid ')) { $oid = $l.Substring(13) }
        elseif ($l.StartsWith('# branch.ab ')) {
            $p = $l.Substring(12).Split(' ')
            $ahead = [int]$p[0].TrimStart('+'); $behind = [int]([math]::Abs([int]$p[1]))
        }
        elseif ($l.StartsWith('? ')) { $untracked = $true }
        elseif ($l.Length -gt 4 -and ($l[0] -eq '1' -or $l[0] -eq '2' -or $l[0] -eq 'u')) {
            if ($l[2] -ne '.') { $staged = $true }
            if ($l[3] -ne '.') { $unstaged = $true }
        }
    }
    if ($branch -eq '(detached)') { $branch = $oid.Substring(0, [math]::Min(7, $oid.Length)) }

    $out = ' ' + (Get-PromptColor 141 "$($script:PromptBranchIcon) $branch")
    if ($staged) { $out += ' ' + (Get-PromptColor 114 '+') }
    if ($unstaged) { $out += ' ' + (Get-PromptColor 203 '!') }
    if ($untracked) { $out += ' ' + (Get-PromptColor 209 '?') }
    $stash = git rev-list --walk-reflogs --count refs/stash 2>$null
    if ($stash -and [int]$stash -gt 0) { $out += ' ' + (Get-PromptColor 180 "≡$stash") }
    if ($ahead -gt 0) { $out += ' ' + (Get-PromptColor 80 "⇡$ahead") }
    if ($behind -gt 0) { $out += ' ' + (Get-PromptColor 80 "⇣$behind") }
    $out
}

function global:prompt {
    $ok = $?
    $exit = $global:LASTEXITCODE

    # Orange identity: hostname only over SSH, username only if it is not the default one
    # (default: starts with "henning", does not end in a digit, at least 5 characters)
    $user = [Environment]::UserName
    $parts = ''
    if (-not ($user -like 'henning*' -and $user -notmatch '\d$' -and $user.Length -ge 5)) { $parts = $user }
    if ($env:SSH_CONNECTION) {
        if ($parts) { $parts += '@' }
        $parts += [Environment]::MachineName
    }
    $identity = ''
    if ($parts) { $identity = (Get-PromptColor 214 $parts) + ' ' }

    $venv = ''
    if ($env:VIRTUAL_ENV) { $venv = (Get-PromptColor 179 "($(Split-Path -Leaf $env:VIRTUAL_ENV))") + ' ' }

    $dir = $PWD.Path
    if ($HOME -and $dir.StartsWith($HOME, [StringComparison]::OrdinalIgnoreCase)) { $dir = '~' + $dir.Substring($HOME.Length) }
    $dirText = "$($script:PromptEsc)[1m" + (Get-PromptColor 39 $dir)

    $status = ''
    if (-not $ok) {
        $code = if ($exit) { $exit } else { 1 }
        $status += ' ' + (Get-PromptColor 203 "✘ $code")
    }
    $jobs = @(Get-Job -State Running -ErrorAction SilentlyContinue).Count
    if ($jobs -gt 0) { $status += ' ' + (Get-PromptColor 80 "✦$jobs") }
    $duration = Get-PromptDuration
    if ($duration) { $status += ' ' + (Get-PromptColor 244 $duration) }

    $git = Get-PromptGit
    $global:LASTEXITCODE = $exit   # the prompt must not change $LASTEXITCODE

    $Host.UI.RawUI.WindowTitle = $PWD.Path
    $char = Get-PromptColor $(if ($ok) { 76 } else { 203 }) '❯'
    "$identity$venv$dirText$git$status`n$char "
}
