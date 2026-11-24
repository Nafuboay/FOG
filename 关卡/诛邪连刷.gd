class_name 诛邪连刷
# 【诛邪连刷】诛邪自动连刷：跨场景状态 + 诛邪界面控件与循环编排
# static 变量随脚本常驻（重新载入场景不丢失、退出游戏后归零）；控件编排持有关卡与关卡UI引用
extends RefCounted

# —— 跨场景连刷状态 ——
# 连刷是否开启
static var 开启中: bool = false
# 本次连刷已完成的局数（胜利并重新开始才+1，失败不计）
static var 已连刷轮数: int = 0
# 本次连刷开启时刻（单调时钟毫秒，用于计算累计用时）
static var 开始时刻: int = 0
# 本次连刷累计获得的掉落物折算银币（按背包售价换算，仅用于固定提示展示）
static var 银币折算累计: int = 0
# 已登记的停止请求（最多一个，本轮战斗结束后生效）
static var 待停止: bool = false

# —— 诛邪界面控件编排 ——
# 关卡节点引用（网格/怪物坐标/战斗系统/PC输入/重载）
var guan_qia: Node
# 关卡UI引用（胜利界面与「下一关」回调）
var guan_ui: Node
# 连刷按钮（「自动/停止」两态）
var btn: Button = null
# 固定提示双层外层
var lbl: Label = null
# 固定提示双层内层
var lbl_zi: Label = null

# 开启连刷（局数与累计从零重新计数）
static func 开始() -> void:
	开启中 = true
	已连刷轮数 = 0
	开始时刻 = Time.get_ticks_msec()
	银币折算累计 = 0
	待停止 = false

# 登记停止请求（只保留一个）
static func 请求停止() -> void:
	if 开启中 and not 待停止:
		待停止 = true

# 清空连刷状态（手动重新挑战、返回主城、离开关卡时调用）
static func 清空() -> void:
	开启中 = false
	已连刷轮数 = 0
	开始时刻 = 0
	银币折算累计 = 0
	待停止 = false

# 掉落物折算银币：按物品的背包售价换算（不可出售等无背包售价的物品计 0）
static func 折算(diao_luo: Dictionary) -> int:
	var zong: int = 0
	for wu_ming in diao_luo:
		var XX = 物品信息.wu_pin_XX.get(wu_ming)
		if XX == null:
			continue
		zong += int(XX.get("背包售价", 0)) * int(diao_luo[wu_ming])
	return zong

# 初始化：持有关卡与关卡UI引用
func _init(gq: Node, ui: Node) -> void:
	guan_qia = gq
	guan_ui = ui

# 创建连刷按钮与固定提示（仅诛邪模式调用）
func C_an_niu() -> void:
	btn = Button.new()
	btn.custom_minimum_size = Vector2(50, 50)
	btn.size = Vector2(50, 50)
	btn.position = Vector2(400, 5)
	btn.z_index = 1000
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", 提示弹幕.get_kai_ti_font())
	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", Color.BLACK)
	btn.add_theme_color_override("font_hover_color", Color.BLACK)
	btn.add_theme_color_override("font_pressed_color", Color.BLACK)
	var an_niu_0 = StyleBoxTexture.new()
	an_niu_0.texture = load("res://全局/图片/按钮0.png")
	var an_niu_1 = StyleBoxTexture.new()
	an_niu_1.texture = load("res://全局/图片/按钮1.png")
	btn.add_theme_stylebox_override("normal", an_niu_0)
	btn.add_theme_stylebox_override("hover", an_niu_1)
	btn.add_theme_stylebox_override("pressed", an_niu_1)
	btn.pressed.connect(on_dian_ji)
	guan_qia.add_child(btn)
	# 固定提示：复用提示弹幕的小文本双层描边样式（常驻显示，每刷一局更新一次）
	lbl = _zhi_zuo_label(提示弹幕.WAI_HUAN_YAN_SE, 提示弹幕.WAI_HUAN_YAN_SE, 2)
	lbl.position = Vector2(400, 60)
	lbl.z_index = 1000
	lbl_zi = _zhi_zuo_label(提示弹幕.ZI_XIN_YAN_SE, 提示弹幕.NEI_HUAN_YAN_SE, 1)
	lbl.add_child(lbl_zi)
	lbl_zi.position = Vector2(1, 1)
	guan_qia.add_child(lbl)
	upd()

# 创建一层固定提示文字（与提示弹幕的小文本样式一致：16号字、字色与描边宽度照抄既有常量）
func _zhi_zuo_label(zi_se: Color, bian_se: Color, bian_kuan: int) -> Label:
	var label = Label.new()
	label.add_theme_font_size_override("font_size", 16)
	var font_file = 提示弹幕.get_kai_ti_font()
	if font_file != null:
		label.add_theme_font_override("font", font_file)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", zi_se)
	label.add_theme_color_override("font_outline_color", bian_se)
	label.add_theme_constant_override("outline_size", bian_kuan)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

