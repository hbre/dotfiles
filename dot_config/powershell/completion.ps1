# Shared PowerShell completion for Windows, macOS and Linux (dot-sourced by both profiles).
# Built-in PowerShell and PSReadLine only, no extra modules: same idea as the zsh setup.

# --- Tool completions: generated once into a cache dir, no Get-Command on the hot path ---
# Cache files are regenerated after 7 days. A tool that was not found leaves a "<name>.missing"
# marker for a day, so uninstalled tools do not cost a PATH search on every start.
$script:CompletionDir = Join-Path $HOME '.cache/powershell/completions'
if (-not (Test-Path $script:CompletionDir)) { New-Item -ItemType Directory -Force -Path $script:CompletionDir | Out-Null }

# Returns the path of the cached completion script, or $null if the tool is not installed
function script:Get-ToolCompletionFile([string]$Name, [string[]]$GeneratorArgs) {
    $file = Join-Path $script:CompletionDir "$Name.ps1"
    $missing = Join-Path $script:CompletionDir "$Name.missing"
    $now = [DateTime]::Now
    if ([IO.File]::Exists($file)) {
        if (($now - [IO.File]::GetLastWriteTime($file)).TotalDays -lt 7) { return $file }
    }
    elseif ([IO.File]::Exists($missing) -and ($now - [IO.File]::GetLastWriteTime($missing)).TotalDays -lt 1) {
        return $null
    }
    $cmd = Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $cmd) {
        if (-not [IO.File]::Exists($file)) { New-Item -ItemType File -Force -Path $missing | Out-Null; (Get-Item $missing).LastWriteTime = $now }
        return $null
    }
    try {
        $out = & $cmd.Source @GeneratorArgs 2>$null
        if ($LASTEXITCODE -eq 0 -and $out) { $out | Set-Content -Path $file -Encoding utf8; Remove-Item $missing -ErrorAction SilentlyContinue }
    }
    catch { }
    if ([IO.File]::Exists($file)) { $file }
}

$script:ToolCompletions = [ordered]@{
    gh      = @('completion', '-s', 'powershell')
    glab    = @('completion', '-s', 'powershell')
    chezmoi = @('completion', 'powershell')
    rg      = @('--generate', 'complete-powershell')
    docker  = @('completion', 'powershell')
}
# Dot-sourced here (not inside a function) so helper functions of the scripts stay available
foreach ($tool in $script:ToolCompletions.Keys) {
    $f = Get-ToolCompletionFile $tool $script:ToolCompletions[$tool]
    if ($f) { . $f }
}

# uv's script is large (~750 KB, ~90 ms to load) but self-contained: load it on the first Tab.
# The stub replaces itself, then the completion is re-run against the real completer.
$script:UvLoaded = $false
Register-ArgumentCompleter -Native -CommandName uv -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)
    if ($script:UvLoaded) { return }
    $script:UvLoaded = $true
    $f = Get-ToolCompletionFile 'uv' @('generate-shell-completion', 'powershell')
    if (-not $f) { return }
    . $f
    [System.Management.Automation.CommandCompletion]::CompleteInput($commandAst.ToString(), $cursorPosition, $null).CompletionMatches
}

# dotnet has no PowerShell script, it completes through "dotnet complete"
Register-ArgumentCompleter -Native -CommandName dotnet -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)
    dotnet complete --position $cursorPosition "$commandAst" | ForEach-Object {
        [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
    }
}

# --- PSReadLine: menu completion, inline suggestions from history, history search on Up/Down ---
try {
    Import-Module PSReadLine -ErrorAction Stop
    Set-PSReadLineOption -EditMode Emacs                    # like "bindkey -e" in zsh
    Set-PSReadLineOption -HistoryNoDuplicates -MaximumHistoryCount 50000 -HistorySearchCursorMovesToEnd -BellStyle None
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete   # Shift-Tab goes back in the menu
    Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward    # text before the cursor
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
    # Ghost text from history; Right arrow or End accepts it, F2 switches to a list view
    Set-PSReadLineOption -PredictionSource History -PredictionViewStyle InlineView
    Set-PSReadLineOption -Colors @{ InlinePrediction = "$([char]27)[38;5;244m" }
}
catch { }
