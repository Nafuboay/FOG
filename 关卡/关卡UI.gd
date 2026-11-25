class_name 关卡UI extends Node
# 道具使用处理器脚本
const 道具使用_SCRIPT = preload("res://关卡/道具使用.gd")
# 父节点引用（关卡节点）
var guan_qia: Node
# 道具使用处理器
var dao_ju_yong
# 撤退按钮
var che_tui: TextureRect
# 撤退图片引用
var che_tui_1: Texture2D
var che_tui_2: Texture2D
# 背包引用
var BB: Control = null
# 音量调节引用
var YL: Control = null
# 道具容器
var dao_ju: Control = null
# 道具格子背景（与背包空间格子同款）
var dao_ju_ge_png: Texture2D = null
# 恢复符启用中
var hui_fu_ing: TextureRect = null
# 玄武盾符启用中
var xuan_wu_ing: TextureRect = null
# 人物按钮
var helo_btn: TextureRect = null
var png1: Texture2D = null  # 人物按钮图片
# 怪物按钮
var guai_wu_btn: TextureRect = null
var png2: Texture2D = null  # 怪物按钮图片
# 诛邪连刷（仅诛邪模式创建；状态与控件编排都在 诛邪连刷.gd）
var lian_shua = null

# 获取父节点
func _ready() -> void:
	var parent = get_parent()
	# 父节点不是关卡基类时向上查找（兼容诛邪等子类场景）
	if not (parent is 关卡基类):
		parent = parent.get_parent()
	guan_qia = parent
	# 创建道具使用处理器
	dao_ju_yong = 道具使用_SCRIPT.new(guan_qia, guan_qia.zhan_dou)
	# 实例化背包系统
	BB = load("res://全局/空间袋.gd").new()
	BB.name = "背包"
	guan_qia.add_child(BB)
	# 实例化音量调节系统
	YL = load("res://音乐/音量调节.gd").new()
	YL.name = "音量调节"
	guan_qia.add_child(YL)
	# 创建道具容器
	C_dao_ju()
	# 将当前节点添加到背包状态监听组
	add_to_group("BB_3")

# 背包状态改变处理函数
func BB_4(BB_on: bool) -> void:
	if BB_on:
		# 背包打开时：隐藏人物面板（左侧），删除怪物面板（右侧）
		# 隐藏人物面板
		if guan_qia.look_helo != null:
			guan_qia.look_helo.visible = false
		if guan_qia.kuai_1 != null:
			guan_qia.kuai_1.visible = false
		# 删除怪物面板
		if guan_qia.look_guai_wu != null:
			guan_qia.look_guai_wu.queue_free()
			guan_qia.look_guai_wu = null
		if guan_qia.kuai_2 != null:
			guan_qia.kuai_2.queue_free()
			guan_qia.kuai_2 = null
		guan_qia.guai_wu_x_ing = -1
		guan_qia.guai_wu_y_ing = -1

# 创建怪物数量文本
func C_guai_wu_lbl() -> void:
	# 加载签名框背景图片
	var kuang = load("res://关卡/信息/签名框.png")
	# 创建背景TextureRect
	var png = TextureRect.new()
	png.texture = kuang
	png.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	png.size = Vector2(166,32)
	png.position = Vector2(278.5,16)
	png.z_index = 1000
	# 创建Label对象
	guan_qia.guai_wu_lbl = Label.new()
	guan_qia.guai_wu_lbl.size = Vector2(166, 32)
	# 设置文本内容
	guan_qia.guai_wu_lbl.text = tr("怪物数量：%d/%d") % [guan_qia.guai_wu_xian, guan_qia.guai_wu_zong]
	# 设置文字颜色为纯黑色
	guan_qia.guai_wu_lbl.add_theme_color_override("font_color", Color.BLACK)
	# 文本层级
	guan_qia.guai_wu_lbl.z_index = 1000
	# 文字居中
	guan_qia.guai_wu_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guan_qia.guai_wu_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# 添加到场景
	guan_qia.add_child(png)
	png.add_child(guan_qia.guai_wu_lbl)

