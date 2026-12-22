# 改哪里以及先查什么

|问题|先读|连带检查|
|---|---|---|
|启动、窗口、输入|project.godot、sea.tscn、main.gd|Play-Fullscreen.cmd、暂停、失焦|
|钓鱼、通行、保存|voyage.gd 的 drift、land_fish、passage、read_game|同脚本的特殊结算、离场和设置|
|旧战斗|base.gd、combat.gd、foes.gd|tests/breakwater.gd、反馈和显示|
|绘制与界面|art.gd、pixels.gd、scene.gd、ui.gd、folio.gd|main._draw、缩放和未知信息|
|声音与调参|music.gd、designer.gd|main._ready、独立配置文件|

脚本路径相对 scripts。本表是入口索引，新增模块、入口迁移或文件改名时随提交更新。
