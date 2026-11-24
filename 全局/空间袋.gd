# 空间袋系统（继承通用基类）
extends "res://全局/背包.gd"
# 背包按钮（空间袋特有）
var BB_btn: TextureRect
# 背包按钮图片
var BB_png0: Texture2D
var BB_png1: Texture2D
# 操作按钮图片
var cao_zuo_png0: Texture2D
var cao_zuo_png1: Texture2D
# 供奉按钮图片（破损朱雀圣像修复按钮）
var gong_feng_png0: Texture2D
var gong_feng_png1: Texture2D

# 初始化空间袋
func _ready() -> void:
	# 调用父类初始化
	super._ready()
	# 加载空间袋特有资源
	BB_png0 = load("res://全局/图片/空间袋0.png")
	BB_png1 = load("res://全局/图片/空间袋1.png")
	wen_ben_png = load("res://全局/图片/空间袋文本.png")
	# 空间袋操作按钮统一使用按钮0/按钮1（中心文字由Label补写）
	cao_zuo_png0 = load("res://全局/图片/按钮0.png")
	cao_zuo_png1 = load("res://全局/图片/按钮1.png")
	gong_feng_png0 = cao_zuo_png0
	gong_feng_png1 = cao_zuo_png1
	# 创建背包按钮（空间袋特有）
	BB_btn = TextureRect.new()
	BB_btn.texture = BB_png0
	BB_btn.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	BB_btn.size = Vector2(64, 64)
	BB_btn.z_index = 1000
	BB_btn.mouse_entered.connect(_on_btn_mouse_entered)
	BB_btn.mouse_exited.connect(_on_btn_mouse_exited)
	BB_btn.gui_input.connect(_on_btn_clicked)
	BB_btn.visible = false
	add_child(BB_btn)
	# 创建界面背景和文字（调用父类通用方法）
	Bg(wen_ben_png)

# 按钮鼠标悬停（空间袋特有）
func _on_btn_mouse_entered() -> void:
	BB_btn.texture = BB_png1

# 按钮鼠标移出
func _on_btn_mouse_exited() -> void:
	BB_btn.texture = BB_png0

# 按钮点击
func _on_btn_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		btn_BB()

# 打开/关闭背包
func btn_BB() -> void:
	BB_on = !BB_on
	BB_n.visible = BB_on
	if BB_on:
		BB_n_xy()
		S_upd()
		# 每次打开重置到第一页
		fan_ye.chong_zhi()
		# 只有主城模式才从存档读取物品，关卡模式由外部传入临时背包
		if is_zhu:
			wu_upd()
		else:
			# 关卡临时背包：用已有数据按重置后的页码重新显示
			xian_shi_wu_pin(wu_pin_ing)
	if not BB_on:
		GZ_ing = -1
		for ge in GZ:
			ge.texture = GZ_png1
		wu_pin_XX_0()
	get_tree().call_group("BB_3", "BB_4", BB_on)

# 刷新背包物品显示（从存档重新读取）
func wu_upd() -> void:
	# 获取存档节点
	var json = get_node("/root/游戏存档") if has_node("/root/游戏存档") else null
	if json == null:
		return
	# 读取存档数据
	var data = json.du_qu(json.id)
	# 槽位背包 + 通用背包中的时之蝉蜕（只读合并，不回写槽位）
	var wu_pin = data.get("背包", {})
	var he_bing = wu_pin.duplicate()
	var chan_n = json.get_chan_tui_chi_you()
	if chan_n > 0:
		he_bing["时之蝉蜕"] = chan_n
	# 显示物品
	xian_shi_wu_pin(he_bing)

# 刷新显示：槽位背包 + 通用背包中的时之蝉蜕（防止操作后通用物品从列表消失）
func _shua_xin_bao_he_bing(BB: Dictionary, json) -> void:
	var he_bing = BB.duplicate()
	var chan_n = json.get_chan_tui_chi_you()
	if chan_n > 0:
		he_bing["时之蝉蜕"] = chan_n
	wu_pin_ing = he_bing
	xian_shi_wu_pin(he_bing)

# 显示背包按钮
func BB_1() -> void:
	BB_btn.visible = true
	S_lbl.visible = true
	S.visible = true
	btn_xy()

# 隐藏背包按钮
func BB_0() -> void:
	BB_btn.visible = false
	S_lbl.visible = false
	S.visible = false
	BB_n.visible = false
	BB_on = false
	wu_pin_XX_0()

