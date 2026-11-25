class_name 火鸡雕像 extends "res://角色/怪物基类.gd"

const LV: int = 1
const HP: int = 1000
const LL: int = 1
const FY: int = 1000
const CT: int = 1

# 撞击攻击动画：去程4 + 停顿2 + 返程4 = 10帧，每帧3像素（单程12本地像素）
const ZJG_QU: int = 4
const ZJG_TING: int = 2
const ZJG_FAN: int = 4
const ZJG_PIAN_YI: float = 3.0
const ZJG_ZONG: int = ZJG_QU + ZJG_TING + ZJG_FAN

# 逐帧动画状态（由 _process 驱动，不按秒 await）
var _dong: bool = false
var _zhen: int = 0
var _lei_ji: float = 0.0
var _fang_xiang: float = 1.0

func _ready() -> void:
	# 静止无动画：不连接基类 animation_finished、不播放待机
	pass

func play_idle(_jin: bool = false) -> void:
	pass

func play_zhan_dou() -> void:
	pass

func zhan_dou_ing() -> void:
	pass

# 攻击：不再自行循环；撞击动画由战斗轮（gong_ji_hou，每次伤害结算）触发，保证每轮一次
func play_attack(_jin: bool = false) -> bool:
	return true

# 逐帧驱动：每渲染帧累积 delta，每达到 1/实际帧率 秒推进一动画帧（速度=基础帧率，与其他动画一致）
func _process(delta: float) -> void:
	if not _dong:
		return
	var mei_zhen: float = 1.0 / (60.0 * dong_hua_su_du())
	_lei_ji += delta
	while _lei_ji >= mei_zhen:
		_lei_ji -= mei_zhen
		_tui_jin()
		if not _dong:
			return

# 推进一动画帧：1~4 去程、5~6 停顿、7~10 返程，末帧归位
func _tui_jin() -> void:
	_zhen += 1
	if _zhen <= ZJG_QU:
		s.position.x += ZJG_PIAN_YI * _fang_xiang
	elif _zhen <= ZJG_QU + ZJG_TING:
		pass  # 最远点停顿
	elif _zhen <= ZJG_ZONG:
		s.position.x -= ZJG_PIAN_YI * _fang_xiang
	if _zhen >= ZJG_ZONG:
		_dong = false
		_zhen = 0
		s.position = Vector2.ZERO

# 触发一次撞击动画：flip_h=false 朝左、true 朝右
func _bo_fang() -> void:
	_dong = true
	_zhen = 0
	_lei_ji = 0.0
	_fang_xiang = 1.0 if s.flip_h else -1.0
	s.position = Vector2.ZERO

# 每次攻击伤害结算后：力量、穿透各 +英雄等级（无上限，走属性模块「疯狂」来源）
func gong_ji_hou(guan_qia: Node, x: int, y: int) -> void:
	var cells = guan_qia.shu_xing.qu_cells(x, y, false)
	var jia = cells[0].get("jia_cheng", {})
	var fk = jia.get("疯狂", {})
	var nc_ll = fk.get("ll", 0) + guan_qia.helo_lv
	var nc_ct = fk.get("ct", 0) + guan_qia.helo_lv
	guan_qia.shu_xing.she_zhi(cells, "疯狂", {"ll": nc_ll, "ct": nc_ct})

# 回合开始触发撞击动画（战斗系统 zhan_dou_hui 每轮调用，与英雄攻击同时开始）
func gong_ji_qi_dong() -> void:
	_bo_fang()

func attack_end() -> void:
	pass

func che_tui() -> void:
	pass