# 创建关卡标签
func C_guan_kia_lbl() -> void:
	# 加载签名框背景图片
	var kuang = load("res://关卡/信息/签名框.png")
	# 创建背景TextureRect
	var png = TextureRect.new()
	png.texture = kuang
	png.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	png.size = Vector2(166,32)
	png.position = Vector2(557,16)
	png.z_index = 1000
	# 创建Label对象
	guan_qia.guan_kia_lbl = Label.new()
	guan_qia.guan_kia_lbl.size = Vector2(166, 32)
	# 根据模式设置标题：诛邪为「诛邪·m级」，支线为「支线·n关」，主线为「主线·n关」
	var cur_mode = 0
	if has_node("/root/数据管理"):
		cur_mode = get_node("/root/数据管理").mode
	var zx_lv = guan_qia.get("zx_lv")
	if cur_mode == 1 and zx_lv != null:
		# 活动关（第二关）标签
		if guan_qia.guan_kia_id == 1:
			guan_qia.guan_kia_lbl.text = tr("感恩节副本")
		else:
			guan_qia.guan_kia_lbl.text = tr("诛邪·%d级") % int(zx_lv)
	elif cur_mode == 2:
		guan_qia.guan_kia_lbl.text = tr("支线·%d关") % (guan_qia.guan_kia_id + 1)
	else:
		guan_qia.guan_kia_lbl.text = tr("主线·%d关") % (guan_qia.guan_kia_id + 1)
	# 设置文字颜色为纯黑色
	guan_qia.guan_kia_lbl.add_theme_color_override("font_color", Color.BLACK)
	# 文本层级
	guan_qia.guan_kia_lbl.z_index = 1000
	# 文字居中
	guan_qia.guan_kia_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guan_qia.guan_kia_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# 添加到场景
	guan_qia.add_child(png)
	png.add_child(guan_qia.guan_kia_lbl)

# 创建可缩放容器
func C_rong_qi() -> void:
	# 加载签名框背景图片
	var kuang = load("res://关卡/信息/签名框.png")
	# 创建背景TextureRect
	var png = TextureRect.new()
	png.texture = kuang
	png.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	png.size = Vector2(166,32)
	png.position = Vector2(835.5,16)
	png.z_index = 1000
	# 显示文本
	guan_qia.suo_fang_lal = Label.new()
	guan_qia.suo_fang_lal.size = Vector2(166, 32)
	guan_qia.suo_fang_lal.text = tr("画面比例：100%")
	# 设置文字颜色为纯黑色
	guan_qia.suo_fang_lal.add_theme_color_override("font_color", Color.BLACK)
	guan_qia.suo_fang_lal.z_index = 1000
	# 文字居中
	guan_qia.suo_fang_lal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guan_qia.suo_fang_lal.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	guan_qia.add_child(png)
	png.add_child(guan_qia.suo_fang_lal)
	# 加载缩小按钮图片
	var suo_xiao_0 = load("res://关卡/信息/缩小0.png")
	var suo_xiao_1 = load("res://关卡/信息/缩小1.png")
	# 缩小按钮
	var suo_xiao_an_niu = TextureRect.new()
	suo_xiao_an_niu.texture = suo_xiao_0
	suo_xiao_an_niu.position = Vector2(1016,32)
	suo_xiao_an_niu.z_index = 1000
	suo_xiao_an_niu.mouse_entered.connect(func(): suo_xiao_an_niu.texture = suo_xiao_1)
	suo_xiao_an_niu.mouse_exited.connect(func(): suo_xiao_an_niu.texture = suo_xiao_0)
	suo_xiao_an_niu.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			suo_fang_upd(false)
			get_viewport().gui_release_focus()
	)
	guan_qia.add_child(suo_xiao_an_niu)
	# 加载放大按钮图片
	var fang_da_0 = load("res://关卡/信息/放大0.png")
	var fang_da_1 = load("res://关卡/信息/放大1.png")
	# 放大按钮
	var fang_da_an_niu = TextureRect.new()
	fang_da_an_niu.texture = fang_da_0
	fang_da_an_niu.position = Vector2(1096,32)
	fang_da_an_niu.z_index = 1000
	fang_da_an_niu.mouse_entered.connect(func(): fang_da_an_niu.texture = fang_da_1)
	fang_da_an_niu.mouse_exited.connect(func(): fang_da_an_niu.texture = fang_da_0)
	fang_da_an_niu.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			suo_fang_upd(true)
			get_viewport().gui_release_focus()
	)
	guan_qia.add_child(fang_da_an_niu)

# 重新挑战和背包按钮
func C_again() -> void:
	var upd_0 = load("res://关卡/信息/重新挑战0.png")
	var upd_1 = load("res://关卡/信息/重新挑战1.png")
	var an_niu = TextureRect.new()
	an_niu.texture = upd_0
	an_niu.z_index = 1000
	an_niu.mouse_entered.connect(func(): an_niu.texture = upd_1)
	an_niu.mouse_exited.connect(func(): an_niu.texture = upd_0)
	an_niu.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			on_again()
	)
	guan_qia.add_child(an_niu)
	C_che_tui()
	# 显示背包按钮
	BB.BB_1()
	# 更新道具显示
	dao_ju_upd()
	# 创建角色按钮
	C_role_btn()
	# 创建连刷按钮（仅诛邪模式出现）
	C_lian_shua()

