class_name 选关面板 extends Control
# 活动开关脚本（preload 静态调用，不依赖 autoload 节点是否已创建）
const 活动开关 = preload("res://全局/活动开关.gd")
@onready var bg = $背景
@onready var fan_hui = $返回按钮
@onready var btn_0 = $关卡按钮0
@onready var btn_1 = $关卡按钮1
@onready var btn_2 = $关卡按钮2
@onready var btn_3 = $关卡按钮3
@onready var btn_4 = $关卡按钮4
@onready var btn_5 = $关卡按钮5
@onready var btn_6 = $关卡按钮6
@onready var btn_7 = $关卡按钮7
@onready var btn_8 = $关卡按钮8
@onready var btn_9 = $关卡按钮9
@onready var btn_10 = $关卡按钮10
@onready var btn_11 = $关卡按钮11
@onready var btn_12 = $关卡按钮12
@onready var btn_13 = $关卡按钮13
@onready var btn_14 = $关卡按钮14
@onready var btn_15 = $关卡按钮15
@onready var btn_16 = $关卡按钮16
@onready var btn_17 = $关卡按钮17
@onready var btn_18 = $关卡按钮18
@onready var btn_19 = $关卡按钮19
@onready var btn_20 = $关卡按钮20
@onready var btn_21 = $关卡按钮21
@onready var btn_22 = $关卡按钮22
@onready var btn_23 = $关卡按钮23
@onready var btn_24 = $关卡按钮24
@onready var btn_25 = $关卡按钮25
@onready var btn_26 = $关卡按钮26
@onready var btn_27 = $关卡按钮27
@onready var btn_28 = $关卡按钮28
@onready var btn_29 = $关卡按钮29
@onready var idle_0 = $关卡待机0
@onready var idle_1 = $关卡待机1
@onready var idle_2 = $关卡待机2
@onready var idle_3 = $关卡待机3
@onready var idle_4 = $关卡待机4
@onready var idle_5 = $关卡待机5
@onready var idle_6 = $关卡待机6
@onready var idle_7 = $关卡待机7
@onready var idle_8 = $关卡待机8
@onready var idle_9 = $关卡待机9
@onready var idle_10 = $关卡待机10
@onready var idle_11 = $关卡待机11
@onready var idle_12 = $关卡待机12
@onready var idle_13 = $关卡待机13
@onready var idle_14 = $关卡待机14
@onready var idle_15 = $关卡待机15
@onready var idle_16 = $关卡待机16
@onready var idle_17 = $关卡待机17
@onready var idle_18 = $关卡待机18
@onready var idle_19 = $关卡待机19
@onready var idle_20 = $关卡待机20
@onready var idle_21 = $关卡待机21
@onready var idle_22 = $关卡待机22
@onready var idle_23 = $关卡待机23
@onready var idle_24 = $关卡待机24
@onready var idle_25 = $关卡待机25
@onready var idle_26 = $关卡待机26
@onready var idle_27 = $关卡待机27
@onready var idle_28 = $关卡待机28
@onready var idle_29 = $关卡待机29
var btn: Array[Button] = []
var idle: Array[Node] = []
# 各关卡右上角的诛邪重置×按钮（与btn一一对应）
var chong_zhi_btns: Array[Button] = []
var guan: int = 30
var current_mode: int = 0 # 0=主线, 1=诛邪, 2=支线
# 重置×按钮贴图（与主界面存档删除按钮同款）
const TEX_CHONG_ZHI_0: Texture2D = preload("res://主界面/图片/×号0.png")
const TEX_CHONG_ZHI_1: Texture2D = preload("res://主界面/图片/×号1.png")

