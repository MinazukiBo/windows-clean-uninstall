# Windows 完全卸载

用一句话让 DeepSeek Harness 或 Codex 帮你卸载 Windows 软件和游戏。默认也会清理确认属于它的本地残留。可以只卸程序、只清理旧版残留，或只检查有没有卸干净。

**[下载完整安装包](https://github.com/MinazukiBo/windows-clean-uninstall/releases/download/v1.0.2/windows-clean-uninstall-v1.0.2.zip)** · [只下载 SKILL.md](https://github.com/MinazukiBo/windows-clean-uninstall/releases/download/v1.0.2/SKILL.md) · [v1.0.2 更新说明](https://github.com/MinazukiBo/windows-clean-uninstall/releases/tag/v1.0.2)

这是给 AI 助手使用的技能。安装时不会卸载任何软件，也不会在后台自动清理。

## 安装到 DeepSeek Harness

把下面这句话发给目标电脑上的 DeepSeek Harness。

```text
请按 https://github.com/MinazukiBo/windows-clean-uninstall/blob/main/INSTALL.md 把「Windows 完全卸载」安装到本机 DeepSeek Harness 的用户技能目录。只安装技能，不要卸载软件。完成后告诉我安装位置和技能是否已识别。
```

如果 Harness 打不开 GitHub 网页，可以把链接换成[纯文本安装说明](https://raw.githubusercontent.com/MinazukiBo/windows-clean-uninstall/main/INSTALL.md)。也可以下载上面的 `SKILL.md`，按[手动安装说明](INSTALL.md)放到技能目录。

## 安装到 Codex

1. 首次安装请下载[完整安装包](https://github.com/MinazukiBo/windows-clean-uninstall/releases/download/v1.0.2/windows-clean-uninstall-v1.0.2.zip)，解压到准备长期保留的位置。Codex 会从这个目录读取本地插件市场。已有旧版请先看[更新或移除技能](INSTALL.md#更新或移除技能)。
2. 在包含 [install.ps1](install.ps1) 的文件夹里打开 PowerShell。安装需要支持 `codex plugin` 的 Codex 命令行工具。

   ```powershell
   .\install.ps1 -Mode Codex
   ```

3. 重新打开 Codex，在插件菜单中找到 **Windows 完全卸载**。

如果电脑限制运行脚本，参见[直接使用 Codex 命令安装](INSTALL.md#直接使用-codex-命令安装)。其他支持 `SKILL.md` 的助手也可以[指定技能目录安装](INSTALL.md#其他助手)。

## 装好后怎么用

选一句发给助手，把「软件名」换成实际名称。

| 想做什么 | 可以这样说 |
| --- | --- |
| 只检查 | 帮我看看「软件名」卸干净没。只检查，不要改动文件或设置。 |
| 只清理旧版 | 只清理「软件名」的旧版残留，保留当前版本，不要运行卸载器。 |
| 卸载并保留数据 | 卸载「软件名」，保留存档和设置。其他个人数据请先问我。 |
| 只卸程序 | 只卸载「软件名」的程序本体，不额外清理残留。 |
| 独立解压的便携版 | 卸载我解压到 D:\Apps\示例工具 的便携版，保留我放进去的文档和预设。 |

如果有多个版本，建议写清要处理的版本号。**只检查时不会删除任何东西。** 卸载或清理前，如果你还没说明哪些个人数据要保留，助手会先问你。共享组件和无法确认归属的文件会保留，并说明原因。

完成后，助手会说明软件是否还在、存档和设置怎么处理、哪些项目还需复查。遇到权限不足或需要重启的情况，会告诉你哪些地方暂时无法确认。

[更新或移除技能](INSTALL.md#更新或移除技能) · [解决安装问题](INSTALL.md#常见问题) · [查看技能内容](plugins/windows-clean-uninstall/skills/windows-clean-uninstall/SKILL.md)
