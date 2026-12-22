# 数据流 · 旧版关键样本

配置读取 → Sea 状态 → 输入选择目标 → drift 推进 haul 与 bite_hold → 手动或超时进入 land_fish → 先检查 diving、目标索引和最低进度 → 倒影、打捞或普通结算 → 环境、鱼获和反馈。普通结算中的 first、overflow、perfect 不是同一条件。测试需覆盖特殊分支提前返回。

默认文件 user://voyage.cfg。designer.gd 使用 designer-transient.cfg 和按槽编号配置。新增持久字段须写所属数据、默认值、旧版缺失处理、版本迁移、失败保护和回退验证。迁移只在副本试，不用正式档做回归。