# 更新背包按钮位置
func btn_xy() -> void:
	var win_y = win_size.y
	BB_btn.position = Vector2(32,win_y-96)

# 在背包中显示物品（由翻页系统分页显示，每页49格）
func xian_shi_wu_pin(BB_ls: Dictionary) -> void:
	# 保存当前物品字典（用于点击时查找）
	wu_pin_ing = BB_ls
	# 先清理背包格子中之前显示的物品
	for ge in GZ:
		for child in ge.get_children():
			child.queue_free()
	# 统计可显示物品总数（统计顺序与显示顺序一致）
	var zong_shu = 0
	for wu_ming in 物品信息.wu_pin:
		if BB_ls.has(wu_ming):
			zong_shu += 1
	# 设置总数（物品变少导致当前页不存在时，翻页系统会自动删页并回到前一页）
	fan_ye.she_zhi(zong_shu)
	# 本页第一个物品的序号
	var qi = fan_ye.qi_shi()
	# 按物品列表顺序遍历
	var index = 0
	for wu_ming in 物品信息.wu_pin:
		# 如果临时背包中有该物品则显示
		if BB_ls.has(wu_ming):
			# 跳过本页之前的物品
			if index < qi:
				index += 1
				continue
			# 本页已满则停止显示
			if index >= qi + fan_ye.mei_ye:
				break
			var n = BB_ls[wu_ming]
			var ge = GZ[index - qi]
			# 如果物品有对应图片，则显示物品图片
			if 物品信息.wu_pin_png.has(wu_ming):
				var wu_pin_tu = TextureRect.new()
				wu_pin_tu.texture = load(物品信息.wu_pin_png[wu_ming])
				wu_pin_tu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				wu_pin_tu.size = Vector2(50, 50)
				# 计算居中偏移量
				var offset = (GZ_size - 50) / 2.0
				wu_pin_tu.position = Vector2(offset, offset)
				ge.add_child(wu_pin_tu)
			# 如果物品数量大于1，则在格子右下角显示数量标签
			if n > 1:
				# 创建数量标签
				var wu_n = Label.new()
				# 设置显示数量（转为整型避免显示小数点）
				wu_n.text = str(int(n))
				# 设置文字颜色为黑色
				wu_n.add_theme_color_override("font_color", Color.BLACK)
				# 先添加到格子，以便计算实际大小
				ge.add_child(wu_n)
				# 根据文字大小计算位置，让右下角对齐格子右下角
				var wu_n_size = wu_n.get_minimum_size()
				wu_n.position = Vector2(GZ_size-wu_n_size.x-6,GZ_size-wu_n_size.y-2)
			index += 1

# 翻页后重新显示当前页物品
func shua_xin_wu_pin() -> void:
	xian_shi_wu_pin(wu_pin_ing)

# 根据格子索引获取物品名称（重写父类，按当前页偏移查找）
func get_wu_ming(idx: int) -> String:
	# 使用保存的物品字典，按显示顺序查找
	var index = 0
	var qi = fan_ye.qi_shi()
	for wu_ming in 物品信息.wu_pin:
		if wu_pin_ing.has(wu_ming):
			if index == qi + idx:
				return wu_ming
			index += 1
	return ""

# 获取售价字段名称（空间袋使用背包售价）
func get_shou_jia_zi_duan() -> String:
	return "背包售价"
# 获取出售按钮图片
func get_cao_zuo_png0() -> Texture2D:
	return cao_zuo_png0
func get_cao_zuo_png1() -> Texture2D:
	return cao_zuo_png1
# 是否显示操作按钮（主城场景显示；时之蝉蜕显示拆解，圣像类显示供奉，其余可出售物品显示出售）
func yao_xian_shi_cao_zuo_btn(wu_ming: String) -> bool:
	if not is_zhu:
		return false
	if wu_ming == "时之蝉蜕":
		return true
	return 物品信息.shi_fou_ke_chu_shou(wu_ming) or _shi_sheng_xiang(wu_ming)

# 是否圣像类物品（朱雀/青龙及其破损，显示供奉按钮）
func _shi_sheng_xiang(wu_ming: String) -> bool:
	return wu_ming in ["朱雀圣像", "破损朱雀圣像", "青龙圣像", "破损青龙圣像"]

