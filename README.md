# Kitten Space Agency 简体中文汉化

适用于 **Windows 版 2026.12.7.6067**。这是非官方的免费汉化补丁。

[下载 KSA-zh-CN-2026.12.7.6067.zip](https://github.com/fchvvjchvccj-cmyk/KSA-Chinese-Localization/releases/download/2026.12.7.6067/KSA-zh-CN-2026.12.7.6067.zip) · [查看本版说明与校验值](https://github.com/fchvvjchvccj-cmyk/KSA-Chinese-Localization/releases/tag/2026.12.7.6067) · [查找旧版补丁](https://github.com/fchvvjchvccj-cmyk/KSA-Chinese-Localization/releases)

## 安装与启动

1. 确认已安装 [Kitten Space Agency](https://ahwoo.com/app/100000/kitten-space-agency/) 的 6067 原版，保存进度并退出游戏。若还在使用旧版汉化，请先用旧包还原，再升级游戏。
2. 将上方 ZIP 完整解压到新文件夹。不要与旧汉化包混用。
3. 双击 **简体中文启动.cmd**，首次使用时输入包含 `KSA.exe` 的游戏目录。首次安装会显示自愿赞赏提示，关闭窗口或点击“继续安装（无需赞赏）”即可免费使用。

安装后直接运行 `KSA.exe` 默认显示简体中文。切换语言或还原前请先退出游戏。

| 入口 | 用途 |
| --- | --- |
| 简体中文启动.cmd | 检查、安装并以中文启动 |
| 原版英文启动.cmd | 保留汉化，本次以英文启动 |
| 仅安装汉化.cmd | 安装后不启动游戏 |
| 检查汉化包.cmd | 检查文件完整性，无需选择游戏目录 |
| 还原原始游戏.cmd | 恢复被替换的 6067 原版文件，不改动存档 |

请保留游戏目录中的 `.ksa-zh-backup`，还原时需要其中的原文件。安装器会拒绝错误版本和未知同名文件。游戏下次更新前请先还原，并等待对应版本的汉化。

安装包只含差分、汉化运行库、译文和相关工具与说明。它从本机 Windows 字体目录读取黑体，不分发系统字体、完整游戏程序或存档。无需安装 Python。

## 6067 适配内容

- 新增 368 条词典记录。重点补译任务规划器、轨道修正、通信中继、资源与电量转移、生命保障和发动机设计器。
- 词典共 4,730 条，覆盖全部 557 条原生语言记录。补齐防热盾、整流罩、空气储箱和水箱名称。
- 共检查 278 个部件模板、66 条资源描述、104 条提示和 271 处拼接文案。格式占位符、按键标签和控件隐藏编号均保留。

中文与英文各通过 2,719 项后台运行检查。另见[安装与还原测试](reports/distribution-tests.json)、[补丁完整性测试](reports/package-tests.json)和[版本适配报告](reports/version-adaptation.json)。未在游戏窗口中逐屏检查，也未验证自动驾驶模组。固定刻字、部分调试窗口和 kFS 编译器诊断可能仍显示英文。

## 源码与许可

`src/` 包含词表、动态文案和汉化运行库源码。原创部分采用 [MIT](LICENSE-MIT) 或 [GNU GPL v3.0](LICENSE-GPL-3.0) 双许可。游戏及第三方素材仍归原权利人所有。