# 创建诛邪连刷（仅诛邪模式出现）
func C_lian_shua() -> void:
	var cur_mode = 0
	if has_node("/root/数据管理"):
		cur_mode = get_node("/root/数据管理").mode
	if cur_mode != 1:
		return
	# 活动关（第二关）隐藏连刷按钮，不启用连刷
	if guan_qia.guan_kia_id == 1:
		return
	lian_shua = 诛邪连刷.new(guan_qia, self)
	lian_shua.C_an_niu()

# 连刷停止转发（死亡处理失败停止等调用）
func lian_shua_ting_zhi(原因: String) -> void:
	if lian_shua != null:
		lian_shua.ting_zhi(原因)

# 连刷自动重进转发（诛邪场景就绪后调用）
func lian_shua_zi_dong() -> void:
	if lian_shua != null:
		lian_shua.zi_dong()

# 撤退按钮
func C_che_tui() -> void:
	che_tui_1 = load("res://关卡/信息/撤退1.png")
	che_tui_2 = load("res://关卡/信息/撤退2.png")
	che_tui = TextureRect.new()
	che_tui.texture = che_tui_1
	che_tui.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	che_tui.size = Vector2(72,36)
	che_tui.z_index = 1000
	che_tui.visible = false
	che_tui.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			on_che_tui()
	)
	guan_qia.rong_qi.add_child(che_tui)
	che_tui_upd()

# 更新撤退按钮位置
func che_tui_upd() -> void:
	if guan_qia == null or che_tui == null:
		return
	var GZ_z = guan_qia.GZ_zhong(guan_qia.helo_x - 1, guan_qia.helo_y - 1)
	che_tui.position = Vector2(GZ_z.x-36,GZ_z.y+18)

# 创建道具容器
func C_dao_ju() -> void:
	dao_ju = Control.new()
	dao_ju.name = "道具"
	dao_ju.z_index = 1000
	dao_ju.visible = false
	dao_ju_ge_png = load("res://全局/图片/空间格子.png")
	guan_qia.add_child(dao_ju)

