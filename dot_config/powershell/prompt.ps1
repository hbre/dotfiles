# Shared PowerShell prompt for Windows, macOS and Linux (dot-sourced by both profiles).
# Built-in PowerShell only, no modules or tools: same segments as dot_bashrc.tmpl and dot_zshrc.tmpl.
# The arrows and the branch icon need a Nerd Font.

$script:PromptEsc = [char]27
$script:PromptSep = [string][char]0xE0B0          # powerline arrow between segments
$script:PromptBranchIcon = [string][char]0xE0A0

function script:Get-PromptChar([int]$CodePoint) { [char]::ConvertFromUtf32($CodePoint) }

# Foreground colour only, so the background of the segment stays
function script:Get-PromptColor([int]$Color, [string]$Text) {
    "$($script:PromptEsc)[38;5;${Color}m$Text"
}

# Segments are @(background, text); joins them with arrows
function script:Join-PromptSegments($Segments) {
    $e = $script:PromptEsc
    $line = ''
    $previous = $null
    foreach ($segment in $Segments) {
        $bg, $text = $segment
        if ($null -ne $previous) { $line += "$e[38;5;${previous};48;5;${bg}m$($script:PromptSep)" }
        $line += "$e[0;38;5;231;48;5;${bg}m $text "
        $previous = $bg
    }
    "$line$e[0m$e[38;5;${previous}m$($script:PromptSep)$e[0m"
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

# Git segment: branch, pencil when dirty, then counts: +staged !unstaged ?untracked, stash, ahead, behind
function script:Get-PromptGit {
    if (-not (Get-Command git -CommandType Application -ErrorAction SilentlyContinue)) { return '' }
    $lines = git status --porcelain=v2 --branch 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $lines) { return '' }

    $branch = ''; $oid = ''; $ahead = 0; $behind = 0
    $staged = 0; $unstaged = 0; $untracked = 0
    foreach ($l in $lines) {
        if ($l.StartsWith('# branch.head ')) { $branch = $l.Substring(14) }
        elseif ($l.StartsWith('# branch.oid ')) { $oid = $l.Substring(13) }
        elseif ($l.StartsWith('# branch.ab ')) {
            $p = $l.Substring(12).Split(' ')
            $ahead = [int]$p[0].TrimStart('+'); $behind = [int]([math]::Abs([int]$p[1]))
        }
        elseif ($l.StartsWith('? ')) { $untracked++ }
        elseif ($l.StartsWith('u ')) { $unstaged++ }
        elseif ($l.Length -gt 4 -and ($l[0] -eq '1' -or $l[0] -eq '2')) {
            if ($l[2] -ne '.') { $staged++ }
            if ($l[3] -ne '.') { $unstaged++ }
        }
    }
    if ($branch -eq '(detached)') { $branch = $oid.Substring(0, [math]::Min(7, $oid.Length)) }

    $out = "$($script:PromptBranchIcon) $branch"
    $gitDir = git rev-parse --git-dir 2>$null
    if ($gitDir) {
        $action = if ((Test-Path "$gitDir/rebase-merge") -or (Test-Path "$gitDir/rebase-apply")) { 'rebase' }
        elseif (Test-Path "$gitDir/MERGE_HEAD") { 'merge' }
        elseif (Test-Path "$gitDir/CHERRY_PICK_HEAD") { 'cherry-pick' }
        elseif (Test-Path "$gitDir/REVERT_HEAD") { 'revert' }
        elseif (Test-Path "$gitDir/BISECT_LOG") { 'bisect' }
        if ($action) { $out += "|$action" }
    }
    if ($staged + $unstaged + $untracked) { $out += " $(Get-PromptChar 0x270F)$(Get-PromptChar 0xFE0F) " }
    if ($staged) { $out += ' ' + (Get-PromptColor 120 "+$staged") }
    if ($unstaged) { $out += ' ' + (Get-PromptColor 217 "!$unstaged") }
    if ($untracked) { $out += ' ' + (Get-PromptColor 222 "?$untracked") }
    $stash = git rev-list --walk-reflogs --count refs/stash 2>$null
    if ($stash -and [int]$stash -gt 0) { $out += ' ' + (Get-PromptColor 223 "$(Get-PromptChar 0x2261)$stash") }
    if ($ahead -gt 0) { $out += ' ' + (Get-PromptColor 159 "$(Get-PromptChar 0x21E1)$ahead") }
    if ($behind -gt 0) { $out += ' ' + (Get-PromptColor 159 "$(Get-PromptChar 0x21E3)$behind") }
    $out
}

function global:prompt {
    $ok = $?
    $exit = $global:LASTEXITCODE
    $segments = [System.Collections.Generic.List[object]]::new()

    # System and time ($IsMacOS and $IsLinux do not exist in Windows PowerShell: falls back to Windows)
    $os = if ($IsMacOS) { 0x1F34E } elseif ($IsLinux) { 0x1F427 } else { 0x1FA9F }
    $segments.Add(@(238, "$(Get-PromptChar $os) $(Get-Date -Format HH:mm)"))

    # Orange identity: hostname only over SSH, username only if it is not the default one
    # (default: starts with "henning", does not end in a digit, at least 5 characters)
    $user = [Environment]::UserName
    $parts = ''
    if (-not ($user -like 'henning*' -and $user -notmatch '\d$' -and $user.Length -ge 5)) { $parts = $user }
    if ($env:SSH_CONNECTION) {
        if ($parts) { $parts += '@' }
        $parts += [Environment]::MachineName
    }
    if ($parts) { $segments.Add(@(166, $parts)) }

    $git = Get-PromptGit
    if ($git) { $segments.Add(@(25, $git)) }

    if ($env:VIRTUAL_ENV) {
        $segments.Add(@(29, "$(Get-PromptChar 0x1F40D) $(Split-Path -Leaf $env:VIRTUAL_ENV)"))
    }

    # Directory, house instead of the home path
    $dir = $PWD.Path
    if ($HOME -and ($dir -eq $HOME -or $dir.StartsWith($HOME + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase))) {
        $dir = "$(Get-PromptChar 0x1F3E0) " + $dir.Substring($HOME.Length)
    }
    $segments.Add(@(31, $dir))

    $info = @()
    $jobs = @(Get-Job -State Running -ErrorAction SilentlyContinue).Count
    if ($jobs -gt 0) { $info += "$(Get-PromptChar 0x2726)$jobs" }
    $duration = Get-PromptDuration
    if ($duration) { $info += $duration }
    if ($info) { $segments.Add(@(240, ($info -join ' '))) }

    if ($ok) {
        $segments.Add(@(34, (Get-PromptChar 0x2705)))
    } else {
        $code = if ($exit) { $exit } else { 1 }
        $segments.Add(@(124, "$(Get-PromptChar 0x274C) $code"))
    }

    $global:LASTEXITCODE = $exit   # the prompt must not change $LASTEXITCODE

    $Host.UI.RawUI.WindowTitle = $PWD.Path
    $char = Get-PromptColor $(if ($ok) { 76 } else { 203 }) (Get-PromptChar 0x276F)
    "$(Join-PromptSegments $segments)`n$char$($script:PromptEsc)[0m "
}
