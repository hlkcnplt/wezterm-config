# Prompt:  folder branch >   (accent arrow, red after a failed command)
# Also tells WezTerm the current folder (OSC 7) so new tabs, splits and Claude panes open there.
function global:__wez_branch([string]$dir) {
    while ($dir) {
        $git = [IO.Path]::Combine($dir, '.git')
        if ([IO.File]::Exists($git)) {
            $target = [IO.File]::ReadAllText($git).Trim() -replace '^gitdir:\s*', ''
            $git = [IO.Path]::GetFullPath([IO.Path]::Combine($dir, $target))
        }
        $head = [IO.Path]::Combine($git, 'HEAD')
        if ([IO.File]::Exists($head)) {
            $ref = [IO.File]::ReadAllText($head).Trim()
            if ($ref -match '^ref: refs/heads/(.+)$') { return $Matches[1] }
            return $ref.Substring(0, [Math]::Min(7, $ref.Length))
        }
        $dir = [IO.Path]::GetDirectoryName($dir)
    }
}

function global:prompt {
    $ok = $?
    $e = [char]27
    $loc = $executionContext.SessionState.Path.CurrentLocation
    $osc = ''; $branch = ''
    $name = $loc.Path
    if ($loc.Provider.Name -eq 'FileSystem') {
        $full = $loc.ProviderPath
        $path = [uri]::EscapeDataString($full.Replace('\', '/')).Replace('%2F', '/').Replace('%3A', ':')
        $osc = "$e]7;file://$env:COMPUTERNAME/$path$e\"
        try { $branch = __wez_branch $full } catch { }
        if ($full -eq $HOME) { $name = '~' }
        elseif ($full.StartsWith("$HOME\")) { $name = '~' + $full.Substring($HOME.Length) }
        else { $name = $full }
    }
    $arrow = if ($ok) { '38;2;224;138;106' } else { '31' }
    $out = "$osc$e[38;2;217;218;224m$name"
    if ($branch) { $out += " $e[38;2;160;162;174m$branch" }
    "$out $e[${arrow}m$([char]0x276F)$e[0m "
}

if (Get-Module PSReadLine) {
    $c = [char]27
    Set-PSReadLineOption -Colors @{
        Command   = "$c[38;2;241;241;244m"
        Parameter = "$c[38;2;160;162;174m"
        Operator  = "$c[38;2;160;162;174m"
        String    = "$c[32m"
        Variable  = "$c[34m"
        Number    = "$c[33m"
        Comment   = "$c[90m"
        Error     = "$c[31m"
    }
}