# 更新道具显示
func dao_ju_upd() -> void:
	if dao_ju == null:
		return
	# 清除现有图标
	for child in dao_ju.get_children():
		child.queue_free()
	# 获取存档节点
	var json = get_node("/root/游戏存档") if has_node("/root/游戏存档") else null
	if json == null:
		return
	# 读取存档数据
	var data = json.du_qu(guan_qia.json_id)
	# 获取背包物品
	var wu_pin = data.get("背包", {})
	# 携带道具列表：读存档的道具选择配置（从未选择时返回默认顺序；最多10个；可能为空数组=全不带）
	var dao_ju_list = json.get_dao_ju_xz()
	var p_x = 110
	var p_y = 631
	var p_1 = 50  # 物品宽度
	var p_2 = 64  # 总宽度
	var idx = 0
	# 记录恢复符位置用于显示启用标记
	var hui_fu_xy = Vector2(-1, -1)
	# 记录玄武盾符位置用于显示启用标记
	var xuan_wu_xy = Vector2(-1, -1)
	# 记录青龙圣像位置用于显示启用中标记
	var qing_long_xy = Vector2(-1, -1)
	for wu_ming in dao_ju_list:
		if wu_pin.has(wu_ming):
			var n = int(wu_pin[wu_ming])
			if n > 0:
				# 创建物品图标
				if 物品信息.wu_pin_png.has(wu_ming):
					# 格子背景：与背包同款，图标居中放在格子里
					var ge = TextureRect.new()
					ge.texture = dao_ju_ge_png
					ge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					ge.size = Vector2(p_2, p_2)
					ge.position = Vector2(p_x + idx * p_2 - (p_2 - p_1) / 2.0, p_y - (p_2 - p_1) / 2.0)
					# 格子只做背景，点击穿透，不挡图标和地图操作
					ge.mouse_filter = Control.MOUSE_FILTER_IGNORE
					ge.z_index = 999
					dao_ju.add_child(ge)
					var wu_pin_tu = TextureRect.new()
					wu_pin_tu.texture = load(物品信息.wu_pin_png[wu_ming])
					wu_pin_tu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					wu_pin_tu.size = Vector2(p_1,p_1)
					wu_pin_tu.position = Vector2(p_x+idx*p_2,p_y)
					wu_pin_tu.z_index = 1000
					# 为探测器添加点击事件
					if wu_ming in ["优秀探测器","精良探测器","史诗探测器","神话探测器"]:
						wu_pin_tu.gui_input.connect(func(event):
							if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
								dao_ju_yong.use_tan_ce_qi(wu_ming)
								get_viewport().gui_release_focus()
						)
					# 为恢复符添加点击事件
					if wu_ming.find("恢复符") != -1:
						var lv = int(wu_ming[0])  # 获取恢复符等级
						wu_pin_tu.gui_input.connect(func(event, wu_lv=lv):
							if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
								dao_ju_yong.hui_fu_ING(wu_lv)
								get_viewport().gui_release_focus()
						)
						# 记录当前选定恢复符的位置
						if dao_ju_yong.hui_fu_lv == lv:
							hui_fu_xy = Vector2(p_x+idx*p_2, p_y)
					# 为玄武盾符添加点击事件
					if wu_ming.find("玄武盾符") != -1:
						var wv = int(wu_ming[0])  # 获取玄武盾符等级
						wu_pin_tu.gui_input.connect(func(event, wu_lv=wv):
							if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
								dao_ju_yong.xuan_wu_ING(wu_lv)
								get_viewport().gui_release_focus()
						)
						# 记录当前启用玄武盾符的位置
						if dao_ju_yong.xuan_wu_lv == wv:
							xuan_wu_xy = Vector2(p_x+idx*p_2, p_y)
					# 为朱雀圣像添加点击事件（仅非战斗时可用）
					if wu_ming == "朱雀圣像":
						wu_pin_tu.gui_input.connect(func(event):
							if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
								dao_ju_yong.use_zhu_que_sheng_xiang()
								get_viewport().gui_release_focus()
						)
					# 为青龙圣像添加点击事件（关卡内点击启用/取消时停）
					if wu_ming == "青龙圣像":
						qing_long_xy = Vector2(p_x+idx*p_2, p_y)
						wu_pin_tu.gui_input.connect(func(event):
							if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
								dao_ju_yong.use_qing_long_sheng_xiang()
								get_viewport().gui_release_focus()
						)
					# 为余烬添加点击事件（在英雄所在格放置照明）
					if 余烬档位.shi_yu_jin(wu_ming):
						wu_pin_tu.gui_input.connect(func(event, ming=wu_ming):
							if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
								if guan_qia.yu_jin != null:
									guan_qia.yu_jin.fang_zhi(ming)
								get_viewport().gui_release_focus()
						)
					dao_ju.add_child(wu_pin_tu)
					# 如果数量大于1，显示数量标签
					if n > 1:
						var wu_n = Label.new()
						wu_n.text = str(n)
						wu_n.add_theme_color_override("font_color", Color.BLACK)
						# 角标点击穿透，避免挡住道具图标的点击
						wu_n.mouse_filter = Control.MOUSE_FILTER_IGNORE
						wu_n.position = ge.position + Vector2(p_2 - wu_n.get_minimum_size().x - 6, p_2 - wu_n.get_minimum_size().y - 2)
						wu_n.z_index = 1000
						dao_ju.add_child(wu_n)
					idx += 1
	# 显示启用中标记
	if dao_ju_yong.hui_fu_lv > 0 and hui_fu_xy.x >= 0:
		hui_fu_ing = TextureRect.new()
		hui_fu_ing.texture = load("res://关卡/信息/启用中.png")
		hui_fu_ing.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hui_fu_ing.size = Vector2(p_1, p_1)
		hui_fu_ing.position = hui_fu_xy
		hui_fu_ing.z_index = 1001
		# 取消启用中遮盖
		hui_fu_ing.mouse_filter = TextureRect.MOUSE_FILTER_IGNORE
		dao_ju.add_child(hui_fu_ing)
	# 显示玄武盾符启用中标记
	if dao_ju_yong.xuan_wu_lv > 0 and xuan_wu_xy.x >= 0:
		xuan_wu_ing = TextureRect.new()
		xuan_wu_ing.texture = load("res://关卡/信息/启用中.png")
		xuan_wu_ing.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		xuan_wu_ing.size = Vector2(p_1, p_1)
		xuan_wu_ing.position = xuan_wu_xy
		xuan_wu_ing.z_index = 1001
		# 取消启用中遮盖
		xuan_wu_ing.mouse_filter = TextureRect.MOUSE_FILTER_IGNORE
		dao_ju.add_child(xuan_wu_ing)
	# 显示青龙圣像「启用中」标记（时停期间）
	if 关卡基类.shi_ting_ing and qing_long_xy.x >= 0:
		var qing_long_ing = TextureRect.new()
		qing_long_ing.texture = load("res://关卡/信息/启用中.png")
		qing_long_ing.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		qing_long_ing.size = Vector2(p_1, p_1)
		qing_long_ing.position = qing_long_xy
		qing_long_ing.z_index = 1001
		qing_long_ing.mouse_filter = TextureRect.MOUSE_FILTER_IGNORE
		dao_ju.add_child(qing_long_ing)
	# 设置可见性
	dao_ju.visible = idx > 0