# 创建操作按钮（朱雀圣像显示供奉增殖按钮，破损朱雀圣像显示供奉修复按钮，其他物品沿用出售按钮）
func create_cao_zuo_buttons() -> void:
	var wu_ming = get_wu_ming(GZ_ing)
	# 时之蝉蜕：单枚拆解按钮（不可出售）
	if wu_ming == "时之蝉蜕":
		var chai = TextureRect.new()
		chai.texture = cao_zuo_png0
		chai.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		chai.size = Vector2(64, 64)
		chai.position = Vector2(96, 192)
		chai.mouse_entered.connect(func(): if chai != null: chai.texture = cao_zuo_png1)
		chai.mouse_exited.connect(func(): if chai != null: chai.texture = cao_zuo_png0)
		chai.gui_input.connect(func(event): cao_zuo_3(event, -3))
		wu_pin_kuai.add_child(chai)
		cao_zuo_btn1 = chai
		chuang_jian_zhong_xin_wen_ben(chai, tr("拆解"), 提示弹幕.get_kai_ti_font())
		return
	# 当前选中物品不是朱雀圣像或破损朱雀圣像时，沿用父类出售按钮
	if not _shi_sheng_xiang(wu_ming):
		super.create_cao_zuo_buttons()
		return
	# 创建供奉按钮（位置沿用原第一个出售按钮位置）
	var btn = TextureRect.new()
	btn.texture = gong_feng_png0
	btn.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	btn.size = Vector2(64, 64)
	btn.position = Vector2(96, 192)
	btn.mouse_entered.connect(func(): if btn != null: btn.texture = gong_feng_png1)
	btn.mouse_exited.connect(func(): if btn != null: btn.texture = gong_feng_png0)
	btn.gui_input.connect(func(event): cao_zuo_3(event, -2))
	wu_pin_kuai.add_child(btn)
	cao_zuo_btn1 = btn
	chuang_jian_zhong_xin_wen_ben(btn, tr("供奉"), 提示弹幕.get_kai_ti_font())
	# 按钮旁显示消耗材料
	var font_file = 提示弹幕.get_kai_ti_font()
	var lbl = Label.new()
	lbl.text = tr("金条×1")
	lbl.add_theme_color_override("font_color", Color.BLACK)
	lbl.add_theme_font_size_override("font_size", 24)
	if font_file != null:
		lbl.add_theme_font_override("font", font_file)
	lbl.position = Vector2(160, 212)
	wu_pin_kuai.add_child(lbl)

# 获取出售按钮文本（重写基类）
func get_cao_zuo_texts() -> Array:
	return [tr(" 一件"), "  10%", tr(" 全部")]

# 出售按钮中心文本（新素材图中心无字）
func get_cao_zuo_action_text() -> String:
	return tr("出售")

# 获取出售按钮amount参数（重写基类：1=一件，0=10%，-1=全部）
func get_cao_zuo_amounts() -> Array:
	return [1, 0, -1]

# 操作按钮点击处理
# amount 为操作模式：1=出售一件，0=出售当前数量10%向上取整，-1=出售全部，-2=供奉（朱雀圣像增殖/破损圣像修复）
func cao_zuo_3(event: InputEvent, amount: int) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return
	# 拆解：消耗1个通用时之蝉蜕，当前槽位获得36个黄金沙漏
	if amount == -3:
		chai_jie_chan_tui()
		return
	# 供奉：朱雀圣像增殖或破损朱雀圣像修复
	if amount == -2:
		gong_feng()
		return
	# 获取当前选中物品名称
	var wu_ming = get_wu_ming(GZ_ing)
	if wu_ming == "":
		return
	# 获取物品数量
	var shu_liang = wu_pin_ing.get(wu_ming, 0)
	if shu_liang <= 0:
		提示弹幕.wen_ben("出BUG了，快去找虹！", 0)
		return
	# 根据出售模式计算实际出售数量
	var actual: int
	match amount:
		1:
			actual = 1
		0:  # 10%向上取整
			actual = int(ceil(shu_liang * 0.1))
		-1:  # 全部
			actual = shu_liang
		_:
			actual = amount
	actual = min(actual, shu_liang)
	if actual <= 0:
		提示弹幕.wen_ben("出BUG了，快去找虹！", 0)
		return
	# 获取物品售价
	var XX = 物品信息.get_XX(wu_ming)
	var shou_jia = XX.get("背包售价", 0)
	# 获取存档节点
	var json = get_node("/root/游戏存档") if has_node("/root/游戏存档") else null
	if json == null:
		return
	# 读取当前存档数据
	var data = json.du_qu(json.id)
	var BB = data.get("背包", {})
	var S_1 = int(data.get("银币", 0))
	# 执行批量出售
	chu_shou_batch(wu_ming, shu_liang, shou_jia, BB, S_1, json, actual)

