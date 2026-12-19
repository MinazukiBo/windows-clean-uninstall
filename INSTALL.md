# 安装 Windows 完全卸载 v1.0.2

适用于 Windows。只需选择一种安装方式。安装技能不会授予管理员权限，也不会卸载软件。

## DeepSeek Harness 手动安装或对话安装

如果你在帮用户安装，请先确认用户已要求安装，且你能访问目标电脑。只询问用法时直接介绍即可。安装期间不要扫描系统、关闭程序或卸载软件。

1. **确定技能目录。** 默认使用 `%USERPROFILE%\.dsh\skills`。设置过 `DSH_HOME` 时，用该目录下的 `skills`。也可以选择 Harness 已配置的自定义技能目录。只想在一个项目里使用时，可选项目下的 `.dsh\skills`。参见 [Harness 技能目录说明](https://github.com/deepseek-ai/deepseek-harness/blob/master/packages/skill/skill-filesystem/README.md)。
2. **下载文件。** 将 [v1.0.2 的 SKILL.md](https://raw.githubusercontent.com/MinazukiBo/windows-clean-uninstall/v1.0.2/plugins/windows-clean-uninstall/skills/windows-clean-uninstall/SKILL.md) 下载到临时位置。请保留原文件名和内容。不能访问 GitHub 时，可使用用户提供的同版本原文件。无需安装 Codex 或运行脚本。
3. **核对文件。** 文件应为 UTF-8 Markdown，开头的 `name` 为 `windows-clean-uninstall`。在下载目录中打开 PowerShell，运行 `Get-FileHash -LiteralPath .\SKILL.md -Algorithm SHA256`。结果应与下面的 SHA-256 一致。若下载到网页、文件不完整或校验未通过，请停止安装并重新下载。

   ```text
   6625E60C29F394FEB93AEE228A5DCB5693D6A399C729FD122250A94550009796
   ```

4. **检查同名技能。** 如果技能目录中已有 `windows-clean-uninstall.md`，或 `windows-clean-uninstall\SKILL.md` 与新版内容不同，先停下并保留原件。需要更新时请按下方的[更新说明](#更新或移除技能)操作。遇到目录联接、符号链接或其他重解析点时，先停下，改用实际目录。
5. **放入技能文件。** 在技能目录中创建缺少的 `windows-clean-uninstall` 文件夹，将原文件复制到其中。同一位置的文件已经通过校验时无需重复复制。默认完整路径如下。

   ```text
   %USERPROFILE%\.dsh\skills\windows-clean-uninstall\SKILL.md
   ```

6. **确认安装结果。** 重新校验目标文件，告诉用户实际路径和校验结果。从 Harness 的可用技能中核对名称和来源路径。暂时无法查看时，说明“文件已校验，待新会话确认”。若只能访问远程沙盒，请提供手动安装步骤，不要声称已装到用户电脑上。

如果已解压[完整安装包](https://github.com/MinazukiBo/windows-clean-uninstall/releases/download/v1.0.2/windows-clean-uninstall-v1.0.2.zip)，也可以在包含 `install.ps1` 的目录中运行 `.\install.ps1 -Mode Harness`。脚本会使用上述用户目录，检查同名文件并核对 SHA-256。

## 直接使用 Codex 命令安装

如果 PowerShell 提示无法运行脚本，可以直接使用支持 `codex plugin` 的 Codex 命令行工具。解压[完整安装包](https://github.com/MinazukiBo/windows-clean-uninstall/releases/download/v1.0.2/windows-clean-uninstall-v1.0.2.zip)，保留解压目录。在包含 `install.ps1` 的文件夹里打开 PowerShell。

手动命令会跳过脚本的检查。先按[同名入口](#同名入口)核对已有安装，并确认插件清单 `plugins/windows-clean-uninstall/.codex-plugin/plugin.json` 的 `skills` 为 `./skills`，其中的 `windows-clean-uninstall/SKILL.md` 与上面的摘要一致。

运行 `codex plugin marketplace list --json`。如果没有 `windows-uninstall-tools`，运行第一条命令添加本地插件市场。如果已登记到当前目录，直接从第二条开始。如果指向别处，请回到原目录更新。

```powershell
codex plugin marketplace add .
codex plugin add windows-clean-uninstall@windows-uninstall-tools
codex plugin list --marketplace windows-uninstall-tools --json
```

在最后一条命令的结果中查看插件版本 `1.0.2` 和启用状态 `enabled`。重新打开 Codex，在插件菜单中查找 **Windows 完全卸载**。参见 [Codex 本地插件说明](https://developers.openai.com/plugins/build/plugins)。

## 其他助手

如果助手支持文件夹形式的 `SKILL.md`，可按上文手动安装，或在解压目录中运行下面的命令。请将示例路径换成助手实际读取的技能根目录，不要再附加技能名。

```powershell
.\install.ps1 -Mode Skill -SkillsRoot 'D:\MyAgent\skills'
```

## 更新或移除技能

- **DeepSeek Harness 和其他独立技能**　先将旧的 `windows-clean-uninstall\SKILL.md` 或 `windows-clean-uninstall.md` 移到技能目录外备份，保留同目录中的其他文件。更新时再安装新版。只想移除技能时，移走文件后新开会话即可。
- **Codex 更新**　先核对下方同名入口，备份原市场目录并记下插件版本和启用状态。使用 ZIP 安装的，请用新版包内 `windows-clean-uninstall` 文件夹中的内容更新原目录，确保 `install.ps1` 还在原位置。使用 Git 克隆的，请在原仓库运行 `git pull --ff-only`。然后重新运行 `.\install.ps1 -Mode Codex` 或上面的插件安装命令。
- **Codex 移除**　运行 `codex plugin remove windows-clean-uninstall@windows-uninstall-tools`。确认不再需要这个本地插件市场后，可运行 `codex plugin marketplace remove windows-uninstall-tools`。

### 同名入口

运行 `codex plugin list --json`，查看所有市场中名为 `windows-clean-uninstall` 的已安装插件。检查 `%CODEX_HOME%\skills`（默认 `%USERPROFILE%\.codex\skills`）和 `%USERPROFILE%\.agents\skills` 下的同名文件或技能文件夹。项目内的技能请另行检查。

- 已有 `windows-clean-uninstall@windows-uninstall-tools` 时，直接在原市场目录升级。若同时发现其他同名入口，脚本会列出冲突并停止。
- 旧插件若只转发到本机独立技能，保留原入口时更新它所指的独立文件即可。无需再装一份插件。
- 若决定迁移到新版插件，先备份独立技能和原市场目录。确认旧插件的完整标识后再移除旧插件，把独立技能移到技能目录外，然后按上文安装。不要删除其他插件共用的市场。

### 安装中断后如何恢复

先查看报错中的失败步骤、安装前状态和复查结果。状态未知时，先运行 `codex plugin list --json` 和 `codex plugin marketplace list --json` 核对。修正报错后可以在原目录重试。

如果要撤销首次安装，仅移除本次新增的插件。确认新增市场没有其他使用者后再移除市场。升级失败时保留原市场，恢复原目录备份并按旧版说明重装，核对版本和启用状态。独立技能更新失败时先移开未通过校验的文件，再将已核验的备份放回原位置。

## 常见问题

**明明复制成功，为什么 Harness 找不到技能？**

新开会话，在可用技能中查找 `windows-clean-uninstall`。检查文件是否被保存为 `SKILL.md.txt`、是否多套了一层目录、本地技能功能是否开启。若显示的是旧版，请核对来源路径，项目内的同名技能可能优先加载。

**电脑上同时有 Harness 和 Codex，脚本会装到哪里？**

不带参数时，脚本优先使用 `DSH_HOME` 或已有的 `.dsh` 目录，其次查找 Codex 命令行工具。建议明确指定 `-Mode Harness` 或 `-Mode Codex`，每次只安装到一个位置。
