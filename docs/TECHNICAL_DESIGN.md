> 0.9 · 2026-12-15　种子与开港选择控制洄游，sky 位标志与 abyss_run 决定结局，新增 finales 存档记录。当前规则与实测见 [本轮审查](REVIEW_09.md)。下文保留历史记录。

# 0.8 · 2026-12-14
新增 recipes 独立存档字段和旧首领名称迁移。独立启动器 Play-Fullscreen.cmd 使用本机 Godot 路径。intro 阻挡实机战斗输入与推进，直接 tick 的自动代理跳过演出。 [操作与测试](TIDES_08.md)

# 0.7 · 2026-12-14
voyage 管理港口、鱼获与航志。base 管理装备和海况。combat 的主钩保存出竿时的活饵。旧版 v2 档案新增 marks、crossings 字段，缺失时默认为空。详见 [HARBOR_07.md](HARBOR_07.md)。

# 0.6 · 2026-12-14
voyage.expose 管理房间水纹，combat.on_kill 记录图鉴，scene 缓存漩涡帧。新增 review 与 undertow 两项测试。详见 [UNDERTOW_06.md](UNDERTOW_06.md)。

# 0.5 · 2026-12-14
档案版本 2。voyage 管理门槛、渔获、海图和存档迁移。测试使用独立 cfg。最新规则与测试见 [FISHERY_05.md](FISHERY_05.md)。

# 0.4 · 2026-12-14
base.acquire 接入夺取及鲸契，cores 为生效种类，ranks 记录额外等级。pledged 在 begin 重置，region 保留。combat.hit 负责累积伤害和开盾，foes.phase 负责三阶段，scene.glyph 统一地图符号。

# 0.3 · 2026-12-14
voyage.archipelago 生成正交房间与回环，LINKS 为双向邻接，MAP 为实际位置。passage 判定出海，enter 接受落点。arrange、nearby、trade 负责浮台，sign_contract 和 complete_deal 分开确认与扣费。场景绘制在 scene，贴图入口 folio。

# 0.2 · 2026-12-14
pixels.gd 用字符点阵和缓存纹理绘制。base.gd 内 generate_reefs、slide_reef、protected_by_reef 独立处理布局与碰撞。combat.gd 的 cost 依据目标类型计费。music.gd 为受伤独立保留 impact 播放器。

# 设计目标（实际进度见 PROGRESS.md）
# 6. 技术架构

使用Godot 4.x原生能力和GDScript。

采用模块化、数据驱动、可扩展、便于替换素材的结构。

推荐目录：

res://
  assets/
    art/
      player/
      cats/
      enemies/
      bosses/
      environments/
      hooks/
      items/
      ui/
      vfx/
    audio/
      music/
      sfx/
      ambience/
    fonts/
    shaders/
  scenes/
    core/
    player/
    combat/
    enemies/
    bosses/
    rooms/
    environments/
    items/
    ui/
    effects/
  scripts/
    core/
    player/
    combat/
    abilities/
    enemies/
    bosses/
    rooms/
    progression/
    economy/
    ui/
    audio/
    utilities/
  data/
    abilities/
    items/
    enemies/
    rooms/
    shops/
    balance/
  tests/
  tools/
  docs/

可根据实际需要合理调整。

推荐建立以下系统：

GameManager
RunManager
SaveManager
AudioManager
InputManager
RoomManager
CombatManager
AbilityManager
ItemManager
EconomyManager
EventManager
EffectManager
SettingsManager

只有真正需要跨场景持久存在的系统才使用Autoload。

避免所有逻辑堆在一个脚本里。

不要为了架构复杂而过度设计。

优先确保系统容易理解、容易调试、容易扩展。

重要数值尽可能使用自定义Resource或可编辑数据文件集中管理。

用户未来应该能够独立完成：

- 修改攻击力。
- 修改生命。
- 修改道具概率。
- 增加新道具。
- 增加新敌人。
- 调整商店价格。
- 替换图片。
- 替换音效。
- 修改关卡权重。

尽可能避免把关键数值硬编码在大量脚本中。

为重要函数和配置项添加中文注释。

---


# 7. 游戏画面与摄像机

采用2D俯视角。

基础设计分辨率：

640×360。

支持16:9。

实际窗口默认1280×720，支持1920×1080窗口及全屏模式。

像素资源保持清晰。

使用合适的CanvasItem缩放、整数缩放选择和纹理过滤设置。

UI需要在不同分辨率下保持可读。

战斗采用固定房间为主。

当前房间尽量完整显示在一屏。

允许轻微摄像机跟随、边界限制、镜头震动、战斗特写。

避免明显的晕动感。

震屏强度允许在设置中关闭或调整。

危险物体必须清晰可读。

---


# 30. 技术性能与稳定性

目标为普通Windows电脑1080p下达到60FPS。

重点处理：

大量鱼钩。
大量鱼线。
分裂攻击。
持续伤害。
电击链。
范围吸引。
Boss召唤。
粒子数量。
伤害数字。
频繁音效。

必要时使用对象池。

限制无限触发和无上限生成。

正确清理离开房间后的敌人、子弹、鱼钩与定时器。

场景切换后不会继续产生上一房间的伤害。

避免访问已释放对象。

避免重复绑定信号。

避免每帧进行大量全场景节点搜索。

禁止因为错误的暂停状态、慢动作状态或时间缩放导致游戏无法恢复。

在游戏重新开始时正确重置局内数据。

---


# 31. Debug与策划测试工具

为了我后续自己调整和测试，在开发版内提供一个可开关的调试面板。

推荐F1开启，仅在开发模式可用。

功能至少包括：

无敌。
恢复生命。
增加金币。
增加潮能。
清空当前房间敌人。
生成指定敌人。
生成指定Boss。
直接获得指定核心能力。
直接获得指定被动道具。
移除指定能力。
切换海域。
进入商店。
进入宝藏房间。
进入月亮事件。
重新生成当前房间。
显示当前攻击力。
显示攻击频率。
显示当前构筑。
显示FPS。
显示活动鱼钩与敌人数量。
设置或显示当前随机种子。
重新开始当前种子。

支持一键装配测试组合：

雷电渔网。
漩涡绞杀。
雷暴中心。
月光倒影。
巨兽捕获。

调试工具不得污染正常发布版。

---


## 0.1 实际接口
sea.tscn 只挂 main.gd。继承链从 base（状态与数据）→ combat（cast、move_hooks、lock_on、release_line）→ foes（attack、foes）→ voyage（begin、enter、tick、buy、save_game）→ art、scene、ui（绘制）→ main（输入与状态分派）。music 是子节点。所有列表随进入房间重建，掉落、商品和奇迹保存在房间字典。暂停采用 mode 分派，避免全局时间缩放。
编辑 scripts/base.gd 的 LIFE、PART、ITEMS、power、speed 调整生命、部件、价格、伤害和频率。ITEMS 为英文ID、中文名、说明、价格。12/20/28对应普通/稀有/史诗，18为特殊。全部唯一不可叠加，默认来自商店、宝箱或交易。加新物品要同步 voyage.offer 的池范围和 has(索引) 触发点，勿重排索引。敌人表与 foes.gd、art.gd 的类型数组对齐。调整模板见 region 和 wave，商店权重见 offer。
