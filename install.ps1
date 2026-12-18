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
$version = '1.0.1'
$digest = '28E244A4FE2A2D53DB3C4043656E7DB41F7E08479EC04D505DCF878DAFC75793'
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
if ($metadata.name -ne $name -or $metadata.version -ne $version -or $listing.name -ne $market -or
    @($listing.plugins).Count -ne 1 -or $listing.plugins[0].name -ne $name -or
    $listing.plugins[0].source.source -ne 'local' -or $listing.plugins[0].source.path -ne "./plugins/$name") {
    throw "插件清单与 v$version 不一致。请重新解压完整安装包后再试。"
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

$catalog = Invoke-CodexPluginJson '读取插件市场列表' @('marketplace','list')
if ($null -eq $catalog.marketplaces) { throw '无法确认已有的插件市场，已停止安装。请检查 Codex 版本。' }
$existing = @($catalog.marketplaces | Where-Object { $_.name -eq $market })
if ($existing.Count) {
    if ($existing.Count -ne 1 -or $existing[0].root -ne $PSScriptRoot) {
        throw "Codex 已从其他目录添加同名插件市场。请在原目录更新，已登记的位置为 $($existing.root)"
    }
} else {
    $added = Invoke-CodexPluginJson '添加本地插件市场' @('marketplace','add',$PSScriptRoot)
    if ($added.marketplaceName -ne $market) { throw '添加的插件市场名称与预期不符，已停止。请检查 Codex 插件市场列表。' }
}
$result = Invoke-CodexPluginJson '安装插件' @('add',$selector)
$state = Invoke-CodexPluginJson '核实插件状态' @('list','--marketplace',$market)
$match = @($state.installed | Where-Object { $_.pluginId -eq $selector -and $_.installed -and $_.enabled -and $_.version -eq $version })
if ($match.Count -ne 1 -or $result.pluginId -ne $selector -or $result.version -ne $version -or -not $result.installedPath) {
    throw "未能确认插件 v$version 已启用。请打开 Codex 插件菜单，查看「Windows 完全卸载」的版本和状态。"
}
$cached = Join-Path $result.installedPath "skills\$name\SKILL.md"
$cachedManifest = Join-Path $result.installedPath '.codex-plugin\plugin.json'
if (-not (Test-Path -LiteralPath $cached -PathType Leaf) -or
    -not (Test-Path -LiteralPath $cachedManifest -PathType Leaf) -or
    (Get-FileHash -LiteralPath $cached).Hash -ne $digest -or
    (Get-FileHash -LiteralPath $cachedManifest).Hash -ne (Get-FileHash -LiteralPath $manifest).Hash) {
    throw "Codex 中的插件文件未通过校验。请检查插件安装目录 $($result.installedPath)"
}
Write-Output "Codex 已安装并启用「Windows 完全卸载」v$version，文件校验通过。"
Write-Output "请保留本地插件市场目录 $PSScriptRoot"
Write-Output '重新打开 Codex 后，即可在插件菜单中找到「Windows 完全卸载」。'
