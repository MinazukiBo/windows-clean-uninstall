# Windows PowerShell 5.1 / PowerShell 7
[CmdletBinding()]
param(
    [ValidateSet('Auto','Harness','Codex','Skill')]
    [string]$Mode = 'Auto',
    [string]$SkillsRoot
)
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw '请在要安装技能的 Windows 电脑上运行此脚本。' }

$name = 'windows-clean-uninstall'
$market = 'windows-uninstall-tools'
$selector = "$name@$market"
$version = '1.0.2'
$digest = '6625E60C29F394FEB93AEE228A5DCB5693D6A399C729FD122250A94550009796'
$plugin = Join-Path $PSScriptRoot "plugins\$name"
$source = Join-Path $plugin "skills\$name\SKILL.md"
if (-not (Test-Path -LiteralPath $source -PathType Leaf)) {
    throw "找不到技能文件。请先完整解压安装包，再运行脚本。缺少的文件为 $source"
}
if ((Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash -ne $digest) {
    throw "安装包中的 SKILL.md 与 v$version 不一致。请重新下载并完整解压同一版本的安装包。"
}

$dsh = if ($env:DSH_HOME) { $env:DSH_HOME } else { Join-Path $HOME '.dsh' }
$custom = $PSBoundParameters.ContainsKey('SkillsRoot')
if ($Mode -eq 'Auto') {
    if ($custom) { $Mode = 'Skill' }
    elseif ($env:DSH_HOME -or (Test-Path -LiteralPath $dsh -PathType Container)) { $Mode = 'Harness' }
    elseif (Get-Command codex -CommandType Application,ExternalScript -ErrorAction SilentlyContinue) { $Mode = 'Codex' }
    else { throw '未找到 DeepSeek Harness 或 Codex。请指定 -Mode Harness，或用 -Mode Skill -SkillsRoot 指定技能目录。' }
}
if ($custom -and $Mode -ne 'Skill') {
    throw '指定技能目录时，请使用 -Mode Skill -SkillsRoot 并填入技能根目录的完整路径。'
}

# 逐层检查现有目录和文件，避免沿链接写入别处。
function Get-LocalEntry {
    param([string]$Path)
    try { $attributes = [IO.File]::GetAttributes($Path) }
    catch [IO.FileNotFoundException] { return }
    catch [IO.DirectoryNotFoundException] { return }
    catch { throw "无法检查 $Path。请确认路径和访问权限。" }
    if ($attributes -band [IO.FileAttributes]::ReparsePoint) {
        throw "路径中有链接或重解析点，已停止安装。请改用实际目录。位置为 $Path"
    }
    return $attributes
}

if ($Mode -in 'Harness','Skill') {
    if ($Mode -eq 'Harness') { $SkillsRoot = [IO.Path]::Combine($dsh, 'skills') }
    if ($SkillsRoot -notmatch '^[A-Za-z]:[\\/]' -or $SkillsRoot.Substring(2) -match '[:*?"<>|]|[. ]([\\/]|$)') {
        throw '请填写本机技能根目录的完整路径，例如 D:\MyAgent\skills。'
    }
    $root = [IO.Path]::GetFullPath($SkillsRoot).TrimEnd('\','/')
    if ($root.Length -le 2 -or [IO.Path]::GetFileName($root) -eq $name -or $root -like '*.md') {
        throw "请指定存放所有技能的目录，例如 D:\MyAgent\skills。请勿附加 $name 或文件名。"
    }
    $folder = [IO.Path]::Combine($root, $name)
    $target = [IO.Path]::Combine($folder, 'SKILL.md')
    $flat = [IO.Path]::Combine($root, "$name.md")
    $dirs = @()
    for ($dir = [IO.DirectoryInfo]::new($folder); $dir; $dir = $dir.Parent) {
        $dirs = @($dir.FullName) + $dirs
    }
    foreach ($path in $dirs) {
        $entry = Get-LocalEntry $path
        if ($null -ne $entry -and -not ($entry -band [IO.FileAttributes]::Directory)) {
            throw "这里已有同名文件，无法创建目录。已保留原文件 $path"
        }
    }
    if ($null -ne (Get-LocalEntry $flat)) {
        throw "发现同名技能，已保留原文件 $flat。若要换用新版，请先把原文件移到技能目录外备份。"
    }
    $entry = Get-LocalEntry $target
    if ($null -ne $entry) {
        if ($entry -band [IO.FileAttributes]::Directory) { throw "文件位置已被文件夹占用，请检查 $target" }
        if ((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -ne $digest) {
            throw "已有技能与 v$version 内容不同，未覆盖 $target。若要更新，请先把旧文件移到技能目录外备份。"
        }
        Write-Output "已是 v$version，文件校验通过，无需重复安装。"
    } else {
        try {
            [void][IO.Directory]::CreateDirectory($folder)
            [IO.File]::Copy($source, $target, $false)
        } catch { throw "无法写入 $target。请检查写入权限，以及该位置是否已有同名文件。" }
        if ((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -ne $digest) {
            throw "写入后校验失败。请暂勿使用此文件，并检查 $target"
        }
        Write-Output "已安装「Windows 完全卸载」v$version，文件校验通过。"
    }
    Write-Output "技能文件位于 $target"
    Write-Output "请新开会话，在可用技能中查看 $name。安装过程没有卸载任何软件。"
    return
}

$cli = Get-Command codex -CommandType Application,ExternalScript -ErrorAction SilentlyContinue |
    Select-Object -First 1
if (-not $cli) { throw '未找到 Codex 命令行工具。请安装支持 codex plugin 的版本，然后重新打开 PowerShell。' }
$manifest = Join-Path $plugin '.codex-plugin\plugin.json'
$marketFile = Join-Path $PSScriptRoot '.agents\plugins\marketplace.json'
try {
    $metadata = Get-Content -LiteralPath $manifest -Raw -Encoding UTF8 | ConvertFrom-Json
    $listing = Get-Content -LiteralPath $marketFile -Raw -Encoding UTF8 | ConvertFrom-Json
} catch { throw '无法读取插件清单。请完整解压安装包，包括 .agents 和 .codex-plugin 目录。' }
if ($metadata.name -cne $name -or $metadata.version -ne $version -or $listing.name -ne $market -or
    @($listing.plugins).Count -ne 1 -or $listing.plugins[0].name -ne $name -or
    $listing.plugins[0].source.source -ne 'local' -or $listing.plugins[0].source.path -ne "./plugins/$name") {
    throw "插件清单与 v$version 不一致。请重新解压完整安装包后再试。"
}

function Assert-PluginSkill {
    param([string]$PluginRoot)
    $manifestPath = Join-Path $PluginRoot '.codex-plugin\plugin.json'
    $info = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($info.skills -isnot [string] -or $info.skills -cne './skills') {
        throw "插件清单中的 skills 必须为 ./skills。请检查 $manifestPath"
    }
    $skillDir = Join-Path $PluginRoot $info.skills
    $skillFolder = Join-Path $skillDir $name
    $skillFile = Join-Path $skillFolder 'SKILL.md'
    foreach ($item in @($skillDir, $skillFolder, $skillFile)) {
        if ($null -eq (Get-LocalEntry $item)) { throw "插件缺少 $item" }
    }
    # 已固定整个技能文件的摘要，包括 YAML 中的名称。
    if (-not (Test-Path -LiteralPath $skillFile -PathType Leaf) -or
        (Get-FileHash -LiteralPath $skillFile).Hash -ne $digest) {
        throw "插件技能文件未通过校验。请检查 $skillFile"
    }
}

function Invoke-CodexPluginJson {
    param([string]$Step, [string[]]$Arguments)
    $encoding = [Console]::OutputEncoding
    try {
        [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
        $lines = & $cli.Source plugin @Arguments --json
        if ($LASTEXITCODE -ne 0) { throw "Codex 无法$Step（退出码 $LASTEXITCODE）。请检查上方提示和 codex plugin 的可用性。" }
        try { return (($lines -join [Environment]::NewLine) | ConvertFrom-Json -ErrorAction Stop) }
        catch { throw "无法读取 Codex 的返回信息。请在插件菜单中确认安装状态。当前步骤为$Step。" }
    } finally {
        [Console]::OutputEncoding = $encoding
    }
}

Assert-PluginSkill $plugin
$catalog = Invoke-CodexPluginJson '读取插件市场列表' @('marketplace','list')
if ($null -eq $catalog.marketplaces) { throw '无法确认已有的插件市场，已停止安装。请检查 Codex 版本。' }
$existing = @($catalog.marketplaces | Where-Object { $_.name -eq $market })
if ($existing.Count -and ($existing.Count -ne 1 -or $existing[0].root -ne $PSScriptRoot)) {
    throw "Codex 已从其他目录添加同名插件市场。请在原目录更新，已登记的位置为 $($existing.root)"
}

# 在登记市场之前检查所有已安装插件和用户级独立技能。
$before = Invoke-CodexPluginJson '检查同名插件' @('list')
if ($null -eq $before.installed) { throw '无法读取已安装插件列表，未更改插件配置。' }
$prior = @($before.installed | Where-Object { $_.pluginId -eq $selector })
$conflicts = @(
    foreach ($entry in $before.installed) {
        if (($entry.name -eq $name -or $entry.pluginId -like "$name@*") -and $entry.pluginId -ne $selector) {
            "插件 $($entry.pluginId) $($entry.version)"
        }
    }
    $codexHome = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME '.codex' }
    foreach ($skillsDir in @((Join-Path $codexHome 'skills'), (Join-Path $HOME '.agents\skills'))) {
        foreach ($file in @("$name\SKILL.md", "$name.md")) {
            $candidate = Join-Path $skillsDir $file
            if (Test-Path -LiteralPath $candidate) { "独立技能 $candidate" }
        }
    }
)
if ($conflicts.Count) {
    throw "发现同名入口，未更改插件配置。$($conflicts -join '，')。保留现有入口时请直接更新原技能。迁移前请先备份，参阅 INSTALL.md 中的同名入口说明。"
}

$step = '登记本地市场'
try {
    if (-not $existing.Count) {
        $added = Invoke-CodexPluginJson $step @('marketplace','add',$PSScriptRoot)
        if ($added.marketplaceName -ne $market) { throw '添加的插件市场名称与预期不符。' }
    }
    $step = '安装插件'
    $result = Invoke-CodexPluginJson $step @('add',$selector)
    $step = '核实插件状态'
    $state = Invoke-CodexPluginJson $step @('list','--marketplace',$market)
    $match = @($state.installed | Where-Object { $_.pluginId -eq $selector -and $_.installed -and $_.enabled -and $_.version -eq $version })
    if ($match.Count -ne 1 -or $result.pluginId -ne $selector -or $result.version -ne $version -or -not $result.installedPath) {
        throw "未能确认插件 v$version 已启用。"
    }
    $step = '核实缓存清单和技能文件'
    $cachedManifest = Join-Path $result.installedPath '.codex-plugin\plugin.json'
    if ((Get-FileHash -LiteralPath $cachedManifest).Hash -ne (Get-FileHash -LiteralPath $manifest).Hash) {
        throw "缓存清单与安装包不一致。请检查 $cachedManifest"
    }
    Assert-PluginSkill $result.installedPath
} catch {
    $reason = $_.Exception.Message
    $report = @("安装步骤「$step」失败。$reason", '未自动删除或回滚任何入口。')
    $report += "安装前已登记市场 $([bool]$existing.Count)，已安装插件 $([bool]$prior.Count)。"
    if ($prior.Count) {
        $report += "原版本 $($prior.version)，启用状态 $($prior.enabled)。如需恢复，请还原原目录备份，按旧版说明重装并核对启用状态。"
    }
    try {
        $now = Invoke-CodexPluginJson '复查插件' @('list')
        if ($null -eq $now.installed) { throw '无法确认插件状态' }
        $current = @($now.installed | Where-Object { $_.pluginId -eq $selector })
        if ($current.Count) {
            $report += "当前插件 $selector 版本 $($current.version)，启用状态 $($current.enabled)。"
            if (-not $prior.Count) { $report += "确认要撤销新增插件时可运行 codex plugin remove $selector" }
        } else { $report += "当前未查到插件 $selector。" }
    } catch { $report += '当前插件状态未知，请运行 codex plugin list --json 核实。' }
    try {
        $after = Invoke-CodexPluginJson '复查插件市场' @('marketplace','list')
        if ($null -eq $after.marketplaces) { throw '无法确认市场状态' }
        $registered = @($after.marketplaces | Where-Object { $_.name -eq $market })
        if ($registered.Count) {
            $report += "当前市场 $market 位于 $($registered.root)。"
            if (-not $existing.Count -and $registered.Count -eq 1 -and $registered[0].root -eq $PSScriptRoot) {
                $report += "仅当确认新增市场已无插件使用时，可运行 codex plugin marketplace remove $market"
            }
        } else { $report += "当前未查到市场 $market。" }
    } catch { $report += '当前市场状态未知，请运行 codex plugin marketplace list --json 核实。' }
    throw ($report -join [Environment]::NewLine)
}
Write-Output "Codex 已安装并启用「Windows 完全卸载」v$version，文件校验通过。"
Write-Output "请保留本地插件市场目录 $PSScriptRoot"
Write-Output '重新打开 Codex 后，即可在插件菜单中找到「Windows 完全卸载」。'