# 拆解：消耗1个通用时之蝉蜕，当前槽位获得36个黄金沙漏
func chai_jie_chan_tui() -> void:
	var json = get_node("/root/游戏存档") if has_node("/root/游戏存档") else null
	if json == null:
		return
	# 先扣通用存档中的时之蝉蜕
	if not json.chan_tui_chai_jie():
		提示弹幕.wen_ben(tr("时之蝉蜕不足！"), 0)
		return
	# 再写当前槽位背包的黄金沙漏
	var data = json.du_qu(json.id)
	var BB = data.get("背包", {})
	BB["黄金沙漏"] = int(BB.get("黄金沙漏", 0)) + 36
	data["背包"] = BB
	if not json.bao_cun(json.id, data):
		# 槽位写入失败：把扣掉的蝉蜕补回通用存档
		json.chan_tui_hui_bu()
		提示弹幕.wen_ben(tr("拆解失败，请重试"), 0)
		return
	# 刷新背包显示（会重新读取通用存档并合并蝉蜕）
	wu_upd()
	if json.get_chan_tui_chi_you() > 0:
		if GZ_ing >= 0 and GZ_ing < GZ.size():
			GZ[GZ_ing].texture = GZ_png2
	else:
		GZ_ing = -1
		for ge in GZ:
			ge.texture = GZ_png1
		wu_pin_XX_0()
	提示弹幕.wen_ben(tr("拆解【时之蝉蜕】×1，获得【黄金沙漏】×36"), 0)

# 供奉：圣像增殖 / 破损圣像修复（朱雀、青龙同一套规则）
func gong_feng() -> void:
	var wu_ming = get_wu_ming(GZ_ing)
	if wu_ming == "朱雀圣像" or wu_ming == "青龙圣像":
		gong_feng_zeng_zhi()
	elif wu_ming == "破损朱雀圣像" or wu_ming == "破损青龙圣像":
		gong_feng_xiu_fu()

# 圣像数量上限（等于英雄等级，等级缺失或非法时按1）
func get_zhu_que_max(data = null) -> int:
	var d: Dictionary = data if data != null else {}
	if d.is_empty():
		var json = get_node("/root/游戏存档") if has_node("/root/游戏存档") else null
		if json == null:
			return 1
		d = json.du_qu(json.id)
	return int(max(int(d.get("等级", 1)), 1))

# 上限提示文案（朱雀/青龙各一条）
func _shang_xian_wen_an(wu_ming: String) -> String:
	if wu_ming == "青龙圣像":
		return tr("青龙圣像已达上限（英雄等级%d）！")
	return tr("朱雀圣像已达上限（英雄等级%d）！")

# 供奉成功文案（朱雀/青龙各一条）
func _gong_feng_wen_an(wu_ming: String) -> String:
	if wu_ming == "青龙圣像":
		return tr("供奉成功，获得1个【青龙圣像】！")
	return tr("供奉成功，获得1个【朱雀圣像】！")

# 修复成功文案（朱雀/青龙各一条）
func _xiu_fu_wen_an(zheng_ming: String) -> String:
	if zheng_ming == "青龙圣像":
		return tr("供奉成功，【破损青龙圣像】修复为【青龙圣像】！")
	return tr("供奉成功，【破损朱雀圣像】修复为【朱雀圣像】！")

# 供奉增殖：消耗1个金条，当前圣像数量+1，数量上限为英雄等级
func gong_feng_zeng_zhi() -> void:
	# 当前选中物品必须是朱雀圣像或青龙圣像
	var wu_ming = get_wu_ming(GZ_ing)
	if wu_ming != "朱雀圣像" and wu_ming != "青龙圣像":
		return
	# 获取存档节点
	var json = get_node("/root/游戏存档") if has_node("/root/游戏存档") else null
	if json == null:
		return
	# 读取当前存档数据
	var data = json.du_qu(json.id)
	var BB = data.get("背包", {})
	# 当前数量与上限（上限=英雄等级）
	var sheng_n = int(BB.get(wu_ming, 0))
	var max_n = get_zhu_que_max(data)
	# 已达上限：不消耗金条
	if sheng_n >= max_n:
		提示弹幕.wen_ben(_shang_xian_wen_an(wu_ming) % max_n, 0)
		return
	# 校验金条数量，不足则供奉失败
	var jin_n = int(BB.get("金条", 0))
	if jin_n <= 0:
		提示弹幕.wen_ben("金条不足，供奉失败！", 0)
		return
	# 消耗1个金条
	BB["金条"] = jin_n - 1
	if int(BB["金条"]) <= 0:
		BB.erase("金条")
	# 增加1个圣像
	BB[wu_ming] = sheng_n + 1
	# 保存存档
	data["背包"] = BB
	json.bao_cun(json.id, data)
	# 刷新背包显示（合并通用背包，避免时之蝉蜕消失）
	_shua_xin_bao_he_bing(BB, json)
	# 显示成功弹幕
	提示弹幕.wen_ben(_gong_feng_wen_an(wu_ming), 0)

