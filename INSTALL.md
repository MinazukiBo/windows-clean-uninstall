# 给 DeepSeek Harness 的安装说明

适用于 Windows 桌面端。用户明确要求安装本技能时，按下面的步骤执行。若用户只想了解内容，直接介绍即可。安装期间不要检查、关闭或卸载任何其他软件。

## 手动安装或请 Harness 安装

1. 在目标 Windows 电脑上确定 Harness 实际扫描的技能根目录。默认路径是 `%USERPROFILE%\.dsh\skills`。若使用自定义的 Harness 主目录，改用该主目录下的 `skills`，也可选择已配置的自定义技能目录。不要写到远程沙盒的用户目录后声称已装到本机。
2. 通过 HTTPS 获取[与下方摘要对应的原始 SKILL.md](https://raw.githubusercontent.com/MinazukiBo/windows-clean-uninstall/bc85a95634d621892cf47c524773f0d49ae2d85e/plugins/windows-clean-uninstall/skills/windows-clean-uninstall/SKILL.md)。请勿混用其他版本的文件和下方摘要。不需要克隆仓库、安装 Codex 或运行下载的脚本。
3. 核对下载内容为 UTF-8 Markdown，开头的 YAML 中 `name` 是 `windows-clean-uninstall`。按原始字节校验 SHA-256。若收到 HTML、错误页、截断内容或摘要不符，停止并说明原因。

   ```text
   70A5ADF990F3600BEDD0619F7231C6DB0C729E38D2333333C428C1B16CFCFA73
   ```

4. 目标文件为技能根目录下的 `windows-clean-uninstall\SKILL.md`。先确认路径和写入权限，避免沿意外的目录联接或符号链接写入。若根目录下已有同名平铺文件 `windows-clean-uninstall.md`，或目标文件内容不同，请停止安装，保留原件并说明冲突。无冲突且目标内容相同则跳过写入。首次安装只创建缺少的目录并按原始字节写入该文件。
5. 重新读取文件并核对摘要，报告实际路径和文件校验结果。**文件校验通过不等于 Harness 已发现技能。** 请从宿主的可用技能列表核实名称和来源路径。无法验证时标明“文件已校验，待新会话确认”。不要用真实卸载测试。

若无法下载，可让用户提供本仓库中的原始 `SKILL.md`。若无法操作目标电脑，仅提供手动安装说明，不声称已成功安装。

## 改用 PowerShell 脚本时

[install.ps1](install.ps1) 的 `-Mode Harness` 只使用默认用户目录。指定自定义目录时，使用 `.\install.ps1 -Mode Skill -SkillsRoot 'D:\MyAgent\skills'`，将示例路径换成本机技能根目录的绝对路径，无需附加技能名。

这两种模式只比对仓库源文件和目录式目标文件的 SHA-256，内容不同会中止。脚本不读取上面的固定摘要，也不检查同名平铺文件。运行前请自行核对源文件摘要，并按第 4 步排查冲突。`Verified skill` 仅表示目标文件与仓库源文件一致。

## 检验识别结果

新开 Harness 会话，发送下面这段话。

> 请从当前可用技能中查找并读取 windows-clean-uninstall，告诉我它的来源路径和支持的三种操作。不要扫描系统、关闭程序或修改任何文件。

如未找到，检查目录是否多套了一层、文件是否被保存为 `SKILL.md.txt`、本地技能提供程序是否启用，以及项目内是否有同名技能。
