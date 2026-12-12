# Windows PowerShell 5.1 or PowerShell 7. Run from a trusted, persistent checkout.
[CmdletBinding()]
param(
    [ValidateSet('Auto','Harness','Codex','Skill')]
    [string]$Mode = 'Auto',
    [string]$SkillsRoot
)
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'Run this installer on the target Windows computer.' }
$name = 'windows-clean-uninstall'
$market = 'windows-uninstall-tools'
$selector = "$name@$market"
$source = Join-Path $PSScriptRoot "plugins\$name\skills\$name\SKILL.md"
$digest = (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash
$dsh = Join-Path $HOME '.dsh'
if ($Mode -eq 'Auto') {
    if ($SkillsRoot) { $Mode = 'Skill' }
    elseif (Test-Path -LiteralPath $dsh -PathType Container) { $Mode = 'Harness' }
    elseif (Get-Command codex -ErrorAction SilentlyContinue) { $Mode = 'Codex' }
    else { throw 'Select -Mode Harness or supply -SkillsRoot with the agent skills directory.' }
}
if ($Mode -eq 'Harness') {
    if ($SkillsRoot) { throw 'For a custom Harness root use -Mode Skill -SkillsRoot <directory>.' }
    $SkillsRoot = Join-Path $dsh 'skills'
    $Mode = 'Skill'
}
if ($Mode -eq 'Skill') {
    if (-not $SkillsRoot -or $SkillsRoot -notmatch '^[A-Za-z]:[\\/]') {
        throw 'Specify an absolute local directory with -SkillsRoot, e.g. C:\Agent\skills'
    }
    $folder = Join-Path ([IO.Path]::GetFullPath($SkillsRoot)) $name
    $target = Join-Path $folder 'SKILL.md'
    if (Test-Path -LiteralPath $folder) {
        if ((Get-Item -LiteralPath $folder -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Refusing to write through a linked skill folder: $folder"
        }
    }
    if (Test-Path -LiteralPath $target) {
        if ((Get-FileHash -LiteralPath $target).Hash -ne $digest) {
            throw "Existing skill differs. Back it up and move it aside before updating: $target"
        }
    } else {
        [void][IO.Directory]::CreateDirectory($folder)
        [IO.File]::Copy($source, $target, $false)
    }
    if ((Get-FileHash -LiteralPath $target).Hash -ne $digest) { throw 'Skill verification failed.' }
    Write-Output "Verified skill: $target"
    return
}
if ($SkillsRoot) { throw '-SkillsRoot is only for standalone skills.' }
function Invoke-CodexPluginJson {
    param([string[]]$Arguments)
    $lines = & codex plugin @Arguments --json
    if ($LASTEXITCODE -ne 0) { throw "Codex plugin command failed ($LASTEXITCODE)." }
    return (($lines -join [Environment]::NewLine) | ConvertFrom-Json)
}
$catalog = Invoke-CodexPluginJson -Arguments @('marketplace','list')
$existing = @($catalog.marketplaces | Where-Object { $_.name -eq $market })
if ($existing.Count) {
    if ($existing.Count -ne 1 -or $existing[0].root -ne $PSScriptRoot) {
        throw "Marketplace name already used by another location. Use the original checkout: $($existing.root)"
    }
} else {
    $added = Invoke-CodexPluginJson -Arguments @('marketplace','add',$PSScriptRoot)
    if ($added.marketplaceName -ne $market) { throw 'Unexpected marketplace name.' }
}
$result = Invoke-CodexPluginJson -Arguments @('add',$selector)
$state = Invoke-CodexPluginJson -Arguments @('list','--marketplace',$market)
$match = @($state.installed | Where-Object { $_.pluginId -eq $selector -and $_.installed -and $_.enabled })
if ($match.Count -ne 1 -or $result.pluginId -ne $selector) { throw 'Plugin is not installed and enabled.' }
$cached = Join-Path $result.installedPath "skills\$name\SKILL.md"
if ((Get-FileHash -LiteralPath $cached).Hash -ne $digest) { throw 'Installed skill does not match the repository.' }
Write-Output "Verified plugin: $selector v$($result.version)"
Write-Output "Keep this marketplace directory: $PSScriptRoot"
