extends Node2D
# 攻击触发信号
signal attack_xin_hao
# 人物基类
# 攻击次数（每轮攻击动画触发的伤害次数）
var attack_n: int = 1
# 动画精灵节点引用
@onready var s: AnimatedSprite2D = $AnimatedSprite2D
# 是否处于待机状态
var idle: bool = true
# 是否处于战斗模式
var zhan_dou: bool = false
# 是否处于攻击动画
var attack: bool = false
# 当前timer的ID
var id: int = 0
# 结束
var end: bool = false

# 获取当前基础帧率对应的动画播放速度（实际帧率=基础帧率×倍率，倍率目前为1）
func dong_hua_su_du() -> float:
	var json = get_node_or_null("/root/游戏存档")
	if json != null:
		return json.get_dong_hua_su_du()
	# 存档节点尚未创建时按默认24帧率返回（资源原始帧率60）
	return 0.4

# 属性加成
# 装备属性加成
var shp_add_0: int = 0
var ll_add_0: int = 0
var fy_add_0: int = 0
var ct_add_0: int = 0
# 额外属性加成
var shp_add_1: int = 0
var hp_add_1: int = 0
var ll_add_1: int = 0
var fy_add_1: int = 0
var ct_add_1: int = 0
# 玄武盾符启用中的临时防御加成（取消启用/数量用完时清零）
var fy_add_2: int = 0

# 节点就绪时调用
func _ready() -> void:
	scale = Vector2(-1, 1)
	s.animation_finished.connect(attack_end)
	play_idle()

# 伤害系数：默认按攻击次数均分每段伤害（爱丽丝1段×1、玄戈2段×0.5），特殊英雄重写（秤干戚重击×2.5/轻击×0.625）
func shang_hai_xi_shu() -> float:
	return 1.0 / attack_n

# 计算属性最终值（基础属性 + 装备加成 + 战斗临时加成）
# 生命上限/力量/防御/穿透最终值最低为1（如扣属性装备导致≤1时按1计算）；当前生命hp不受此限
func shu_xing_upd(jc: int, type: String = "ll") -> int:
	match type:
		"shp":
			return max(1, jc + shp_add_0 + shp_add_1)
		"hp":
			return jc + shp_add_0 + hp_add_1
		"ll":
			return max(1, jc + ll_add_0 + ll_add_1)
		"fy":
			return max(1, jc + fy_add_0 + fy_add_1 + fy_add_2)
		"ct":
			return max(1, jc + ct_add_0 + ct_add_1)
		_:
			return jc

# 播放待机动画
func play_idle(jin: bool = false) -> void:
	if jin:
		if not zhan_dou:
			return
		end = true
		return
	zhan_dou = false
	end = true
	zhan_dou = false
	end = false
	attack = false
	id += 1  # 使之前的timer失效
	if s.sprite_frames and s.sprite_frames.has_animation("idle"):
		s.play("idle")
		s.speed_scale = dong_hua_su_du()
		idle = true

# 播放战斗动画
func play_zhan_dou() -> void:
	zhan_dou = true
	if s.sprite_frames and s.sprite_frames.has_animation("idle"):
		s.play("idle")
		s.speed_scale = dong_hua_su_du()
		idle = true

# 切换到战斗模式
func zhan_dou_ing() -> void:
	if zhan_dou:
		return
	zhan_dou = true
	if s.sprite_frames and s.sprite_frames.has_animation("idle"):
		s.play("idle")
		idle = true

# 播放攻击动画
func play_attack(jin: bool = false) -> bool:
	if zhan_dou and not jin:
		pass
	elif not idle:
		return false
	if jin and zhan_dou:
		return false
	id += 1
	if s.sprite_frames and s.sprite_frames.has_animation("attack"):
		zhan_dou = true
		if s.animation == "attack" and s.is_playing():
			日志.打印("%s 攻击动画第%d/%d帧被打断重播" % [name, s.frame + 1, s.sprite_frames.get_frame_count("attack")])
		s.stop()
		s.frame = 0
		s.play("attack")
		s.speed_scale = dong_hua_su_du()
		idle = false
		attack = true
		che_tui()
		attack_xin_hao.emit()
		return true
	return false

# 继续战斗
func attack_end() -> void:
	if s.animation == "attack":
		if attack:
			play_zhan_dou()
		else:
			play_idle()

# 撤退：攻击动画结束 1 秒后继续下一轮（时停期间不计时）
func che_tui() -> void:
	var current_id: int = id
	await _shi_ting_deng_dai_1miao()
	if current_id != id:
		return
	if end:
		end = false
		attack = false
		play_idle()
	elif attack:
		play_attack()

# 等待 1 秒；按有效战斗时钟目标时刻结算（帧粒度不累积，时停期间目标时刻真实冻结）
func _shi_ting_deng_dai_1miao() -> void:
	var jie_shu: int = 关卡基类.you_xiao_msec() + 1000
	while is_inside_tree():
		if 关卡基类.you_xiao_msec() >= jie_shu:
			return
		await get_tree().create_timer(0.02).timeout
		if not is_inside_tree():
			return