# 重新挑战按钮点击事件
func on_again() -> void:
	# 手动重新挑战：先停止并清空连刷，再重新开始游戏
	诛邪连刷.清空()
	get_tree().reload_current_scene()

# 撤退按钮点击事件
func on_che_tui() -> void:
	# 时停中只登记撤退意图，不推进撤退流程；取消时停后从头完整执行
	if 关卡基类.shi_ting_ing:
		if not guan_qia.zhan_dou.zhan_dou_ing or guan_qia.zhan_dou.che_tui_ing:
			return
		guan_qia.shi_ting_che_tui_dai = true
		che_tui.texture = che_tui_2
		get_viewport().gui_release_focus()
		return
	if guan_qia.zhan_dou.che_tui_ing:
		return
	guan_qia.zhan_dou.che_tui_ing = true
	che_tui.texture = che_tui_2
	guan_qia.zhan_dou.che_tui_0()
	get_viewport().gui_release_focus()

# 缩放刷新
func suo_fang_upd(fang_da: bool) -> void:
	if guan_qia.rong_qi == null:
		return
	# 获取当前缩放比例
	var suo_fang_ing = guan_qia.rong_qi.scale.x
	# 2的立方根（每次缩放的比例）
	var bei_shu = pow(2.0, 1.0 / 3.0)
	# 计算新的缩放比例
	var suo_fang_xin = suo_fang_ing * bei_shu if fang_da else suo_fang_ing / bei_shu
	# 限制缩放范围
	suo_fang_xin = clamp(suo_fang_xin, 0.25, 8.0)
	# 如果缩放比例没有变化，直接返回
	if abs(suo_fang_xin - suo_fang_ing) < 0.001:
		return
	# 计算缩放前屏幕中心对应的世界坐标
	var viewport_center = guan_qia.get_viewport_rect().size / 2
	var world_center_before = (viewport_center - guan_qia.rong_qi.position) / suo_fang_ing
	# 应用缩放
	guan_qia.rong_qi.scale = Vector2(suo_fang_xin, suo_fang_xin)
	# 调整位置，使原来屏幕中心的点保持在屏幕中心
	guan_qia.rong_qi.position = viewport_center - world_center_before * suo_fang_xin
	# 显示缩放百分比（四舍五入）
	guan_qia.suo_fang_lal.text = tr("画面比例：%d%%") % round(suo_fang_xin * 100)
	# 通知所有监听缩放变化的节点
	for node in get_tree().get_nodes_in_group("suo_fang_group"):
		if node.has_method("on_suo_fang_changed"):
			node.on_suo_fang_changed()

# 公共辅助：创建胜利图片 + 下一关按钮（主线与诛邪复用）
# xia_yi_guan_callback: 下一关按钮点击时调用的回调函数名（Callable）
# xian_shi_an_niu: 是否显示下一关按钮
func _C_sheng_li_jie_mian(xia_yi_guan_callback: Callable, xian_shi_an_niu: bool) -> void:
	# 胜利界面出现时余烬继续燃烧；仅在重开/下一关/离开关卡时随场景销毁
	# 获取视口尺寸用于居中显示（逻辑分辨率）
	var viewport_size = guan_qia.get_viewport_rect().size
	# 加载胜利图片
	var sheng_li = load("res://关卡/信息/胜利.png")
	# 创建胜利图片TextureRect
	var png_1 = TextureRect.new()
	png_1.texture = sheng_li
	png_1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	png_1.size = Vector2(256,256)
	png_1.position = Vector2(viewport_size.x/2.0-128,64)
	png_1.z_index = 1000
	guan_qia.add_child(png_1)
	# 需要显示下一关按钮时才创建
	if not xian_shi_an_niu:
		return
	# 加载下一关按钮图片
	var xia_yi_guan_0 = load("res://关卡/信息/下一关0.png")
	var xia_yi_guan_1 = load("res://关卡/信息/下一关1.png")
	# 创建下一关按钮
	var an_niu = TextureRect.new()
	an_niu.texture = xia_yi_guan_0
	an_niu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	an_niu.size = Vector2(150, 50)
	an_niu.position = Vector2(viewport_size.x/2.0-75,384)
	an_niu.z_index = 1000
	an_niu.mouse_entered.connect(func(): an_niu.texture = xia_yi_guan_1)
	an_niu.mouse_exited.connect(func(): an_niu.texture = xia_yi_guan_0)
	an_niu.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			xia_yi_guan_callback.call()
	)
	guan_qia.add_child(an_niu)

