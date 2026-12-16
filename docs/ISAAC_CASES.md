# 从同档差异读懂道具设计

[回到研究](ISAAC_STRATEGY.md) · [完整结构表](ISAAC_ITEMS.csv)

118 个案例。覆盖本版全部 40 件 Q4，其他品质抽样。D 为当前单发伤害。中列按普通情况下的主要机制简写，右列为设计分析。名称连到灰机词条，遇到别名请按 ID 在[道具表](https://isaac.huijiwiki.com/wiki/道具)查。品质以 PC 1.7.9b 为准，基础效果对照 [EID 版本文件](https://github.com/wofsauge/External-Item-Descriptions/blob/98c6d89db0662b5edf1fb2d69c016da653b84763/descriptions/rep/zh_cn.lua)、[官方更新](https://store.steampowered.com/news/posts/?appids=250900&enddate=1668130436&feed=steam_community_announcements)、[胎儿博士](https://bindingofisaacrebirth.wiki.gg/wiki/Dr_Fetus)、[怀表](https://bindingofisaacrebirth.wiki.gg/wiki/Stop_Watch)、[魅魔](https://bindingofisaacrebirth.wiki.gg/wiki/Succubus)等，特殊人物与版本有例外。

## Q4 · 40 件

|ID|道具|主要规则|策划观察点|
|---|---|---|---|
|4|[柯吉猫的头](https://isaac.huijiwiki.com/wiki/C4)|+0.5 普通伤害，另有 ×1.5|基础约 6.64，已拿魔法蘑菇时只新增普通部分。看拾取顺序的边际差。|
|12|[魔法蘑菇](https://isaac.huijiwiki.com/wiki/C12)|+0.3 伤害、×1.5、+0.3 移速、+2.5 射程、加容器并补血|同倍率组也有非输出补偿，低血时价值升高。|
|52|[胎儿博士](https://isaac.huijiwiki.com/wiki/C52)|换炸弹，D≤6 时 10D，更高为 5D＋30|D＝6 时两段同为 60。D＝10 只给 80，避免高攻端无限放大。测试自伤。|
|105|[六面骰](https://isaac.huijiwiki.com/wiki/C105)|6 格，重抽当前房间底座|改变的是剩余每个房间的用途。记录空走回头路和最后没用掉的格数。|
|108|[圣饼](https://isaac.huijiwiki.com/wiki/C108)|多数大额伤害压到半心|原本就扣半心时不省血，后期整心伤害场景显著升值。|
|114|[妈妈的菜刀](https://isaac.huijiwiki.com/wiki/C114)|持刀 2D，约三分之一蓄力触及 6D|满伤后仍能换距离。分别量近身风险和远投效率。|
|118|[硫磺火](https://isaac.huijiwiki.com/wiki/C118)|常规射速乘三分之一，完整一束 9 段|提前蓄力能消化进房后的等待。记录命中段数而非只记释放次数。|
|149|[吐根酊](https://isaac.huijiwiki.com/wiki/C149)|额外 40 伤，射速约三分之一，抛物线爆炸并中毒|低血敌人溢伤极多，自伤和弹道决定可用性。|
|168|[史诗胎儿博士](https://isaac.huijiwiki.com/wiki/C168)|瞄准落点，约 1.5 秒后落下导弹，20D|基础理论 70。高速目标可能早已离开。让玩家能预判。|
|169|[巨人独眼](https://isaac.huijiwiki.com/wiki/C169)|0.42 倍频率，2D＋8，溢出继续前进|要看一发穿过几只，以及没打死时的第二轮等待。|
|182|[圣心](https://isaac.huijiwiki.com/wiki/C182)|伤害 ×2.3 再 +1，追踪，射速 −0.4，弹速 −0.25|单发由 3.5 到 9.05，追踪同时改善兑现率，强度不只来自倍率。|
|223|[纵火狂](https://isaac.huijiwiki.com/wiki/C223)|给 5 炸弹，免疫爆炸并可从爆炸恢复半红心|把危险变资源。配自爆武器时验能否稳定回血，哪些伤害不算爆炸。|
|232|[怀表](https://isaac.huijiwiki.com/wiki/C232)|+0.3 移速，敌人移动和攻击速度降至八成|理想等比情况下原 1 秒的周期变 1.25 秒，玩家和敌人两端一起改变。|
|245|[完美视力](https://isaac.huijiwiki.com/wiki/C245)|两发，每发 0.8D|全中 1.6 倍，失手一发剩 0.8 倍。对已有多发有专门兼容。|
|292|[撒但圣经](https://isaac.huijiwiki.com/wiki/C292)|6 格，给 1 黑心，打头目前用可把奖励改成恶魔交易|把必得奖励变成可能买不起的机会，测拒买率。|
|313|[神圣屏障](https://isaac.huijiwiki.com/wiki/C313)|每间房挡第一次伤害|五间房各中一次能省五次，同一房中五次只省一次。间接保护开门率。|
|331|[神性](https://isaac.huijiwiki.com/wiki/C331)|+0.5 伤、−0.3 射速、−0.3 弹速，追踪与固定伤害光环|固定光环减少对高面板依赖。记录掠过时间。|
|360|[淫魔](https://isaac.huijiwiki.com/wiki/C360)|普通角色下跟班复制射击，伤害约 75%|理想同中 1.75 倍，实际受跟随延迟和方向影响。莉莉丝等有例外。|
|395|[科技X](https://isaac.huijiwiki.com/wiki/C395)|激光环，常规区间每段倍率跟蓄力比变化|玩家能用最小蓄力抢击杀，或等大环扫群。|
|415|[光明之冠](https://isaac.huijiwiki.com/wiki/C415)|2 魂心，容器没有缺血时 ×2 伤害，受伤后本房失效|负反馈可能导致越挨打打得越久，分别测高手和新手。|
|441|[超级喷射](https://isaac.huijiwiki.com/wiki/C441)|12 格，持续约 15 秒的大型光束，可跨房|提前规划一连串战斗，换房时长会消耗有效时间。|
|477|[虚空](https://isaac.huijiwiki.com/wiki/C477)|6 格，吸收被动换两项随机属性，吸收主动留下其效果|差道具变燃料。测玩家是否停止阅读所有普通道具。|
|489|[无限面骰](https://isaac.huijiwiki.com/wiki/C489)|可切换多种骰子，费用随使用模式变化|保留不同操作的成本，配置首值 2 不能代表所有模式。|
|531|[泪血症](https://isaac.huijiwiki.com/wiki/C531)|普通加伤 1、修正 ×1.5、射速约三分之一、落点分裂|单体看大弹，群体看小弹覆盖，避免每个子弹再无限分裂。|
|550|[铲子碎片](https://isaac.huijiwiki.com/wiki/C550)|第一块铲子碎片，持续招来踩踏，4 格可压制一段|这是主动接受额外风险的任务起点。看玩家为它改不改路线。|
|551|[铲子碎片](https://isaac.huijiwiki.com/wiki/C551)|第二块碎片，完成对应挑战后接续任务|不能单独用作战力基准。统计普通池时应另标任务件。|
|552|[妈妈的铲子](https://isaac.huijiwiki.com/wiki/C552)|完整铲子，4 格开通道，还能在指定地点挖掘|同一工具同时承载常规跳层和特殊目标。|
|581|[灵能苍蝇](https://isaac.huijiwiki.com/wiki/C581)|自动拦截敌弹的跟班|量高弹密度下每秒挡几次，接触和地面威胁是否仍重要。|
|625|[超级蘑菇](https://isaac.huijiwiki.com/wiki/C625)|12 格，约 30 秒巨化无敌、×4 伤害、射速 −1.9|跨房清场奖励熟悉路线的人。次数少，误用很昂贵。|
|628|[死亡证明](https://isaac.huijiwiki.com/wiki/C628)|进入可挑选已解锁道具的特殊区域，通常取一件|价值来自确定补上缺件。记录玩家最常找什么。|
|636|[R键](https://isaac.huijiwiki.com/wiki/C636)|重新开始并保留积累，计时不重置|把强度换成长局和额外路线。注意时间门与重复收益。|
|643|[终末天启](https://isaac.huijiwiki.com/wiki/C643)|在本版给 2 魂心、飞行，并保留普通射击同时可蓄光束|并行输入降低蓄力机会成本。切勿把后续版本的调整混进来。|
|664|[大胃王](https://isaac.huijiwiki.com/wiki/C664)|+1 容器并补满，底座可轮换成食物，每份带临时伤害和永久属性，移速 −0.03|连续吃十次约损失 0.3 移速，稳定成长有累积代价。|
|678|[剖腹产](https://isaac.huijiwiki.com/wiki/C678)|追踪胎儿持续接触，1.7.9 补丁将段伤调为 75%|看接触时长和多目标转移，补丁帧口径与资料站每秒速率分开记录。|
|689|[错误王冠](https://isaac.huijiwiki.com/wiki/C689)|每个适用底座快速轮换 5 件|扩大选择面，靠记忆和时机取货。也会更快消耗候选。|
|691|[十字圣球](https://isaac.huijiwiki.com/wiki/C691)|重抽 Q0、Q1，Q2 约三分之一重抽|剩下的底座越多越值钱。末层拿到时影响可能很小。|
|698|[作孽双子](https://isaac.huijiwiki.com/wiki/C698)|两名射击跟班各约 37.5% 伤害|两名合计与普通淫魔的额外 75% 接近，差异在空间分布。|
|706|[无底坑](https://isaac.huijiwiki.com/wiki/C706)|4 格，牺牲底座变成攻击蝗虫|稳定兑现放弃的物品。区分本版和忏悔+的品质伤害规则。|
|711|[生死逆转](https://isaac.huijiwiki.com/wiki/C711)|6 格，切换符合条件的虚实底座，拿走后可在离房前再翻|资源要求发生在离房前。测离房误损失比例。|
|723|[计数二十面骰](https://isaac.huijiwiki.com/wiki/C723)|6 格，按内部 ID 向前换，跳过不合法目标|知识替代随机。例 182 的后一个有效 ID 可成为找圣心的线索，须核对解锁。|

## Q3 · 35 件

|ID|道具|主要规则|策划观察点|
|---|---|---|---|
|1|[悲伤洋葱](https://isaac.huijiwiki.com/wiki/C1)|普通射速 +0.7|查看上限前后两次拾取的差别。|
|3|[弯勺魔术](https://isaac.huijiwiki.com/wiki/C3)|普通泪弹追踪|提高实际命中，打静态大目标时提升较小。|
|50|[史蒂文](https://isaac.huijiwiki.com/wiki/C50)|普通伤害 +1|对照五芒星附加的开门率。|
|51|[五芒星](https://isaac.huijiwiki.com/wiki/C51)|伤害 +1，开门率 +10 个百分点|本层已封顶时额外收益会顺延到后续。|
|58|[影之书](https://isaac.huijiwiki.com/wiki/C58)|3 格，约 10 秒无敌|可换贴脸输出，也可换安全通行。|
|69|[巧克力牛奶](https://isaac.huijiwiki.com/wiki/C69)|蓄力上限约 4 倍单发|考虑提前蓄力与过量伤害。|
|81|[嗝屁猫](https://isaac.huijiwiki.com/wiki/C81)|9 条额外生命，容器变 1|牺牲每次容错换重复尝试。|
|90|[小石头](https://isaac.huijiwiki.com/wiki/C90)|+1 伤、+0.2 射速、−0.2 移速|同时给两个输出维度，用操作难度补偿。|
|104|[寄生虫](https://isaac.huijiwiki.com/wiki/C104)|命中分两颗，各半伤|子弹能否命中别人才决定总量。|
|109|[金钱=力量](https://isaac.huijiwiki.com/wiki/C109)|每枚硬币 +0.04 普通加伤|结账前后各看一次面板。|
|133|[嗝屁猫的爪子](https://isaac.huijiwiki.com/wiki/C133)|用一容器换三魂心|短期有效生命和长期支付能力冲突。|
|153|[变异蜘蛛](https://isaac.huijiwiki.com/wiki/C153)|四发，射速 ×0.42|每轮平均中 2.38 颗才追平裸装全中。|
|203|[慈善捆绑包](https://isaac.huijiwiki.com/wiki/C203)|部分掉落有 50% 成双|要区分适用掉落物和所有收益。|
|208|[冠军腰带](https://isaac.huijiwiki.com/wiki/C208)|+1 伤，同时提高精英出现机会|增加输出也改变之后的房间压力。|
|224|[柯吉猫的身体](https://isaac.huijiwiki.com/wiki/C224)|射速修正 +0.5，射程 ×0.8，命中分裂四颗半伤|理论分裂总伤为 2D，实际需有其他目标接住。|
|249|[额外选择](https://isaac.huijiwiki.com/wiki/C249)|适用头目奖励二选一|提高拿到适合品的概率，控制总件数。|
|301|[巨蟹座](https://isaac.huijiwiki.com/wiki/C301)|给三魂心，本房受伤后后续伤害压低|一间连伤多次的价值高于每间只中一次。|
|341|[撕碎的照片](https://isaac.huijiwiki.com/wiki/C341)|射速 +0.7、弹速 +0.16|两种速度影响不同，一项可能封顶。|
|356|[车载电池](https://isaac.huijiwiki.com/wiki/C356)|主动效果执行两次，依兼容而定|治疗和重抽重复执行的含义完全不同。|
|374|[圣光](https://isaac.huijiwiki.com/wiki/C374)|圣光基础约 10%，幸运 9 时约 50%，光柱 3D|命中和范围目标数影响最后收益。|
|402|[混沌](https://isaac.huijiwiki.com/wiki/C402)|混沌把通常底座的来源打乱|扩大意外组合，降低定向搜索的可靠性。|
|408|[祭祀之刃](https://isaac.huijiwiki.com/wiki/C408)|击杀有机会留下伤害环|选择先杀靠近人群的低血目标。|
|414|[更多选择](https://isaac.huijiwiki.com/wiki/C414)|适用宝箱房道具二选一|分离看见件数和真正获得件数。|
|417|[魅魔](https://isaac.huijiwiki.com/wiki/C417)|站进移动光环可得 1.5 倍伤害|把增伤换成主动追随危险位置。|
|422|[发光沙漏](https://isaac.huijiwiki.com/wiki/C422)|每层可回退三次|换层前剩余次数容易过期，影响冒险意愿。|
|459|[鼻窦炎](https://isaac.huijiwiki.com/wiki/C459)|约 20% 发射黏附弹，最长约十秒，不随幸运变化|持续伤害对厚血目标有价值。|
|490|[伊甸的灵魂](https://isaac.huijiwiki.com/wiki/C490)|按当前池生成两件，初始未充满|提前规划希望在哪个房间充满。|
|494|[雅各布天梯](https://isaac.huijiwiki.com/wiki/C494)|命中出约半伤电弧，最多波及另外四个敌人|打孤立目标与密集群差异大。|
|495|[断魂椒](https://isaac.huijiwiki.com/wiki/C495)|蓝火持续约两秒，基础 1/12，最高 1/2|可挡弹，记录避免了多少伤害。|
|496|[安乐死](https://isaac.huijiwiki.com/wiki/C496)|普通敌人即死针，基础 1/30，最高 1/4|首领改为 3D，保证仍有回报。|
|514|[损坏的调制解调器](https://isaac.huijiwiki.com/wiki/C514)|部分敌弹暂停后消失，部分清房奖励翻倍|防守与经济分别记录，不能只统计清场。|
|515|[神秘礼物](https://isaac.huijiwiki.com/wiki/C515)|根据当前位置开道具，有特殊例外|一格携带机会换地点选择。|
|524|[科技零](https://isaac.huijiwiki.com/wiki/C524)|泪弹之间连电|实际伤害看连线覆盖而非弹体命中。|
|609|[永恒六面骰](https://isaac.huijiwiki.com/wiki/C609)|2 格重抽，单件约 25% 消失|把留下当前物品设为基准，低价值才适合赌。|
|712|[所罗门魔典](https://isaac.huijiwiki.com/wiki/C712)|生成道具魂火，约 25% 偏向当前房间池|获得强效果后还要避免载体破损。|

## Q2 · 22 件

|ID|道具|主要规则|策划观察点|
|---|---|---|---|
|2|[内眼](https://isaac.huijiwiki.com/wiki/C2)|三发，射速 ×0.51|一轮爆发强，射偏后有空档。|
|5|[我的镜像](https://isaac.huijiwiki.com/wiki/C5)|+1.5 伤害，幸运 −1，弹道折返|测横移回收时击中第二个敌人的比例。|
|46|[幸运脚](https://isaac.huijiwiki.com/wiki/C46)|幸运 +1，同时影响部分收益与胶囊|接近概率拐点时比零幸运更有价值。|
|63|[蓄电池](https://isaac.huijiwiki.com/wiki/C63)|可储存第二轮充能|满格时减少浪费，不直接生产能量。|
|64|[Steam大促](https://isaac.huijiwiki.com/wiki/C64)|常规商店价格减半|越早拿、未来买得越多，收益越高。注意整数价格。|
|92|[超级绷带](https://isaac.huijiwiki.com/wiki/C92)|加容器、恢复红心并给 2 魂心|生命和开门保护合并，适合刚失血的局面。|
|116|[9伏特](https://isaac.huijiwiki.com/wiki/C116)|先充满，之后每次使用补首格|对 2 格主动比 6 格主动影响大。|
|134|[嗝屁猫的尾巴](https://isaac.huijiwiki.com/wiki/C134)|提高出箱机会，可能损失普通掉落|概率收益依赖钥匙库存。|
|145|[嗝屁猫的头](https://isaac.huijiwiki.com/wiki/C145)|1 格，生成 2–4 只蓝苍蝇|每房都能用，竞争主动槽，兼有套装价值。|
|156|[修女服](https://isaac.huijiwiki.com/wiki/C156)|受伤补 1 格|注意与自伤、治疗之间的闭环。|
|197|[耶稣果汁](https://isaac.huijiwiki.com/wiki/C197)|+0.5 伤、+1.5 射程|作为普通二属性装备的比较基线。|
|222|[反重力](https://isaac.huijiwiki.com/wiki/C222)|射速修正 +1，按住能让泪弹悬停|用存弹换集中释放的时机。|
|297|[潘多拉魔盒](https://isaac.huijiwiki.com/wiki/C297)|一次性消耗，奖励跟所在楼层变化|把背包占用时间变成成本。|
|330|[豆奶](https://isaac.huijiwiki.com/wiki/C330)|5.5 倍射速，0.2 倍单发|触发次数与单次命中强度彻底分离。|
|376|[补货](https://isaac.huijiwiki.com/wiki/C376)|商店购买后补货，重复购买变贵|让富余资金有继续花的地方。|
|416|[深口袋](https://isaac.huijiwiki.com/wiki/C416)|清房没奖励时补 1–3 币，上限提高至 999|同时改善下限和上限，先看穷局。|
|479|[熔炉](https://isaac.huijiwiki.com/wiki/C479)|吞下饰品保留效果|将暂时占槽改为永久成长。|
|485|[被掰弯的硬币](https://isaac.huijiwiki.com/wiki/C485)|一半概率复制，一半概率清空换一币|数量期望看起来公平，关键道具不可替代。|
|536|[祭坛](https://isaac.huijiwiki.com/wiki/C536)|最多献出两个跟班换等量恶魔道具|弱跟班获得第二种退场价值。|
|599|[巫毒娃娃头](https://isaac.huijiwiki.com/wiki/C599)|每层增一间诅咒房并改善房间|增加了接触特定道具池的机会。|
|621|[红豆汤](https://isaac.huijiwiki.com/wiki/C621)|加伤 21.6 后约三分钟衰减，击杀可延缓|鼓励连战，与搜图时间竞争。|
|665|[嗝屁猫的眼睛](https://isaac.huijiwiki.com/wiki/C665)|提前查看箱子等容器内容|信息价值要按省下的资源计算。|

## Q1 · 17 件

|ID|道具|主要规则|策划观察点|
|---|---|---|---|
|33|[圣经](https://isaac.huijiwiki.com/wiki/C33)|圣经，4 格本房飞行，有特定首领例外|地形会改变主动价值。特殊敌人必须单列。|
|35|[死灵之书](https://isaac.huijiwiki.com/wiki/C35)|4 格，对全屋敌人各 40 伤|一只 200 血和五只 40 血的总收益不同。|
|60|[梯子](https://isaac.huijiwiki.com/wiki/C60)|跨一格坑|一张地图能否让玩家真拿到额外奖励，比面板更重要。|
|87|[洛基的角](https://isaac.huijiwiki.com/wiki/C87)|基础 25% 四向射击，幸运 15 达到必发|站在敌群中间才有意义，靠墙时一部分打空。|
|94|[硬币袋](https://isaac.huijiwiki.com/wiki/C94)|约两房产一枚随机硬币|看剩余房间与最后一家商店间隔。|
|103|[普通感冒](https://isaac.huijiwiki.com/wiki/C103)|基础约 25% 毒泪，幸运 12 达到必发|目标提前死亡会浪费持续伤害。|
|129|[桶装猪油](https://isaac.huijiwiki.com/wiki/C129)|额外 2 个心之容器，移速 −0.2|评估额外血量与躲避失败的交换。|
|187|[嗝屁猫的毛球](https://isaac.huijiwiki.com/wiki/C187)|毛球随移动甩击，击杀后长大|改变补刀归属，还可当猫套进度。|
|212|[嗝屁猫的项圈](https://isaac.huijiwiki.com/wiki/C212)|死亡 50% 概率以半心复活|尾部风险很高，不能按稳定半条命理解。|
|285|[十面骰](https://isaac.huijiwiki.com/wiki/C285)|2 格，降低敌人层级|实际削减的威胁比省了多少生命重要。|
|391|[背叛](https://isaac.huijiwiki.com/wiki/C391)|敌弹可击中其他敌人并引发内讧|制造借位策略，单敌时可能无收益。|
|480|[堆肥](https://isaac.huijiwiki.com/wiki/C480)|掉落转成蓝虫，已有蓝虫翻倍|延后使用可能翻更多，眼前要先活下来。|
|486|[钝剃刀片](https://isaac.huijiwiki.com/wiki/C486)|模拟受伤触发，通常不扣血|用来测试哪些效果读取事件，哪些读取真实支付。|
|555|[金剃刀片](https://isaac.huijiwiki.com/wiki/C555)|先给 5 币，每次花 5 币换当前房间 +1.2 伤害|首次可立即演示，后续要花资源。|
|561|[杏仁奶](https://isaac.huijiwiki.com/wiki/C561)|4 倍频率，0.3 倍单发，轨迹扰动|全中理想 1.2 倍。轨迹影响远距离稳定性。|
|672|[一磅肉](https://isaac.huijiwiki.com/wiki/C672)|恶魔交易改花钱，商店道具改花容器|把两个经济系统互换，迫使玩家重排路线。|
|692|[血色羁绊](https://isaac.huijiwiki.com/wiki/C692)|恶魔房尖刺，5% 出恶魔道具，另有多档结果|看最差连续空奖能否承受。|

## Q0 · 4 件

|ID|道具|主要规则|策划观察点|
|---|---|---|---|
|9|[粪臭素](https://isaac.huijiwiki.com/wiki/C9)|敌方苍蝇友好化|依赖敌人种类，在没有苍蝇的房间不给通用输出。|
|74|[25美分](https://isaac.huijiwiki.com/wiki/C74)|一次给 25 币|商店之前和最后一战之前的价值完全不同。|
|148|[害虫横行](https://isaac.huijiwiki.com/wiki/C148)|受伤出 2–6 只蓝苍蝇|用受伤次数作上限，高手可能很少触发。|
|447|[流连豆](https://isaac.huijiwiki.com/wiki/C447)|连续射击约 7.5 秒才出毒云|短房间可能全程看不见。比较首次触发时间和房间中位时长。|
