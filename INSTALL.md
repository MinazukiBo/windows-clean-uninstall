# 给 DeepSeek Harness 的安装说明

适用于 Windows 桌面端。用户明确要求安装本技能时，按下面的步骤执行。若用户只想了解内容，直接介绍即可。安装期间不要检查、关闭或卸载任何其他软件。

## 只需一个文件

1. 在目标 Windows 电脑上确定当前用户的 Harness 技能目录。默认路径是 `%USERPROFILE%\.dsh\skills`。若当前环境使用自定义的 Harness 主目录，改用该主目录下的 `skills`。不要写到远程沙盒的用户目录后声称已装到本机。
2. 通过 HTTPS 获取 [原始 SKILL.md](https://raw.githubusercontent.com/MinazukiBo/windows-clean-uninstall/main/plugins/windows-clean-uninstall/skills/windows-clean-uninstall/SKILL.md)。不需要克隆仓库、安装 Codex 或运行下载的脚本。
3. 核对下载内容为 UTF-8 Markdown，开头的 YAML 中 `name` 是 `windows-clean-uninstall`。按原始字节校验 SHA-256。若收到 HTML、错误页、截断内容或摘要不符，停止并说明原因。

   ```text
   4A52F690FF464C39001B937D4CBBAEF25F7F23E6B825EF61FC9BB2E6AD6E0971
   ```

4. 目标文件为技能目录下的 `windows-clean-uninstall\SKILL.md`。先确认路径和写入权限，避免沿意外的目录联接或符号链接写入。相同内容直接跳过。若存在不同版本或同名的平铺文件，保留原件，向用户说明冲突。首次安装只创建缺少的目录并按原始字节写入该文件。
5. 重新读取文件并核对摘要。报告实际路径和文件校验结果。能查看技能目录列表时再验证 Harness 是否识别了名称。无法验证时标明“文件已校验，待新会话确认”。不要用真实卸载测试。

若无法下载，可让用户提供本仓库中的原始 `SKILL.md`。若无法操作目标电脑，仅提供手动安装说明，不声称已成功安装。

## 检验识别结果

新开 Harness 会话，发送下面这段话。

> 请从当前可用技能中查找并读取 windows-clean-uninstall，告诉我它的来源路径和支持的三种操作。不要扫描系统、关闭程序或修改任何文件。

如未找到，检查目录是否多套了一层、文件是否被保存为 `SKILL.md.txt`、本地技能提供程序是否启用，以及项目内是否有同名技能。
