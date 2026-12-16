# 《连海神都能钓》制作审查与市场验证方案

2026 年 12 月 14 日 · 0.8 设计评审。配套阅读 [操作与测试](TIDES_08.md) 和 [上轮调研](RESEARCH_07.md)。

## 制作判断

目前可以招募小规模试玩。暂不建议把这一版当作发行候选。对外只讲一个可以被镜头证明的动作。

> 海神劈下的那道雷，我能钓回来。

最短的演示应该从“雷已经要落下”开始。镜头中保留海兽、船、落点和鱼线。玩家在金色信号出现后反钓，云被卷回船边，周围敌弹散掉，海兽破盾。第二段倒回灯港，说明如何在鱼咬钩时争取这次机会。第三段演示同一个 Boss 拔走雷云与拔走旋涡后两种打法。片段均用实际游玩录像。不得把测试布景当作自然掉落或承诺未实现的结局。

## 市场与玩家

[SteamDB 年度发行统计](https://steamdb.info/stats/releases/) 本次读取的快照显示，2025 年共 21,147 款，2026 年截至查询已计 33,845 款。第三方统计会追补，年度数字只反映平台总供给。仅凭这两个数字无法判断生成式工具的占比、单个模型的影响或本作销量。[How To Market A Game 年度复盘](https://howtomarketagame.com/2026/01/27/what-the-hell-happened-in-2025/) 以评论里程碑筛选样本，存在发行时间和类型重叠差异。评测数不是利润。不要据此倒推本作的成功概率。

用户画像来自可比作品的玩法、标签与访谈，属于待验证的假设。本轮没有真实购买、愿望单、退款、访谈或留存数据。

| 人群 | 为什么点进来 | 为什么可能离开 | 要观察什么 |
| --- | --- | --- | --- |
| 熟悉俯视角动作肉鸽、喜欢练习反击的玩家 | 夺走首领正在使用的招式 | 被看不清的攻击击中，失败原因不明 | 死后能否复述出招和下次对策 |
| 喜欢构筑实验的玩家 | 先选择海流，再找活饵、夺取部位与船具的组合 | 最后的装备清单总是一样 | 下一局会否为了一个组合改变开局和路线 |
| 喜欢海上怪谈和未知发现的玩家 | 钓起倒影、偷走月亮、清空涡底 | 鱼全是加成，后续只有重复战斗 | 会否绕路、放弃已知收益尝试未知水纹 |
| 想要纯放松钓鱼的玩家 | 灯港、船长和海面 | 强制战斗与死亡重开 | 商店首屏直接展示战斗，避免错误预期 |

最接近的可比作品 [FISH FEAR ME](https://store.steampowered.com/app/3000120/FISH_FEAR_ME/) 已同时具有钓鱼、弹幕和动作肉鸽标签。海上题材和类型叠加无法单独证明差异化。[DREDGE](https://store.steampowered.com/app/1562430/DREDGE) 用出售、船体改进和危险海域串起未知探索，[开发访谈](https://www.gamedeveloper.com/design/trawling-in-the-deep-how-black-salt-games-made-spooky-fishing-rpg-i-dredge-i-) 值得关注的是休息和压力如何交替。[潜水员戴夫](https://store.steampowered.com/app/1868140/DAVE_THE_DIVER/) 的白天捕获决定夜间经营。这里把反馈压进同一场战斗，失去活饵就会改变回钩。[GONE Fishing](https://store.steampowered.com/app/3645890/GONE_Fishing/) 的多人求生和 [Wretched Depths](https://store.steampowered.com/app/2343240/) 的恐怖探索满足不同动机，本作先把单人反击做透。

## 从参考作品到本作的验证

| 观察来源 | 设计决策 | 验证或否决条件 |
| --- | --- | --- |
| [以撒开发复盘](https://www.gamedeveloper.com/business/postmortem-mcmillen-and-himsl-s-i-the-binding-of-isaac-i-)、[物品品质资料](https://bindingofisaacrebirth.wiki.gg/wiki/Item_Quality) | 保留有限资源的机会成本。0–4 表示基础品质，本作在界面直接显示，装备不沿线升级。低品质仍可完成联动 | 如果选项总按数字从大到小选，须再平衡效果、价格和提示 |
| [Dead Cells 武器设计访谈](https://www.gamedeveloper.com/design/designing-each-of-the-50-weapons-in-i-dead-cells-i-to-feel-distinctive)、[动画制作复盘](https://www.gamedeveloper.com/production/art-design-deep-dive-using-a-3d-pipeline-for-2d-animation-in-i-dead-cells-i-) | 区分出钩、驻留、回线命中与暴击。回程牵引让船的站位决定二次命中 | 关闭伤害数字后，仍应能判断回钩有没有切中 |
| [Cuphead 制作人访谈](https://www.gamedeveloper.com/business/road-to-the-igf-studio-mdhr-s-i-cuphead-i-) | 先做攻击图形和阶段升级，再定角色轮廓与乐句。灯母逼换位，砺齿压侧翼，砚姬从镜面威胁 | 隐藏首领名字后，玩家能否辨认并说出安全方向 |
| [Hades](https://store.steampowered.com/app/1145360/Hades/) 和 [GDC 对话系统介绍](https://gdconf.com/article/dive-into-the-dialogue-of-hades-at-gdc-2021/) | 本轮先用短台词连接漂船、倒影与失去的月亮。后续让对话回应上局夺走的部位 | 当前为固定短句，尚无跨局叙事系统，需记录跳过率 |
| [Another Crab’s Treasure](https://store.steampowered.com/app/1887840/Another_Crabs_Treasure/) | 利用海洋物件本身解释行为。自动起鱼保留，精确收竿换主动防御资源 | 辅助收竿玩家也必须能躲开全部基础招式，需专门测试 |
| [Riot 视觉清晰度](https://www.riotgames.com/en/news/valorant-shaders-and-gameplay-clarity)、[界面可访问性](https://gameaccessibilityguidelines.com/provide-high-contrast-between-text-ui-and-background/) | 低对比海面、暗底信息条、伤害使用暖边，反钓同时出现钩形。小地图在船靠近时避让 | 低亮度、灰度、缩放和高密度战斗录像逐帧审看 |
| [Pixel Joint 像素画教程](https://pixeljoint.com/forum/forum_posts.asp?TID=11299) | 用成簇水平笔触、冷暖偏色、局部反光代替均匀散点。海域各有七阶色带，保留共同的墨色、纸白和警戒色 | 小图检查剪影，大图检查断线、锯齿和像素密度。旧素材仍需逐件校色 |
| [SAROS 声音团队访谈](https://www.asoundeffect.com/saros-game-audio/)、[Wwise 交互音乐资料](https://www.audiokinetic.com/download/documents/Wwise_Fundamental_Approach_en.pdf#page=43) | 受击、紧急预警、心跳分轨。音乐按状态交叉淡入，首领末段增加旋律密度。普通咬击与电击有不同频段 | 捕获总线只验证有声、峰值和丢帧，仍需真耳盲听。同一紧急声道上的提示可能互相截断 |

## 生产流程和上线决策

1. 确认卖点。录制三段各十秒无旁白实机，一段反钓，一段偷月，一段普通清场。随机顺序给不了解项目的人看，记录他们实际复述的动作与想继续看的片段。
2. 首次体验。招募动作玩家、构筑玩家和探索玩家各 5 人。首局不口头解释，记录第一尾、首次反钓、首次主动换饵、第一次绕路、首次失败原因和是否主动重开。不要把操作熟练度与兴趣混为一谈。
3. 验收门槛均为内部假设。首轮建议 15 人中至少 12 人在两分钟内完成捕鱼和一次夺取，至少 10 人能复述最近一次死亡原因，至少 8 人会主动重开。样本只用于诊断，不能外推市场。
4. 重玩验证。邀请完成首轮的人隔天再玩，保留自由退出。按种子、船长、首领统计耗时、主动签契、舍弃高品装备、持有金币、构筑和退出原因。先比同一人前后两局，再按熟练度分层。第 10 局图鉴增长已经接近停滞，应优先增加改变规则的探索事件与结局。
5. 内容锁定后做发行检查。美术来源与授权清单、音量和色弱、16∶10 和超宽屏、手柄与改键、存档迁移与中断恢复、本地化、崩溃回归、商店素材和实机一致性逐项签收。当前均未完成发行验收。
6. 根据 [Steamworks 可见性](https://partner.steamgames.com/doc/marketing/visibility) 与 [新品节建议](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/tips?l=english) 规划公开试玩、反馈渠道和活动节奏。测演示版启动、首钩、完成、主动重开和愿望单走势，区分商店页面吸引力与实际可玩性。按 [Steam 内容调查](https://partner.steamgames.com/doc/gettingstarted/contentsurvey) 对照最终交付内容如实申报 AI 使用情况，保留创作与授权记录。没有提交、发布、发送或采集玩家数据。