# 供奉修复：消耗1个金条，将1个破损圣像修复为1个圣像
func gong_feng_xiu_fu() -> void:
	# 当前选中物品必须是破损朱雀圣像或破损青龙圣像
	var wu_ming = get_wu_ming(GZ_ing)
	var po_ming = ""
	var zheng_ming = ""
	if wu_ming == "破损朱雀圣像":
		po_ming = "破损朱雀圣像"
		zheng_ming = "朱雀圣像"
	elif wu_ming == "破损青龙圣像":
		po_ming = "破损青龙圣像"
		zheng_ming = "青龙圣像"
	else:
		return
	# 获取存档节点
	var json = get_node("/root/游戏存档") if has_node("/root/游戏存档") else null
	if json == null:
		return
	# 读取当前存档数据
	var data = json.du_qu(json.id)
	var BB = data.get("背包", {})
	# 校验破损圣像数量
	var po_n = int(BB.get(po_ming, 0))
	if po_n <= 0:
		提示弹幕.wen_ben("出BUG了，快去找虹！", 0)
		return
	# 校验金条数量，不足则修复失败
	var jin_n = int(BB.get("金条", 0))
	if jin_n <= 0:
		提示弹幕.wen_ben("金条不足，供奉失败！", 0)
		return
	# 消耗1个金条
	BB["金条"] = jin_n - 1
	if int(BB["金条"]) <= 0:
		BB.erase("金条")
	# 消耗1个破损圣像
	BB[po_ming] = po_n - 1
	if int(BB[po_ming]) <= 0:
		BB.erase(po_ming)
	# 增加1个圣像
	BB[zheng_ming] = int(BB.get(zheng_ming, 0)) + 1
	# 保存存档
	data["背包"] = BB
	json.bao_cun(json.id, data)
	# 刷新背包显示（合并通用背包，避免时之蝉蜕消失）
	_shua_xin_bao_he_bing(BB, json)
	# 显示成功弹幕
	提示弹幕.wen_ben(_xiu_fu_wen_an(zheng_ming), 0)
	# 破损圣像已用完时关闭信息面板
	if not BB.has(po_ming):
		GZ_ing = -1
		for ge in GZ:
			ge.texture = GZ_png1
		wu_pin_XX_0()

# 批量出售物品
func chu_shou_batch(wu_ming: String, shu_liang: int, shou_jia: int, BB: Dictionary, S_1: int, json, amount: int) -> void:
	# 计算实际出售数量
	var actual_amount = min(amount, shu_liang)
	if actual_amount <= 0:
		提示弹幕.wen_ben("出BUG了，快去找虹！", 0)
		return
	# 减少物品数量
	BB[wu_ming] = shu_liang - actual_amount
	# 如果数量为0或负数，从背包中删除该物品
	if BB[wu_ming] <= 0:
		BB.erase(wu_ming)
	# 增加银币
	var total_earn = shou_jia * actual_amount
	S_1 += total_earn
	# 更新存档数据
	var data = json.du_qu(json.id)
	data["背包"] = BB
	data["银币"] = S_1
	json.bao_cun(json.id, data)
	# 更新显示（合并通用背包，避免时之蝉蜕消失）
	_shua_xin_bao_he_bing(BB, json)
	S_upd()
	# 显示弹幕提示
	提示弹幕.wen_ben(tr("出售%sx%d，获得%d银币！") % [tr(wu_ming), actual_amount, total_earn], 0)
	# 如果物品已售完，关闭信息面板
	if not BB.has(wu_ming):
		GZ_ing = -1
		for ge in GZ:
			ge.texture = GZ_png1
		wu_pin_XX_0()
