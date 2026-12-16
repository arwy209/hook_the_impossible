> 0.9 · 2026-12-15　新增 assets/fusion 简中字体 Fusion Pixel Font 2026.11.10，SIL OFL 1.1。分发保留 OFL.txt 与 LICENSES 目录全部上游声明。当前规则与实测见 [本轮审查](REVIEW_09.md)。下文保留历史记录。

# 0.8 · 2026-12-14
本轮新增海面、首领、闪电及合成音色由项目代码绘制和生成。调研链接为设计参考，未导入竞品文件。发行前须再审查全项目来源与申报范围。 [操作与测试](TIDES_08.md)

# 0.4 · 2026-12-14
新增21张原创像素图。port 是标题港景，pilot 为船猫，bank 为岸景，sound 为两张海面，wreck 与 abyss 为首领，mark 为9种导航图标。由自编绘图程序生成，无外部图包。

# 0.3 · 2026-12-14
新增 62 张本项目原创 PNG，未取用第三方商业游戏素材。assets 中 0_ 至 7_ 为基础敌人，各三张，实际部分帧相同；item0–24 对应 ITEMS 索引，item-1 到 -4 为补给和刷新。reef、bed 为礁与海床，boat、shop、whale 为主船、鱼市与鲸。替换同名同尺寸透明图即可。未做发行法律审查。

# 0.2 · 2026-12-14
新增 scripts/pixels.gd 的手绘字符点阵与自动描边，非外部图包。编辑 PATTERNS、MAIN、SHADE，保留索引；art.gd 的 stamp 负责缩放。新增受击、回切和牵引音均由 music.gd 合成。无新增外部素材。

# 素材清单
未引入下载的第三方美术、音频、字体或游戏素材。保留原工程 Godot 默认 icon.svg，仅用作项目图标，发行前替换为原创标志。系统字体通过 SystemFont 请求 Microsoft YaHei、Noto Sans CJK SC 或 SimHei，不打包字体。引擎和发布许可证清单留待导出阶段核对。

|当前入口|替换建议，逻辑像素与帧数|
|---|---|
|scripts/art.gd boat|船32×32、猫16×16，各4帧，竿分层|
|scripts/art.gd beast|普通32×32，精英48×48，首领128×128，待机与攻击各4帧，失能部件分层|
|scripts/art.gd icon|核心和被动各20×20单帧，以核心索引和被动索引加10区分|
|scripts/scene.gd world|钩16×16，环境奇迹96×96，4帧|
|scripts/art.gd sea 及 ui.gd title|640×360背景，水波独立层|
|scripts/music.gd TONES、score|按键名替换 bank 的 AudioStream，曲目顺序为菜单、战斗、首领、海浪。当前运行时生成16kHz、16位单声道 WAV 流|

所有动画目前通过代码执行，没有预烘焙帧图。建议将外置素材放入 res://assets/，在对应函数用 draw_texture 替换绘制段。