func _ready() -> void:
	btn = [btn_0, btn_1, btn_2, btn_3, btn_4, btn_5, btn_6, btn_7, btn_8, btn_9, btn_10, btn_11, btn_12, btn_13, btn_14, btn_15, btn_16, btn_17, btn_18, btn_19, btn_20, btn_21, btn_22, btn_23, btn_24, btn_25, btn_26, btn_27, btn_28, btn_29]
	idle = [idle_0, idle_1, idle_2, idle_3, idle_4, idle_5, idle_6, idle_7, idle_8, idle_9, idle_10, idle_11, idle_12, idle_13, idle_14, idle_15, idle_16, idle_17, idle_18, idle_19, idle_20, idle_21, idle_22, idle_23, idle_24, idle_25, idle_26, idle_27, idle_28, idle_29]
	visible = false
	chu_shi_hua()

# 获取当前模式
func get_mode() -> int:
	if has_node("/root/数据管理"):
		current_mode = get_node("/root/数据管理").mode
	return current_mode

# 更新模式并刷新显示
func set_mode(mode: int) -> void:
	current_mode = mode
	xian_shi()

# 检查关卡在当前模式下是否可进入（第二关为节日副本，不在诛邪模式禁用）
func is_guan_ke_jin(_guan_kia_id: int) -> bool:
	return true

# 初始化
func chu_shi_hua() -> void:
	var win_size = get_viewport_rect().size
	var win_x = win_size.x
	var win_y = win_size.y
	var hang_shu = 4
	var lie_shu = 8
	for i in range(btn.size()):
		var m = i % lie_shu
		var n = int(i / float(lie_shu))
		var x = (2.0 * m + 3.0) / (lie_shu * 2.0 + 4.0) * win_x - 64
		var y = (2.0 * n + 2.0) / (hang_shu * 2.0 + 2.0) * win_y - 64
		btn[i].position = Vector2(x,y)
		btn[i].custom_minimum_size = Vector2(128,128)
		idle[i].position = Vector2(x+47,y+47)
		var cao_yuan_0 = StyleBoxTexture.new()
		cao_yuan_0.texture = load("res://主界面/图片/模块0.png")
		btn[i].add_theme_stylebox_override("normal", cao_yuan_0)
		btn[i].add_theme_stylebox_override("pressed", cao_yuan_0)
		var cao_yuan_1 = StyleBoxTexture.new()
		cao_yuan_1.texture = load("res://主界面/图片/模块1.png")
		btn[i].add_theme_stylebox_override("hover", cao_yuan_1)
		btn[i].add_theme_color_override("font_color", Color.BLACK)
		btn[i].add_theme_color_override("font_hover_color", Color.BLACK)
		# 按下/聚焦状态文字颜色（不覆盖会用默认浅色，导致点击后关卡名在浅色背景上不可见）
		btn[i].add_theme_color_override("font_pressed_color", Color.BLACK)
		btn[i].add_theme_color_override("font_focus_color", Color.BLACK)
		btn[i].add_theme_color_override("font_hover_pressed_color", Color.BLACK)
		# 设置楷体字体
		get_kai_ti(btn[i])
	# 创建诛邪重置×按钮
	chuang_jian_chong_zhi()

# 创建每个关卡右上角的诛邪重置×按钮（32×32，贴图/位置与存档界面删除按钮一致）
func chuang_jian_chong_zhi() -> void:
	for i in range(btn.size()):
		var b = Button.new()
		b.custom_minimum_size = Vector2(32, 32)
		b.size = Vector2(32, 32)
		# 关卡模块为128×128，×位于其右上角（与主界面存档删除按钮同偏移）
		b.position = btn[i].position + Vector2(104, -8)
		var cao_yuan_0 = StyleBoxTexture.new()
		cao_yuan_0.texture = TEX_CHONG_ZHI_0
		var cao_yuan_1 = StyleBoxTexture.new()
		cao_yuan_1.texture = TEX_CHONG_ZHI_1
		b.add_theme_stylebox_override("normal", cao_yuan_0)
		b.add_theme_stylebox_override("hover", cao_yuan_1)
		b.add_theme_stylebox_override("pressed", cao_yuan_1)
		# 去掉焦点框，避免点击后残留虚线框
		b.focus_mode = Control.FOCUS_NONE
		b.visible = false
		# 绑定1-based关卡编号，点击后直接重置（无二次确认）
		b.pressed.connect(_on_chong_zhi.bind(i + 1))
		add_child(b)
		chong_zhi_btns.append(b)