# 创建诛邪模式胜利界面：先保存掉落物，再显示胜利图片与下一关按钮
# 与主线C_sheng_li的区别：不更新主线进度/经验/银币，等级点击按钮后才提升
func C_zx_sheng_li() -> void:
	# 先将临时背包掉落物合并写入永久存档（不提升诛邪等级）
	var luo_pan: bool = guan_qia._zx_bao_cun_diao_luo()
	# 连刷接管本轮胜利结算（未开启时返回 false，按非连刷结局显示胜利界面）
	if lian_shua != null and lian_shua.sheng_li(luo_pan):
		return
	# 活动关（第二关）不显示下一关按钮；其他诛邪关显示
	var xian_shi_an_niu: bool = guan_qia.guan_kia_id != 1
	_C_sheng_li_jie_mian(on_zx_xia_yi_ji, xian_shi_an_niu)

# 诛邪模式下一关按钮点击事件：提升等级并重新进入本关下一级
func on_zx_xia_yi_ji() -> void:
	guan_qia._zhu_xie_win()

# 创建支线模式胜利界面：结算掉落/经验/银币并推进支线进度
# 与主线C_sheng_li的区别：进度按「支线·n关（30+n）」推进，经验用支线倍率（普通怪×27、BOSS×512），下一关回支线场景
func C_zhi_xian_sheng_li() -> void:
	# 更新存档进度：只有当前这一关（支线·n关 = 进度-30）通关才推进，回头重打不推进
	var json = get_node("/root/游戏存档")
	var data = json.du_qu(guan_qia.json_id)
	var stg = round(data.get("进度", 1))
	if 30 + guan_qia.guan_kia_id + 1 == stg:
		data["进度"] = stg + 1
	# 计算并添加经验（支线：普通怪×27，BOSS×512）
	var exp_add = ji_suan_exp(27.0, 512.0)
	var exp_0 = data.get("经验", 0)
	data["经验"] = exp_0 + exp_add
	# 调用游戏存档的升级检查函数
	var old_lv = int(data.get("等级", 1))
	var new_lv = json.chk_lv(data)
	# 同步背包物品到存档
	var wu_pin_ls = guan_qia.BB_ls
	if not wu_pin_ls.is_empty():
		var wu_pin = data.get("背包", {})
		for wu_ming in wu_pin_ls:
			var n = wu_pin_ls[wu_ming]
			if wu_pin.has(wu_ming):
				wu_pin[wu_ming] += n
			else:
				wu_pin[wu_ming] = n
		data["背包"] = wu_pin
	# 保存银币数据
	var S = data.get("银币", 0)
	data["银币"] = S
	json.bao_cun(guan_qia.json_id, data)
	if new_lv <= old_lv:
		提示弹幕.wen_ben(tr("获得%d经验。") % exp_add, 0)
	# 支线最后一关不显示下一关按钮
	var end = 关卡数据.guan_kia_n()
	var xian_shi_an_niu = guan_qia.guan_kia_id < end - 1
	_C_sheng_li_jie_mian(on_zhi_xian_xia_yi_guan, xian_shi_an_niu)

# 支线模式下一关按钮点击事件：进入支线下一关（同一关地图）
func on_zhi_xian_xia_yi_guan() -> void:
	# 将下一关ID保存到数据管理节点
	if has_node("/root/数据管理"):
		get_node("/root/数据管理").stg = guan_qia.guan_kia_id + 1
	# 切换到支线场景
	get_tree().change_scene_to_file("res://关卡/支线.tscn")

