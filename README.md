# FOLDLIGHT · 折光

> 收下光，再还回去。

一款在超大地图上生存、成长、迎战首领的**纸海弹幕肉鸽**。自动武器替你开火；你负责走位和冲刺，按住折翼把敌人的弹幕收进来，松开时一次性返还。

用 Godot 4.6 开发，支持 Windows、Android 和网页版，三端可以好友联机。当前版本 **3.19.1**。

**[▶ 在线试玩](https://9191aaa.github.io/FOLDLIGHT/)**（电脑浏览器，键盘或手柄）　·　**[下载 Windows 版](https://github.com/9191aaa/FOLDLIGHT/releases/latest)**

![实机录像：按住折翼收纳弹幕，松开把它们返还出去](screenshots/v3191_gameplay.webp)

## 核心玩法

- **收纳与返光**：按住折翼收纳可反射的敌弹（上限 96 发），松开后把它们变成自己的攻击打回去。黑芯金边弹不能收纳，只能躲开。
- **六武器阵列**：折灯、环针灯、回潮鸥、潮钟、棱光扇、日裁线。本局拿到的武器全部保留、各自开火；重复选择升阶到 Lv.5，Lv.3 和 Lv.5 解锁专属变化。累计返出 8 发收纳弹，触发 3 秒阵列共鸣。
- **双线成长**：击杀攒经验，升级三选一；完成任务另得强化，并恢复 1 格生命。主动技能可以收藏多件，一次装备一件。

![无尽挑战后期：镜渊复影、潮汐织母与蚀日双铃同场，六把武器满阶](screenshots/v3191_endless_bosses.png)

## 无尽挑战：超大地图生存

- **三张大地图**：折叠三角洲、倒悬航渠、日轮列岛，尺寸从 7680×5120 到 8256×5504，有实体掩体、地标、永久航道和可展开的小地图。
- **七类任务**：驻守、队长、火力旗、接力、近场收弹、清剿、护送纸舟，按种子轮换，难度随存活时间和等级上升。
- **首领攻势**：8 级起迎战首领，名册共七位，最多六只同场。镜渊复影会复制你出场时的整套武器、等级和技能，再按你本轮收纳的数量向你射出追踪弹。
- **环境压力**：封区提前 12 秒预警，毒雾持续 60 秒，首领战伴随轰炸，长时间避战会引来围猎圈。所有危险都有预告，判定范围和画面一致。

![展开的无尽地图：首领位置、任务目标与封区](screenshots/v3191_endless_map.png)

## 三种模式

| 模式 | 内容 |
| --- | --- |
| 无尽挑战 | 超大地图生存、七类任务轮换与首领攻势 |
| 迷航 | 分支航图、房间战斗、局内构筑与区域首领；首次进入附操作教学 |
| 好友联机 | 双方以相同种子开始各自的无尽生存，按有效战斗时间比成绩；电脑和手机可以同房 |

三种模式共用同一套操作、战斗 HUD、三选一、暂停和结算界面。

![主菜单](screenshots/v3191_title.png)

![迷航：纸海航图与航路手记](screenshots/v3191_route_chart.png)

## 下载与试玩

**在线试玩**：直接打开 <https://9191aaa.github.io/FOLDLIGHT/>，用电脑浏览器和键盘或手柄游玩，首次加载约 50 MB。手机触控和网页好友房间暂不支持。

到 [最新 Release](https://github.com/9191aaa/FOLDLIGHT/releases/latest) 下载 3.19.1：

- **Windows**：`FOLDLIGHT_3.19.1_Windows_x64.exe`，单文件，双击运行。
- **网页版**：`FOLDLIGHT_3.19.1_Web.zip`，解压后用本地 HTTP 服务器打开 `index.html`。

Android APK 暂未提供，可以按下方「运行与构建」自行签名导出。旧版 [v2.0 经典战役·十二航](https://github.com/9191aaa/FOLDLIGHT/releases/tag/v2.0) 仍保留在 Releases 里。

## 操作

| 动作 | 键盘 | 手柄 |
| --- | --- | --- |
| 移动 | WASD／方向键 | 左摇杆／十字键 |
| 收纳／返光 | 按住／松开空格或 E | 按住／松开 A |
| 冲刺 | Shift | B |
| 主动技能 | Q | X |
| 暂停／继续 | Esc | Start |

菜单用同样的方向键选择，Enter／空格／E／A 确认，Esc／B 返回，M 静音。好友竞赛不能手动暂停，选奖励时停表。

手机网页版为横屏触控：左下摇杆移动，右下按住折翼收弹、松开返光，旁边是冲刺和主动技能。开局前可以在「自动识别／手机触控／电脑键鼠」之间选择界面。详见 [手机网页适配](foldlight/docs/MOBILE_WEB.md)。

## 运行与构建

使用 **Godot 4.6.3** 打开 `foldlight/project.godot`，按 F5 运行，或使用命令行：

```powershell
godot --path ./foldlight
godot --headless --path ./foldlight --export-release "Windows Desktop"
```

- **Windows**：输出 `foldlight/build/FOLDLIGHT_Refactor_Windows/FOLDLIGHT.exe`，使用独立的 `FOLDLIGHT Refactor Preview` 存档目录。需要对应版本的导出模板；构建产物不提交到 Git。
- **网页**：`Web` 单线程导出预设，输出 `foldlight/build/FOLDLIGHT_Web/index.html`，包含完整游戏、中文字体和音频兼容。见 [Web 导出](foldlight/docs/WEB_EXPORT.md)。在线试玩站点由 `gh-pages` 分支提供，更新时用新导出的 `FOLDLIGHT_Web` 目录内容整体替换该分支（保留 `.nojekyll`）。
- **Android**：通过 `foldlight/tools/export_android.ps1` 签名导出，最低 Android 7，包含 ARMv7、ARM64 与 x86_64。签名密钥保留在本机忽略目录。见 [Android 构建](foldlight/docs/ANDROID_BUILD.md)。
- **好友联机**：跨端玩家须连接同一房间后台。见 [原生与跨平台竞赛](foldlight/docs/NATIVE_RACE.md) 与 [网页竞赛](foldlight/docs/WEB_RACE.md)。

## 技术实现

- **引擎**：Godot 4.6.3 / GDScript。标题纸蛾、玩家、纸礁与灯台都是程序化矢量绘制。
- **联机后台**：[`services/room-service`](services/room-service/) 是独立的 Cloudflare Workers + D1 房间服务，负责建房、统一倒数、心跳和成绩；按规则版本隔离房间，拒绝新旧版本混赛。
- **自动化测试**：Godot 集成测试覆盖流程、存档、奖励输入、任务和联机规则，每个测试使用独立用户数据目录，不接触玩家存档。
- **性能记录**：所有弹幕共享 260 发总预算。每个版本都在真实战斗场景里做压力测试，原始数据见 `foldlight/docs/COMBAT_PERFORMANCE_*.md`；高密度场景目前还达不到稳定 60 FPS。

运行测试：

```powershell
./foldlight/tools/check_refactor.ps1 -GodotPath 'C:/path/to/godot.exe'
# 扫描全部历史集成测试，包含独立 Demo
./foldlight/tools/check_refactor.ps1 -GodotPath 'C:/path/to/godot.exe' -All
# 仅运行指定回归（仍先做项目导入）
./foldlight/tools/check_refactor.ps1 -GodotPath 'C:/path/to/godot.exe' -SelectedTests test_weapon_volley_accuracy,test_rogue_pressure_curve
```

日志在 `foldlight/build/refactor-checks/`。

## 项目结构

- `scripts/ui/foldlight_theme.gd`：共享颜色、字体、控件样式。
- `scripts/roguelite/ui/rogue_title_screen.gd`：主菜单构图与动作信号。
- `scripts/roguelite/rogue_session_controller.gd`：迷航流程与存档协调。
- `scripts/visuals/paper_art.gd`：共用纸蛾和纸海绘制。
- `scripts/ui/input_contract.gd`：共用操作绑定、导航与提示。
- `scripts/autoloads/touch_controls.gd`：独立多指操作、输入取消与网页安全边距。
- `scripts/roguelite/ui/mobile_presentation_layout.gd`：手机菜单布局与桌面布局恢复。
- `scripts/roguelite/ui/rogue_presentation.gd`：迷航与无尽共用的 HUD、奖励、暂停、设置和结算。
- `scripts/game.gd`：轻量应用入口。
- `scripts/endless/endless_slice_runtime.gd`：无尽任务、生存成长与竞赛适配，共用玩家、战斗和界面组件。

范围与验证说明见 [重构记录](foldlight/docs/godot-prompter/plans/unified_refactor.md)。

## 更新记录

逐版改动和历史验证数据见 [CHANGELOG.md](CHANGELOG.md)。

## 许可

修改请提交分支和 PR。MIT 许可证见 [LICENSE](LICENSE)。
