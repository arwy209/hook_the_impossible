> **TASK-009 · 三海 Demo 待评审** 项目默认启动三海试玩版。使用 Godot 4.7.2 导入项目后按 F5。旧版仍可打开 sea.tscn。 [当前设计](docs/TIDE_GDD.md) · [验证记录](docs/TIDE_QA.md) 。以下保留此前记录。

# Hook the Impossible · 连海神都能钓

Godot 4.7.2 · 2D 海域探索动作肉鸽。在 Godot 中导入 project.godot 并运行。Windows 可用 Play-Fullscreen.cmd，启动器优先查找本机 D 盘引擎，其次查找 PATH 中的 godot。

WASD 航行，左键抛钩，右键牵引、夺取或反钓。E 交互，F 换饵，B 背包，Tab 海图，C 船况，空格猫爪，Q 修船。F11 全屏。

**调试版按 F2 进入策划试航，F3 运行或暂停，F4 回到原游戏，F5 按实验参数重开。** 试航内再次按 F2 收放面板。方案页保存 A/B/C，右下角双击确认恢复初始参数。

- [策划编辑器说明与实验配方](docs/DESIGNER.md)
- [以撒数值与构筑研究](docs/ISAAC_STRATEGY.md) · [118 件道具拆解](docs/ISAAC_CASES.md) · [717 件底表](docs/ISAAC_ITEMS.csv) · [离线研究台](docs/ISAAC_INDEX.html)
- [开发进度](docs/PROGRESS.md)
- [设计文档](docs/GDD.md)
- [回归测试](docs/TEST_PLAN.md)
- [素材许可](docs/ASSET_LICENSES.md)

v0.9.0 为接入编辑器前基线。v0.10.0 为首个内置编辑器版本。正式游玩存档不会随 Git 分支或标签切换自动回滚。