# 点击某关的×按钮：删除该关诛邪记录并立即刷新面板
func _on_chong_zhi(guan_num: int) -> void:
	var json = get_node_or_null("/root/游戏存档")
	if json != null:
		json.rst_zx_lv(guan_num)
	# 重新刷新：该关恢复“诛邪·1级”、可进入，×同时消失
	xian_shi()

# 设置控件使用楷体字体
func get_kai_ti(control: Control) -> void:
	var kai_ti = 提示弹幕.get_kai_ti_font()
	if kai_ti != null:
		control.add_theme_font_override("font", kai_ti)

func xian_shi() -> void:
	visible = true
	var win_size = get_viewport_rect().size
	var win_x = win_size.x
	var win_y = win_size.y
	var hang_shu = 4
	var lie_shu = 8
	# 读取当前模式
	get_mode()
	# 读取存档进度（保证stg至少为1）
	var json = get_node_or_null("/root/游戏存档")
	var stg = 1
	if json != null:
		var s = json.get_stg()
		if s > 0:
			stg = s
	var guai_wu_dong_hua = [
		load("res://角色/怪物/41紫蠃/紫蠃.tres"),
		null,
		load("res://角色/怪物/21邪嘴唇花/邪嘴唇花.tres"),
		load("res://角色/怪物/42紫蠃贤者/紫蠃贤者.tres"),
		load("res://角色/怪物/11红巨蟹/红巨蟹.tres"),
		load("res://角色/怪物/12褐巨蟹/褐巨蟹.tres"),
		load("res://角色/怪物/22橙食人花/橙食人花.tres"),
		load("res://角色/怪物/23紫食人花/紫食人花.tres"),
		load("res://角色/怪物/13青巨蟹/青巨蟹.tres"),
		load("res://角色/怪物/14紫巨蟹/紫巨蟹.tres"),
		load("res://角色/怪物/15蓝巨蟹/蓝巨蟹.tres"),
		load("res://角色/怪物/43蓝蠃勇者/蓝蠃勇者.tres"),
		load("res://角色/怪物/31白鬣野猪/白鬣野猪.tres"),
		load("res://角色/怪物/32白鬣赤猪/白鬣赤猪.tres"),
		load("res://角色/怪物/44紫蠃勇者/紫蠃勇者.tres"),
		load("res://角色/怪物/33茶鬣野猪/茶鬣野猪.tres"),
		load("res://角色/怪物/45褐蠃长老/褐蠃长老.tres"),
		load("res://角色/怪物/34绿鬣野猪/绿鬣野猪.tres"),
		load("res://角色/怪物/35黄斑野猪/黄斑野猪.tres"),
		load("res://角色/怪物/51黯灰狼/黯灰狼.tres"),
		load("res://角色/怪物/52靛苍狼/靛苍狼.tres"),
		load("res://角色/怪物/53粉褐狼/粉褐狼.tres"),
		load("res://角色/怪物/54冰河狼/冰河狼.tres"),
		load("res://角色/怪物/24邪花王·荆冠/邪花王.tres"),
		load("res://角色/怪物/25葵花王·槐昂/葵花王.tres"),
		load("res://角色/怪物/36野猪王·冕笑/野猪王.tres"),
		load("res://角色/怪物/46蠃虫王·犄眦/蠃虫王.tres"),
		load("res://角色/怪物/55双狼王·睚狈/双狼王.tres"),
		load("res://角色/怪物/61猛犸/猛犸.tres"),
		load("res://角色/怪物/62猛犸王·犽翡/猛犸王.tres")
	]
	var guai_wu_tu_pian = [
		null,
		load("res://关卡/草地/树.png"),
		null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null
	]
	for i in range(btn.size()):
		if i < guan:
			var m = i % lie_shu
			var n = int(i / float(lie_shu))
			var x = (2.0 * m + 3.0) / (lie_shu * 2.0 + 4.0) * win_x - 64
			var y = (2.0 * n + 2.0) / (hang_shu * 2.0 + 2.0) * win_y - 64
			btn[i].visible = true
			# 该关当前诛邪等级（供按钮文字和重置×显隐判断共用）
			var zx_lv_dang_qian = 1
			if current_mode == 1:
				# 诛邪模式：第二关为当前节日副本（当前=感恩节副本）
				if i == 1 and 活动开关.是感恩节():
					btn[i].text = tr("感恩节副本") + "\n\n\n\n\n\n\n"
					zx_lv_dang_qian = 1
				else:
					# 诛邪模式：读取该关存档中的当前级别（get_zx_lv参数为1-based关卡ID）
					if json != null:
						zx_lv_dang_qian = json.get_zx_lv(i + 1)
					btn[i].text = tr("诛邪·%d级") % zx_lv_dang_qian + "\n\n\n\n\n\n\n"
			elif current_mode == 2:
				# 支线模式
				btn[i].text = tr("支线·%d关") % (i + 1) + "\n\n\n\n\n\n\n"
			else:
				# 主线模式
				btn[i].text = tr("主线·%d关") % (i + 1) + "\n\n\n\n\n\n\n"
			# 检查关卡是否可进入
			var ke_jin = true
			var guan_num = i + 1  # 关卡编号（1~30）
			if current_mode == 1:
				# 诛邪模式：跟其他诛邪一样按主线进度解锁（第二关为节日副本，无特殊禁用）
				if guan_num >= stg:
					ke_jin = false
			elif current_mode == 2:
				# 支线模式：主线30关全通（进度≥31）后开放「支线·1关」，支线·n关需进度≥30+n
				if 30 + guan_num > stg:
					ke_jin = false
			else:
				# 主线模式
				if guan_num > stg:
					ke_jin = false
			if not ke_jin:
				btn[i].modulate = Color(0.5, 0.5, 0.5, 1)
			else:
				btn[i].modulate = Color(1, 1, 1, 1)
			if idle[i] is Sprite2D and guai_wu_tu_pian[i] != null:
				var s = idle[i] as Sprite2D
				s.position = Vector2(x+64,y+64)
				s.scale = Vector2(1.0, 1.0)
				# 支线模式第2关预览图改为四种奇花（其他模式保持原图）
				if current_mode == 2 and i == 1:
					s.texture = load("res://关卡/草地/四种奇花.png")
				# 诛邪模式第二关为当前节日副本（当前=感恩节），预览图标为火鸡雕像（128×128缩放到64×64）
				elif current_mode == 1 and i == 1 and 活动开关.是感恩节():
					s.texture = load("res://关卡/草地/火鸡雕像.png")
					s.scale = Vector2(64.0/128.0, 64.0/128.0)
				else:
					s.texture = guai_wu_tu_pian[i]
				s.visible = true
			elif idle[i] is AnimatedSprite2D and guai_wu_dong_hua[i] != null:
				var s = idle[i] as AnimatedSprite2D
				s.sprite_frames = guai_wu_dong_hua[i]
				s.play("idle")
				# 按当前基础帧率播放（与关卡内动画同源，实际帧率=基础帧率）
				var json_sd = get_node_or_null("/root/游戏存档")
				s.speed_scale = json_sd.get_dong_hua_su_du() if json_sd != null else 0.4
				s.visible = true
			# 重置×跟随关卡模块定位到右上角
			chong_zhi_btns[i].position = Vector2(x + 104, y - 8)
			# 仅诛邪模式、且该关通过至少1关（等级≥2）时显示×；主线/支线/未通关关隐藏
			chong_zhi_btns[i].visible = current_mode == 1 and zx_lv_dang_qian >= 2
		else:
			btn[i].visible = false
			chong_zhi_btns[i].visible = false

func yin_cang() -> void:
	visible = false
	# 隐藏面板时一并隐藏所有重置×
	for b in chong_zhi_btns:
		b.visible = false
