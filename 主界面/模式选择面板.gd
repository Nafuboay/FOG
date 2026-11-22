extends Node
# 主界面存档模式选择：标准/富豪两条目弹窗，选择结果通知编排层

# 玩家选定了某种模式（编排层负责进入人物选择并刷新英雄锁定）
signal mo_shi_que_ding(mo: int)
# 玩家点面板外空白取消（编排层负责回到槽位列表）
signal mo_shi_qu_xiao

# 主界面根节点
var host: Node2D = null
# 存档模式选择面板（创建空槽存档前弹出）
var mo_shi_panel: Control = null
# 当前选中的模式（默认标准）
var mo_shi_xuan: int = 游戏存档.MO_SHI_BIAO_ZHUN

# 创建存档模式选择面板（初始隐藏）
func chu_shi(zhu: Node2D) -> void:
	host = zhu
	chuang_jian_mo_shi_pan()

# 创建存档模式选择面板：与设置面板同款条目样式，点击条目即选择并进入人物选择
func chuang_jian_mo_shi_pan() -> void:
	var size = host.get_viewport_rect().size
	var win_x = size.x
	var win_y = size.y
	mo_shi_panel = Control.new()
	mo_shi_panel.size = Vector2(win_x, win_y)
	mo_shi_panel.visible = false
	# 层级低于设置面板（1000）、高于槽位层
	mo_shi_panel.z_index = 900
	# 全屏半透明遮罩：拦截底层槽位点击，点面板外空白处取消并回到槽位列表
	var mask = ColorRect.new()
	mask.color = Color(0, 0, 0, 0.5)
	mask.anchor_right = 1.0
	mask.anchor_bottom = 1.0
	mask.mouse_filter = Control.MOUSE_FILTER_STOP
	mask.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			qu_xiao()
	)
	mo_shi_panel.add_child(mask)
	# 面板：标题 90 + 两条目 + 底部提示
	var gao = 270
	var ban_pos = Vector2((win_x - 320) / 2.0, (win_y - gao) / 2.0)
	var ban_bg = TextureRect.new()
	ban_bg.texture = load("res://全局/图片/背包背景.png")
	ban_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ban_bg.size = Vector2(320, gao)
	ban_bg.position = ban_pos
	ban_bg.mouse_filter = Control.MOUSE_FILTER_STOP
	mo_shi_panel.add_child(ban_bg)
	# 面板标题
	var tit = Label.new()
	tit.text = tr("选择存档模式")
	tit.size = Vector2(320, 50)
	tit.position = ban_pos + Vector2(0, 30)
	tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tit.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tit.add_theme_font_size_override("font_size", 28)
	tit.add_theme_color_override("font_color", Color.BLACK)
	she_zhi_kai_ti(tit)
	mo_shi_panel.add_child(tit)
	# 两个模式条目：与设置面板条目样式一致，点击即选择并进入人物选择
	C_mo_shi_tiao_mu("标准模式", ban_pos + Vector2(20, 90), 游戏存档.MO_SHI_BIAO_ZHUN)
	C_mo_shi_tiao_mu("富豪模式", ban_pos + Vector2(20, 154), 游戏存档.MO_SHI_FU_HAO)
	# 简短提示（常驻）
	var shuo = Label.new()
	shuo.text = tr("富豪模式无法获得成就")
	shuo.size = Vector2(320, 30)
	shuo.position = ban_pos + Vector2(0, 224)
	shuo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shuo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	shuo.add_theme_font_size_override("font_size", 16)
	shuo.add_theme_color_override("font_color", Color.BLACK)
	she_zhi_kai_ti(shuo)
	mo_shi_panel.add_child(shuo)
	host.add_child(mo_shi_panel)

# 创建一条模式条目（签名框背景 + 居中文字），点击后按所选模式进入人物选择
func C_mo_shi_tiao_mu(wen_ben: String, wei_zhi: Vector2, mo: int) -> void:
	var tiao_mu_bg = TextureRect.new()
	tiao_mu_bg.texture = load("res://关卡/信息/签名框1.png")
	tiao_mu_bg.size = Vector2(280, 54)
	tiao_mu_bg.position = wei_zhi
	tiao_mu_bg.mouse_entered.connect(func(): tiao_mu_bg.modulate = Color(1.3, 1.3, 1.3, 1))
	tiao_mu_bg.mouse_exited.connect(func(): tiao_mu_bg.modulate = Color(1, 1, 1, 1))
	tiao_mu_bg.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			mo_shi_xuan_ze(mo)
	)
	mo_shi_panel.add_child(tiao_mu_bg)
	var lbl = Label.new()
	lbl.text = tr(wen_ben)
	lbl.size = Vector2(280, 54)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_color_override("font_color", Color.BLACK)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	she_zhi_kai_ti(lbl)
	tiao_mu_bg.add_child(lbl)

# 点击某个模式：记录选择、关闭面板并通知编排层进入人物选择（异常取值按标准模式兜底）
func mo_shi_xuan_ze(mo: int) -> void:
	mo_shi_xuan = 游戏存档.MO_SHI_BIAO_ZHUN
	if mo == 游戏存档.MO_SHI_FU_HAO:
		mo_shi_xuan = 游戏存档.MO_SHI_FU_HAO
	if mo_shi_panel != null:
		mo_shi_panel.visible = false
	mo_shi_que_ding.emit(mo_shi_xuan)

# 显示模式面板（每次打开都回到标准模式，点条目后才生效）
func xian_shi() -> void:
	mo_shi_xuan = 游戏存档.MO_SHI_BIAO_ZHUN
	if mo_shi_panel != null:
		mo_shi_panel.visible = true

# 取消：隐藏面板并通知编排层回到槽位列表，不创建存档、不写任何文件
func qu_xiao() -> void:
	if mo_shi_panel != null:
		mo_shi_panel.visible = false
	mo_shi_qu_xiao.emit()

# 给控件套用楷体字体（无字体缓存时保持默认字体）
func she_zhi_kai_ti(control: Control) -> void:
	var kai_ti = 提示弹幕.get_kai_ti_font()
	if kai_ti != null:
		control.add_theme_font_override("font", kai_ti)