# 创建胜利界面
func C_sheng_li() -> void:
	# 更新存档进度
	var json = get_node("/root/游戏存档")
	var data = json.du_qu(guan_qia.json_id)
	var stg = round(data.get("进度", 1))
	if guan_qia.guan_kia_id + 1 == stg:
		data["进度"] = stg + 1
	# 计算并添加经验
	var exp_add = ji_suan_exp()
	var exp_0 = data.get("经验", 0)
	data["经验"] = exp_0 + exp_add
	# 调用游戏存档的升级检查函数
	var old_lv = int(data.get("等级", 1))
	var new_lv = json.chk_lv(data)
	# 同步背包物品到存档
	var wu_pin_ls = guan_qia.BB_ls
	if not wu_pin_ls.is_empty():
		var wu_pin = data.get("背包", {})
		for wu_ming in wu_pin_ls:
			var n = wu_pin_ls[wu_ming]
			if wu_pin.has(wu_ming):
				wu_pin[wu_ming] += n
			else:
				wu_pin[wu_ming] = n
		data["背包"] = wu_pin
	# 保存银币数据
	var S = data.get("银币", 0)
	data["银币"] = S
	json.bao_cun(guan_qia.json_id, data)
	if new_lv <= old_lv:
		提示弹幕.wen_ben(tr("获得%d经验。") % exp_add, 0)
	# 判断是否是最后一关，最后一关不显示下一关按钮
	var end = 关卡数据.guan_kia_n()
	var xian_shi_an_niu = guan_qia.guan_kia_id < end - 1
	_C_sheng_li_jie_mian(on_xia_yi_guan, xian_shi_an_niu)

# 下一关按钮点击事件
func on_xia_yi_guan() -> void:
	# 将下一关ID保存到数据管理节点
	if has_node("/root/数据管理"):
		get_node("/root/数据管理").stg = guan_qia.guan_kia_id + 1
	# 切换到关卡场景
	get_tree().change_scene_to_file("res://关卡/关卡.tscn")

# 根据关卡初始怪物数据计算获得的经验
# pu_tong_bei: 普通怪物经验倍率（主线1，支线27）
# boss_bei: BOSS经验倍率（主线27，支线512）
func ji_suan_exp(pu_tong_bei: float = 1.0, boss_bei: float = 27.0) -> int:
	# 获取当前关卡数据
	var guan_kia = 关卡数据.guan_kia(guan_qia.guan_kia_id)
	# 获取怪物类型列表和数量列表
	var guai_wu = guan_kia.get("guai_wu", [])
	var guai_wu_n = guan_kia.get("guai_wu_n", [])
	# 累计经验
	var exp_n = 0
	# 遍历普通怪物计算经验
	for i in range(guai_wu.size()):
		var guai_wu_ming = guai_wu[i]
		var n = guai_wu_n[i] if i < guai_wu_n.size() else 0
		var exp_1 = get_exp(guai_wu_ming)
		exp_n += int(exp_1 * n * pu_tong_bei)
	# 获取BOSS列表和数量
	var boss_list = guan_kia.get("BOSS", [])
	var boss_n = guan_kia.get("BOSS_n", [])
	# 遍历BOSS计算经验
	for i in range(boss_list.size()):
		var boss_ming = boss_list[i]
		var n = boss_n[i] if i < boss_n.size() else 0
		var exp_1 = int(get_exp(boss_ming) * boss_bei)
		exp_n += exp_1 * n
	return exp_n

# 获取单个怪物的经验值
func get_exp(guai_wu_ming: String) -> int:
	# 获取怪物场景路径
	var tscn_lu_jing = 关卡数据.get_tscn(guai_wu_ming)
	# 加载场景
	var tscn = load(tscn_lu_jing)
	if tscn:
		# 实例化怪物节点
		var guai_wu = tscn.instantiate()
		add_child(guai_wu)
		# 计算经验：HP * LL * FY * CT
		var exp_1 = guai_wu.HP * guai_wu.LL * guai_wu.FY * guai_wu.CT
		guai_wu.queue_free()
		return exp_1
	return 0

# 创建角色按钮
func C_role_btn() -> void:
	# 加载按钮图片资源
	png1 = load("res://全局/图片/图标.png")
	png2 = load("res://全局/图片/怪物.png")
	# 创建人物按钮
	helo_btn = TextureRect.new()
	helo_btn.texture = png1
	helo_btn.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	helo_btn.size = Vector2(64, 64)
	helo_btn.position = Vector2(992,624)  # 英雄按钮位置
	helo_btn.z_index = 1000  # 设置高层级确保显示在最前面
	helo_btn.gui_input.connect(_on_helo_btn_clicked)
	guan_qia.add_child(helo_btn)  # 添加到关卡节点
	# 创建怪物按钮（显示战力最高怪物信息面板）
	guai_wu_btn = TextureRect.new()
	guai_wu_btn.texture = png2
	guai_wu_btn.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	guai_wu_btn.size = Vector2(64, 64)
	guai_wu_btn.position = Vector2(1078,624)  # 怪物按钮位置
	guai_wu_btn.z_index = 1000
	guai_wu_btn.gui_input.connect(_on_guai_wu_btn_clicked)
	guan_qia.add_child(guai_wu_btn)