# 刷新连刷按钮形态与固定提示（提示只在开启与每刷完一局时更新，停止后直接消失）
func upd() -> void:
	if btn == null:
		return
	btn.text = tr("停止") if 开启中 else tr("自动")
	lbl.visible = 开启中
	lbl_zi.visible = 开启中
	if not 开启中:
		return
	# 局数：每轮胜利并重新开始 +1；用时：原始毫秒浮点参与计算，显示时才去尾取整秒
	var ju: int = 已连刷轮数
	var hao_miao: float = float(Time.get_ticks_msec() - 开始时刻)
	var yong_shi: int = int(hao_miao / 1000.0)
	var miao_per_ju: float = 0.0 if ju == 0 else hao_miao / 1000.0 / float(ju)
	# 银币/秒：折算累计除以原始用时，四舍五入取整；用时为 0 时显示 0
	var yin_bi: int = 银币折算累计
	var su_lv: int = 0 if hao_miao <= 0.0 else int(round(yin_bi / (hao_miao / 1000.0)))
	var wen: String = tr("已刷%d局，用时%d秒，%.2f秒/局") % [ju, yong_shi, miao_per_ju]
	wen += "\n" + tr("获得售价%d银币的物品，%d银币/秒") % [yin_bi, su_lv]
	lbl.text = wen
	lbl_zi.text = wen

# 连刷按钮点击事件：未开启则开启并立即开战；已开启则登记停止请求
func on_dian_ji() -> void:
	if 开启中:
		请求停止()
		return
	if guan_qia.guai_wu_xy.is_empty():
		提示弹幕.wen_ben(tr("本关暂无可用目标"), 0)
		return
	开始()
	upd()
	kai_zhan()

# 发起本轮交战（与手动点击怪物格等效：人物移动、朝向、血条、面板一致；战斗中开启则等待当前战斗结束）
func kai_zhan() -> void:
	if guan_qia.zhan_dou == null or guan_qia.zhan_dou.zhan_dou_ing:
		return
	var pc_input = guan_qia.get_node_or_null("PC输入")
	if pc_input == null:
		return
	var xy = guan_qia.guai_wu_xy[0]
	pc_input.LMB_1(int(xy.x), int(xy.y))
	await guan_qia.get_tree().process_frame
	if not guan_qia.is_inside_tree():
		return
	# 一帧后仍未进入战斗（怪物格被标记/怪物失效）：停止连刷
	if 开启中 and not 待停止 and not guan_qia.zhan_dou.zhan_dou_ing:
		ting_zhi("无目标")

# 连刷自动重进：刷新按钮后立即发起下一轮交战
func zi_dong() -> void:
	upd()
	kai_zhan.call_deferred()

# 停止连刷并复位按钮（原因：玩家/失败/存档失败/无目标）
func ting_zhi(原因: String) -> void:
	开启中 = false
	待停止 = false
	upd()
	match 原因:
		"失败":
			提示弹幕.wen_ben(tr("战斗失败，连刷已停止"), 0)
		"存档失败":
			提示弹幕.wen_ben(tr("掉落保存失败，连刷已停止"), 0)
		"无目标":
			提示弹幕.wen_ben(tr("本关暂无可用目标"), 0)
		_:
			提示弹幕.wen_ben(tr("已停止连刷"), 0)

# 胜利结算连刷分支：接管返回 true（含待停止/落盘失败/正常续刷三种处理）
# luo_pan: 本次胜利掉落是否落盘成功
func sheng_li(luo_pan: bool) -> bool:
	if not 开启中:
		return false
	if 待停止:
		# 停止请求在本轮战斗结束后生效：本轮掉落已落盘，按非连刷结局显示胜利界面
		ting_zhi("玩家")
		guan_ui._C_sheng_li_jie_mian(guan_ui.on_zx_xia_yi_ji, true)
		return true
	if not luo_pan:
		# 落盘失败禁止重开：停止连刷并保留胜利界面
		ting_zhi("存档失败")
		guan_ui._C_sheng_li_jie_mian(guan_ui.on_zx_xia_yi_ji, true)
		return true
	# 落盘完成后局数+1、按背包售价折算本轮掉落，刷新固定提示
	已连刷轮数 += 1
	银币折算累计 += 折算(guan_qia.BB_ls)
	upd()
	# 延后到胜利收尾（结束战斗/英雄移位）完成后再原地重置并进入下一局
	xia_yi_ju.call_deferred()
	return true

# 原地重置并进入下一局（不重载场景，画面连续）
func xia_yi_ju() -> void:
	if not guan_qia.is_inside_tree():
		return
	guan_qia._zhu_xie_lian_shua_chong_zhi()
	kai_zhan()