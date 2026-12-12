# Windows 完全卸载

面向 **DeepSeek Harness 桌面端** 的 Windows 软件卸载技能，也可作为 Codex 插件或普通 Agent Skill 安装。完整流程保存在一个 [SKILL.md](plugins/windows-clean-uninstall/skills/windows-clean-uninstall/SKILL.md) 中。

## 把这句话发给 DeepSeek Harness

```text
请按 https://github.com/MinazukiBo/windows-clean-uninstall/blob/main/INSTALL.md 将 windows-clean-uninstall 安装到本机 DeepSeek Harness 的用户技能目录，校验并报告结果。只安装技能，不要卸载软件。
```

需要 Harness 能访问 GitHub 和目标 Windows 用户目录。若网络只允许访问原始文本，可改发 [纯文本安装说明](https://raw.githubusercontent.com/MinazukiBo/windows-clean-uninstall/main/INSTALL.md)。链接本身不会运行代码。安装技能不授予管理员权限。

## 使用示例

| 发给 Agent 的话 | 预期行为 |
| --- | --- |
| 帮我看看 X 卸干净没，只检查。 | 只读核查，区分未发现和无法核实。 |
| 只清理 X 旧版残留，保留新版。 | 不启动卸载器。只删除确认已孤立且无需保留的旧版项目。 |
| 卸载 X，保留存档和设置。 | 核对目标与数据，必要时先备份，卸载后复查保留项。 |

将 X 换成具体软件名。未确定的个人数据去留应在卸载前确认。共享组件、其他用户资料、云端数据与重启需要核实范围。实际操作取决于 Agent 的工具、授权和执行环境。首次测试建议只让它读取技能并总结流程。

## 安装方式任选一种

### DeepSeek Harness

首选上面的对话安装。也可以手动下载 [SKILL.md 原文件](https://raw.githubusercontent.com/MinazukiBo/windows-clean-uninstall/main/plugins/windows-clean-uninstall/skills/windows-clean-uninstall/SKILL.md)，按 [安装及校验说明](INSTALL.md) 放到以下位置。

```text
%USERPROFILE%\.dsh\skills\windows-clean-uninstall\SKILL.md
```

如果只希望当前项目使用，放在项目根目录的 `.dsh/skills/windows-clean-uninstall/SKILL.md`。项目内同名技能可能优先。参见 [Harness 本地技能发现规则](https://github.com/deepseek-ai/deepseek-harness/blob/master/packages/skill/skill-filesystem/README.md)。

### Codex 插件或其他 Agent

在 Windows PowerShell 或 PowerShell 7 中克隆仓库，进入目录后先审阅 [安装脚本](install.ps1)，再选下表中的一条命令。也可下载 ZIP 并解压至固定目录。

```powershell
git clone https://github.com/MinazukiBo/windows-clean-uninstall.git
Set-Location -LiteralPath .\windows-clean-uninstall
```

| 目标 | 在仓库根目录执行 |
| --- | --- |
| DeepSeek Harness 默认用户目录 | `.\install.ps1 -Mode Harness` |
| Codex 插件菜单 | `.\install.ps1 -Mode Codex` |
| 其他支持目录式 SKILL.md 的 Agent | `.\install.ps1 -Mode Skill -SkillsRoot 'D:\MyAgent\skills'`，将示例路径替换为该客户端实际目录 |

不带参数运行时，脚本优先检测当前用户的 `.dsh` 目录，其次检测 Codex CLI。两者共存时建议明确指定模式。复制技能时，已有不同内容会中止，避免覆盖自定义规则。

Codex 需要支持 `codex plugin` 的 CLI，且必须保留本地仓库目录。若策略禁止脚本，可在仓库根目录直接使用以下命令。重新打开 Codex 后在插件菜单查找 **Windows 完全卸载**。参见 [Codex 本地插件说明](https://developers.openai.com/plugins/build/plugins)。

```powershell
codex plugin marketplace add .
codex plugin add windows-clean-uninstall@windows-uninstall-tools
codex plugin list --marketplace windows-uninstall-tools --json
```

## 更新与移除

- **Harness 和独立技能** 先比较本地版本与仓库文件。需要更新时，将旧文件备份到技能目录外，再安装新版。移除时仅移走自己安装的 `windows-clean-uninstall/SKILL.md`，保留其他文件。
- **Codex** 在原仓库内运行 `git pull --ff-only`，审阅变更后重跑 Codex 安装命令并核实版本。移除时运行 `codex plugin remove windows-clean-uninstall@windows-uninstall-tools`，再运行 `codex plugin marketplace remove windows-uninstall-tools`。
- **维护者** 修改唯一的技能源文件后，更新 `INSTALL.md` 的 SHA-256 和 [插件清单](plugins/windows-clean-uninstall/.codex-plugin/plugin.json) 的版本号。可用 `Get-FileHash -LiteralPath .\plugins\windows-clean-uninstall\skills\windows-clean-uninstall\SKILL.md` 计算摘要。保留 UTF-8 和 LF 换行。

安装脚本只负责部署和核验。卸载行为由 Agent 在后续任务中根据用户要求执行，仓库中没有自动清理 Windows 的后台程序。