# 人物按钮点击事件处理：切换人物信息面板显示状态
func _on_helo_btn_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if guan_qia.look_helo != null: guan_qia.look_helo.visible = !guan_qia.look_helo.visible  # 切换面板可见性
		if guan_qia.kuai_1 != null: guan_qia.kuai_1.visible = !guan_qia.kuai_1.visible  # 切换背景可见性
		if guan_qia.look_helo != null and guan_qia.look_helo.visible: guan_qia.XX.look_helo_upd()  # 打开时刷新面板内容
		get_viewport().gui_release_focus()  # 释放焦点

# 计算目标战力值
func _calculate_power(x: int, y: int) -> int:
	if x < 0 or y < 0 or y >= guan_qia.GZ_y or x >= guan_qia.GZ_x:
		return 0
	var gz = guan_qia.GZ[y][x]
	var hp = gz.get("hp", 1)
	var ll = gz.get("ll", 1)
	var fy = gz.get("fy", 1)
	var ct = gz.get("ct", 1)
	var lv = gz.get("lv", 1)
	return hp * ll * fy * ct * lv

# 怪物按钮点击事件处理：显示/隐藏当前战力最高怪物的信息面板
func _on_guai_wu_btn_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if guan_qia.look_guai_wu != null and guan_qia.look_guai_wu.visible:  # 如果面板已打开则关闭
			guan_qia.look_guai_wu.visible = false
			if guan_qia.kuai_2 != null: guan_qia.kuai_2.visible = false
			get_viewport().gui_release_focus()
			return
		# 查找目标并显示信息面板（优先级：战力最高的存活BOSS > 战力最高的已翻开存活怪物 > 障碍 > NPC）
		var target_x = -1
		var target_y = -1
		var max_power = 0
		var _target_type = ""  # 目标类型：BOSS/怪物/障碍/NPC
		# 遍历所有BOSS，找出战力最高的存活BOSS
		for xy in guan_qia.BOSS_xy:
			var x = int(xy.x)
			var y = int(xy.y)
			if guan_qia.GZ[y][x].get("BOSS", false) and guan_qia.GZ[y][x].get("hp", 0) > 0:
				var power = _calculate_power(x, y)
				if power > max_power:
					max_power = power
					target_x = x
					target_y = y
					_target_type = "BOSS"
		# 如果没有找到存活BOSS，遍历普通怪物
		if target_x < 0:
			for xy in guan_qia.guai_wu_xy:
				var x = int(xy.x)
				var y = int(xy.y)
				if guan_qia.GZ[y][x].get("fan_kai", false) and guan_qia.GZ[y][x].get("guai_wu", false) and guan_qia.GZ[y][x].get("hp", 0) > 0:
					var power = _calculate_power(x, y)
					if power > max_power:
						max_power = power
						target_x = x
						target_y = y
						_target_type = "怪物"
		# 如果没有找到怪物，查找障碍
		if target_x < 0:
			for xy in guan_qia.zhang_ai_xy:
				var x = int(xy.x)
				var y = int(xy.y)
				if guan_qia.GZ[y][x].get("zhang_ai", false) and guan_qia.GZ[y][x].get("fan_kai", false):
					target_x = x
					target_y = y
					_target_type = "障碍"
					break
		# 如果没有找到障碍，查找NPC
		if target_x < 0:
			var npc_x = 1
			var npc_y = 1
			if npc_y < guan_qia.GZ_y and npc_x < guan_qia.GZ_x and guan_qia.GZ[npc_y][npc_x].get("NPC", false):
				target_x = npc_x
				target_y = npc_y
				_target_type = "NPC"
		# 根据找到的目标显示信息面板
		if target_x >= 0 and target_y >= 0:
			guan_qia.XX.look(false, target_x, target_y)  # 调用信息面板显示目标信息
			if guan_qia.look_guai_wu != null: guan_qia.look_guai_wu.visible = true
			if guan_qia.kuai_2 != null: guan_qia.kuai_2.visible = true
		else:
			# 支线无 NPC 候选且清场时保持静默（主线/诛邪仍提示）
			if not guan_qia.has_method("_zhi_xian_win"):
				提示弹幕.wen_ben("又出BUG了，快去通知虹！", 0)  # 没有找到任何目标时提示
		get_viewport().gui_release_focus()
