extends Node
# 主界面设置界面：齿轮按钮、设置遮罩、目录与语言/音量/帧率/镜头/余烬五个子界面，以及恢复初始设置

# 设置面板开/关（编排层据此同步复看按钮显隐）
signal zhuang_tai_gai_bian(da: bool)

# 主界面根节点
var host: Node2D = null
# 存档管理节点
var json: Node = null
# 设置按钮（右上角齿轮图标）
var she_zhi_btn: TextureRect = null
# 设置面板总容器（含全屏遮罩与320×540背景）
var she_zhi_panel: Control = null
# 设置三项目录层（语言/音量/基础帧率）
var she_zhi_mu_lu: Control = null
# 语言选择子界面
var she_zhi_yu_yan: Control = null
# 设置内嵌的音量调节模块实例（其P面板即音量子界面，保持原320×180居中布局不改；不做静态类型声明以便访问脚本成员P）
var VOL_sz = null
# 设置当前所在层级：0=三项目录 1=语言 2=音量 3=基础帧率 4=镜头跟随速度（用于齿轮按钮逐级返回）
var she_zhi_ceng: int = 0
# 基础帧率子界面
var she_zhi_zhen_lv: Control = null
# 基础帧率子界面控件
var she_zhi_zl_lbl: Label = null
var she_zhi_zl_slider: HSlider = null
# 镜头跟随速度子界面
var she_zhi_jing_tou: Control = null
# 镜头跟随速度子界面控件
var she_zhi_jt_lbl: Label = null
var she_zhi_jt_slider: HSlider = null
# 余烬滤镜强度子界面与控件
var she_zhi_yu_jin: Control = null
var she_zhi_yj_lbl: Label = null
var she_zhi_yj_slider: HSlider = null
# 支持的语言列表 {code: 语言代码, ming: 显示名称}
const YU_YAN_LIE_BIAO: Array = [
	{"code": "zh_CN", "ming": "简体中文"},
	{"code": "en", "ming": "英语"},
	{"code": "zh_TW", "ming": "繁体中文"},
	{"code": "ja", "ming": "日语"},
]

# 初始化设置界面：注入依赖并创建齿轮与面板
func chu_shi(zhu: Node2D, cun_dang: Node) -> void:
	host = zhu
	json = cun_dang
	chuang_jian_she_zhi()

# 齿轮当前是否可见（公告打开/关闭时做快照）
func qu_chi_lun_ke_jian() -> bool:
	return she_zhi_btn != null and she_zhi_btn.visible

# 设置齿轮可见性
func she_chi_lun_ke_jian(ke_jian: bool) -> void:
	if she_zhi_btn != null:
		she_zhi_btn.visible = ke_jian

# 齿轮图标复位为普通状态（公告关闭时调用）
func chong_zhi_chi_lun_tu() -> void:
	if she_zhi_btn != null:
		she_zhi_btn.texture = load("res://主界面/图片/齿轮0.png")

# 创建设置齿轮按钮与设置面板（替代原来的语言按钮）
func chuang_jian_she_zhi() -> void:
	# 获取窗口大小，用于设置面板居中
	var size = host.get_viewport_rect().size
	var win_x = size.x
	var win_y = size.y
	# 齿轮按钮使用图片原始尺寸64×64，贴右上角
	she_zhi_btn = TextureRect.new()
	she_zhi_btn.texture = load("res://主界面/图片/齿轮0.png")
	she_zhi_btn.size = Vector2(64, 64)
	# 位置与项目统一的返回按钮一致（右上角，视口宽-96, 32）
	she_zhi_btn.position = Vector2(win_x - 96, 32)
	# 层级高于设置面板(1000)，保证设置打开时齿轮仍显示在最上层
	she_zhi_btn.z_index = 1001
	# 悬停图标切换在_input中按鼠标位置判定（面板开关瞬间mouse_entered/exited信号会丢失，信号方式不可靠）
	host.add_child(she_zhi_btn)
	# 设置面板总容器：只有全屏遮罩（初始隐藏，置于最上层）
	she_zhi_panel = Control.new()
	she_zhi_panel.size = Vector2(win_x, win_y)
	she_zhi_panel.visible = false
	she_zhi_panel.z_index = 1000
	# 全屏半透明遮罩（仅压暗并拦截对底层的点击，点击外部不关闭设置，返回只能点齿轮）
	var mask = ColorRect.new()
	mask.color = Color(0, 0, 0, 0.5)
	mask.anchor_right = 1.0
	mask.anchor_bottom = 1.0
	mask.mouse_filter = Control.MOUSE_FILTER_STOP
	she_zhi_panel.add_child(mask)
	# 三项目录与各子面板：各自按内容定高、屏幕居中，通过可见性切换
	she_zhi_mu_lu = C_she_zhi_mu_lu(win_x, win_y)
	she_zhi_yu_yan = C_she_zhi_yu_yan(win_x, win_y)
	she_zhi_zhen_lv = C_she_zhi_zhen_lv(win_x, win_y)
	she_zhi_jing_tou = C_she_zhi_jing_tou(win_x, win_y)
	she_zhi_yu_jin = C_she_zhi_yu_jin(win_x, win_y)
	she_zhi_yu_yan.visible = false
	she_zhi_zhen_lv.visible = false
	she_zhi_jing_tou.visible = false
	she_zhi_yu_jin.visible = false
	# 音量子界面：直接内嵌音量调节模块，其320×180面板照搬原样（屏幕居中），显隐由qie_huan_zi_jie_mian控制
	VOL_sz = load("res://音乐/音量调节.gd").new()
	VOL_sz.qian_ru = true
	she_zhi_panel.add_child(VOL_sz)
	host.add_child(she_zhi_panel)

# 齿轮按钮的点击与悬停在输入事件中直接判定（不依赖控件信号，保证设置开/关后依然生效）
func chu_li_input(event: InputEvent) -> void:
	if she_zhi_btn == null or not she_zhi_btn.visible:
		return
	# 悬停：按鼠标是否在齿轮64×64区域内切换图标
	if event is InputEventMouseMotion:
		var xuan_ting = Rect2(she_zhi_btn.position, she_zhi_btn.size).has_point(event.position)
		she_zhi_btn.texture = load("res://主界面/图片/齿轮1.png") if xuan_ting else load("res://主界面/图片/齿轮0.png")
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		# 只响应落在齿轮64×64区域内的点击
		if Rect2(she_zhi_btn.position, she_zhi_btn.size).has_point(event.position):
			# 逐级切换：关闭状态→打开设置目录；子界面→返回设置目录；目录→关闭设置
			if not she_zhi_panel.visible:
				dakai(true)
			elif she_zhi_ceng > 0:
				qie_huan_zi_jie_mian(0)
			else:
				dakai(false)
			# 标记事件已处理，避免同一点击穿透到底层遮罩或按钮
			host.get_viewport().set_input_as_handled()

# 创建条目式设置面板：标题+签名框条目列表，高度随条目数自动调整（顶部90放标题、每条64、底部留白20），屏幕居中
func C_tiao_mu_ban(biao_ti: String, tiao_mus: Array, win_x: float, win_y: float) -> Control:
	var jie = Control.new()
	var gao: int = 110 + 64 * tiao_mus.size()
	var ban_pos := Vector2((win_x - 320) / 2.0, (win_y - gao) / 2.0)
	# 面板背景：树屋同款背包背景，宽320，高度按内容计算
	var ban_bg = TextureRect.new()
	ban_bg.texture = load("res://全局/图片/背包背景.png")
	ban_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ban_bg.size = Vector2(320, gao)
	ban_bg.position = ban_pos
	jie.add_child(ban_bg)
	# 面板标题
	var lbl = Label.new()
	lbl.text = tr(biao_ti)
	lbl.size = Vector2(320, 50)
	lbl.position = ban_pos + Vector2(0, 30)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 28)
	lbl.add_theme_color_override("font_color", Color.BLACK)
	she_zhi_kai_ti(lbl)
	jie.add_child(lbl)
	# 条目列表（每项：[文本, 点击回调]）
	for i in range(tiao_mus.size()):
		C_she_zhi_tiao_mu(jie, tiao_mus[i][0], ban_pos + Vector2(20, 90 + i * 64), tiao_mus[i][1])
	she_zhi_panel.add_child(jie)
	return jie

# 创建一条签名框样式的设置条目（wei_zhi为面板内相对坐标，hui_diao为点击回调）
func C_she_zhi_tiao_mu(rong_qi: Control, wen_ben: String, wei_zhi: Vector2, hui_diao: Callable) -> void:
	# 条目背景用树屋任务同款签名框
	var tiao_mu_bg = TextureRect.new()
	tiao_mu_bg.texture = load("res://关卡/信息/签名框1.png")
	tiao_mu_bg.size = Vector2(280, 54)
	tiao_mu_bg.position = wei_zhi
	tiao_mu_bg.mouse_entered.connect(func(): tiao_mu_bg.modulate = Color(1.3, 1.3, 1.3, 1))
	tiao_mu_bg.mouse_exited.connect(func(): tiao_mu_bg.modulate = Color(1, 1, 1, 1))
	# 项目惯例：可点击图标一律用 TextureRect + gui_input
	tiao_mu_bg.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			hui_diao.call()
	)
	rong_qi.add_child(tiao_mu_bg)
	# 条目文字（居中、黑色、楷体）
	var lbl = Label.new()
	lbl.text = tr(wen_ben)
	lbl.size = Vector2(280, 54)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_color_override("font_color", Color.BLACK)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	she_zhi_kai_ti(lbl)
	tiao_mu_bg.add_child(lbl)

# 创建设置目录面板：语言/音量/基础帧率/镜头跟随速度/余烬滤镜强度（高度随条目数自动调整）
func C_she_zhi_mu_lu(win_x: float, win_y: float) -> Control:
	return C_tiao_mu_ban("设置", [
		["语言", qie_huan_zi_jie_mian.bind(1)],
		["音量", qie_huan_zi_jie_mian.bind(2)],
		["基础帧率", qie_huan_zi_jie_mian.bind(3)],
		["镜头跟随速度", qie_huan_zi_jie_mian.bind(4)],
		["余烬滤镜强度", qie_huan_zi_jie_mian.bind(5)],
		["恢复初始设置", hue_fu_chu_shi],
	], win_x, win_y)

# 创建语言子界面面板：四种语言各用一条签名框条目
func C_she_zhi_yu_yan(win_x: float, win_y: float) -> Control:
	var tiao_mus: Array = []
	for yu_yan in YU_YAN_LIE_BIAO:
		tiao_mus.append([yu_yan["ming"], _on_yu_yan_xuan_ze.bind(yu_yan["code"])])
	return C_tiao_mu_ban("语言", tiao_mus, win_x, win_y)

# 创建基础帧率子界面面板：标题 + 数值文字 + 10~60 滑块，按内容定高230
func C_she_zhi_zhen_lv(win_x: float, win_y: float) -> Control:
	var jie = Control.new()
	var ban_pos := Vector2((win_x - 320) / 2.0, (win_y - 230) / 2.0)
	var ban_bg = TextureRect.new()
	ban_bg.texture = load("res://全局/图片/背包背景.png")
	ban_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ban_bg.size = Vector2(320, 230)
	ban_bg.position = ban_pos
	jie.add_child(ban_bg)
	# 面板标题
	var tit = Label.new()
	tit.text = tr("基础帧率")
	tit.size = Vector2(320, 50)
	tit.position = ban_pos + Vector2(0, 30)
	tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tit.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tit.add_theme_font_size_override("font_size", 28)
	tit.add_theme_color_override("font_color", Color.BLACK)
	she_zhi_kai_ti(tit)
	jie.add_child(tit)
	# 当前帧率数值文字
	she_zhi_zl_lbl = Label.new()
	she_zhi_zl_lbl.position = ban_pos + Vector2(0, 100)
	she_zhi_zl_lbl.size = Vector2(320, 40)
	she_zhi_zl_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	she_zhi_zl_lbl.add_theme_font_size_override("font_size", 26)
	she_zhi_zl_lbl.add_theme_color_override("font_color", Color.BLACK)
	she_zhi_kai_ti(she_zhi_zl_lbl)
	jie.add_child(she_zhi_zl_lbl)
	# 帧率滑块（10~60，步长1）
	she_zhi_zl_slider = HSlider.new()
	she_zhi_zl_slider.position = ban_pos + Vector2(20, 165)
	she_zhi_zl_slider.size = Vector2(280, 20)
	she_zhi_zl_slider.min_value = 10
	she_zhi_zl_slider.max_value = 60
	she_zhi_zl_slider.step = 1
	she_zhi_zl_slider.tick_count = 51
	she_zhi_zl_slider.value_changed.connect(func(value):
		# 拖动即写入通用存档；主界面动画在关闭设置时统一刷新
		if json != null:
			json.set_ji_chu_zhen_lv(int(value))
		she_zhi_zl_lbl.text = tr("帧率：%d") % int(value)
	)
	jie.add_child(she_zhi_zl_slider)
	she_zhi_panel.add_child(jie)
	return jie

# 创建镜头跟随速度子界面：标题 + 说明文字 + 档位数值 + 0~6共7档滑块，按内容定高230
func C_she_zhi_jing_tou(win_x: float, win_y: float) -> Control:
	var jie = Control.new()
	var ban_pos := Vector2((win_x - 320) / 2.0, (win_y - 230) / 2.0)
	var ban_bg = TextureRect.new()
	ban_bg.texture = load("res://全局/图片/背包背景.png")
	ban_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ban_bg.size = Vector2(320, 230)
	ban_bg.position = ban_pos
	jie.add_child(ban_bg)
	# 面板标题
	var tit = Label.new()
	tit.text = tr("镜头跟随速度")
	tit.size = Vector2(320, 44)
	tit.position = ban_pos + Vector2(0, 24)
	tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tit.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tit.add_theme_font_size_override("font_size", 28)
	tit.add_theme_color_override("font_color", Color.BLACK)
	she_zhi_kai_ti(tit)
	jie.add_child(tit)
	# 说明文字：固定宽度自动换行，避免长文本超出320宽面板（翻译后长度会变化）
	var shuo = Label.new()
	shuo.text = tr("英雄移动后，画面移到中心的过渡速度")
	shuo.position = ban_pos + Vector2(20, 68)
	shuo.size = Vector2(280, 66)
	shuo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	shuo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shuo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	shuo.add_theme_font_size_override("font_size", 16)
	shuo.add_theme_color_override("font_color", Color.BLACK)
	she_zhi_kai_ti(shuo)
	jie.add_child(shuo)
	# 当前档位数值文字（0档显示「不移动」）
	she_zhi_jt_lbl = Label.new()
	she_zhi_jt_lbl.position = ban_pos + Vector2(0, 136)
	she_zhi_jt_lbl.size = Vector2(320, 32)
	she_zhi_jt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	she_zhi_jt_lbl.add_theme_font_size_override("font_size", 24)
	she_zhi_jt_lbl.add_theme_color_override("font_color", Color.BLACK)
	she_zhi_kai_ti(she_zhi_jt_lbl)
	jie.add_child(she_zhi_jt_lbl)
	# 档位滑块（0~6共7档吸附，拖动即写入通用存档）
	she_zhi_jt_slider = HSlider.new()
	she_zhi_jt_slider.position = ban_pos + Vector2(20, 180)
	she_zhi_jt_slider.size = Vector2(280, 20)
	she_zhi_jt_slider.min_value = 游戏存档.JING_TOU_SU_DU_MIN
	she_zhi_jt_slider.max_value = 游戏存档.JING_TOU_SU_DU_MAX
	she_zhi_jt_slider.step = 1
	she_zhi_jt_slider.tick_count = 游戏存档.JING_TOU_SU_DU_MAX - 游戏存档.JING_TOU_SU_DU_MIN + 1
	she_zhi_jt_slider.value_changed.connect(func(value):
		# 拖动即写入通用存档；关卡内下次移动生效
		if json != null:
			json.set_jing_tou_su_du(int(value))
		upd_jing_tou_lbl(int(value))
	)
	jie.add_child(she_zhi_jt_slider)
	she_zhi_panel.add_child(jie)
	return jie

# 创建余烬滤镜强度子界面：标题 + 数值文字 + 10~60 滑块，按内容定高230
func C_she_zhi_yu_jin(win_x: float, win_y: float) -> Control:
	var jie = Control.new()
	var ban_pos := Vector2((win_x - 320) / 2.0, (win_y - 230) / 2.0)
	var ban_bg = TextureRect.new()
	ban_bg.texture = load("res://全局/图片/背包背景.png")
	ban_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ban_bg.size = Vector2(320, 230)
	ban_bg.position = ban_pos
	jie.add_child(ban_bg)
	# 面板标题
	var tit = Label.new()
	tit.text = tr("余烬滤镜强度")
	tit.size = Vector2(320, 50)
	tit.position = ban_pos + Vector2(0, 30)
	tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tit.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tit.add_theme_font_size_override("font_size", 28)
	tit.add_theme_color_override("font_color", Color.BLACK)
	she_zhi_kai_ti(tit)
	jie.add_child(tit)
	# 当前强度数值文字（只翻译名称，数值与百分号各语言一致）
	she_zhi_yj_lbl = Label.new()
	she_zhi_yj_lbl.position = ban_pos + Vector2(0, 100)
	she_zhi_yj_lbl.size = Vector2(320, 40)
	she_zhi_yj_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	she_zhi_yj_lbl.add_theme_font_size_override("font_size", 26)
	she_zhi_yj_lbl.add_theme_color_override("font_color", Color.BLACK)
	she_zhi_kai_ti(she_zhi_yj_lbl)
	jie.add_child(she_zhi_yj_lbl)
	# 强度滑块（10~60，步长1）
	she_zhi_yj_slider = HSlider.new()
	she_zhi_yj_slider.position = ban_pos + Vector2(20, 165)
	she_zhi_yj_slider.size = Vector2(280, 20)
	she_zhi_yj_slider.min_value = 游戏存档.YU_JIN_QIANG_DU_MIN
	she_zhi_yj_slider.max_value = 游戏存档.YU_JIN_QIANG_DU_MAX
	she_zhi_yj_slider.step = 1
	she_zhi_yj_slider.tick_count = 游戏存档.YU_JIN_QIANG_DU_MAX - 游戏存档.YU_JIN_QIANG_DU_MIN + 1
	she_zhi_yj_slider.value_changed.connect(func(value):
		# 拖动即写入通用存档；关卡内遮罩下一帧自动读取
		if json != null:
			json.set_yu_jin_qiang_du(int(value))
		upd_yu_jin_lbl(int(value))
	)
	jie.add_child(she_zhi_yj_slider)
	she_zhi_panel.add_child(jie)
	return jie

# 刷新余烬滤镜强度数值文字
func upd_yu_jin_lbl(qiang: int) -> void:
	if she_zhi_yj_lbl == null or not is_instance_valid(she_zhi_yj_lbl):
		return
	she_zhi_yj_lbl.text = tr("余烬滤镜强度") + "：" + str(qiang) + "%"

# 刷新镜头跟随速度的数值文字（0档显示「不移动」，末档显示「∞像素/秒」，其余显示档位像素/秒）
func upd_jing_tou_lbl(dang: int) -> void:
	if she_zhi_jt_lbl == null or not is_instance_valid(she_zhi_jt_lbl):
		return
	if dang <= 0:
		she_zhi_jt_lbl.text = tr("镜头速度：不移动")
		return
	if dang >= 游戏存档.JING_TOU_SU_DU_MAX:
		she_zhi_jt_lbl.text = tr("镜头速度：∞像素/秒")
		return
	she_zhi_jt_lbl.text = tr("镜头速度：%d 像素/秒") % int(游戏存档.JING_TOU_SU_DU_DANG_WEI[dang])

# 给控件套用楷体字体（无字体缓存时保持默认字体）
func she_zhi_kai_ti(control: Control) -> void:
	var kai_ti = 提示弹幕.get_kai_ti_font()
	if kai_ti != null:
		control.add_theme_font_override("font", kai_ti)

# 恢复初始设置：所有设置项写回默认值并重建场景，让各界面数值与语言立即刷新
func hue_fu_chu_shi() -> void:
	if json == null:
		return
	if not json.rst_she_zhi():
		return
	提示弹幕.wen_ben("已恢复初始设置")
	# 语言可能从外语切回简体，Label 文本是一次性赋值，必须重建场景才能全部刷新
	host.get_tree().reload_current_scene()

# 打开或关闭设置面板（打开时总是回到三项目录）
func dakai(da: bool) -> void:
	if she_zhi_panel == null:
		return
	she_zhi_panel.visible = da
	if da:
		# 设置遮罩期间不显示复看按钮
		zhuang_tai_gai_bian.emit(true)
		qie_huan_zi_jie_mian(0)
		du_qu_zhen_lv()
		du_qu_jing_tou()
		du_qu_yu_jin()
	elif json != null:
		# 关闭设置回到开始界面时恢复复看按钮（槽位列表不显示）
		zhuang_tai_gai_bian.emit(false)
		# 主界面现有的存档/选角待机动画立即按新基础帧率播放
		json.shua_xin_dong_hua_su_du()

# 切换设置内的子界面并记录当前层级：0=三项目录 1=语言 2=音量 3=基础帧率 4=镜头跟随速度
func qie_huan_zi_jie_mian(n: int) -> void:
	she_zhi_ceng = n
	she_zhi_mu_lu.visible = n == 0
	she_zhi_yu_yan.visible = n == 1
	# 音量子界面即音量调节模块的P面板
	if VOL_sz != null and VOL_sz.P != null:
		VOL_sz.P.visible = n == 2
	she_zhi_zhen_lv.visible = n == 3
	she_zhi_jing_tou.visible = n == 4
	she_zhi_yu_jin.visible = n == 5

# 从通用存档读取基础帧率并同步到滑块与文字
func du_qu_zhen_lv() -> void:
	if json == null:
		return
	var zhen_lv = json.get_ji_chu_zhen_lv()
	if she_zhi_zl_slider != null:
		she_zhi_zl_slider.value = zhen_lv
	if she_zhi_zl_lbl != null:
		she_zhi_zl_lbl.text = tr("帧率：%d") % zhen_lv

# 从通用存档读取镜头跟随速度档位并同步到滑块与文字
func du_qu_jing_tou() -> void:
	if json == null:
		return
	var dang = json.get_jing_tou_su_du()
	if she_zhi_jt_slider != null:
		she_zhi_jt_slider.value = dang
	upd_jing_tou_lbl(dang)

# 从通用存档读取余烬滤镜强度并同步到滑块与文字
func du_qu_yu_jin() -> void:
	if json == null:
		return
	var qiang = json.get_yu_jin_qiang_du()
	if she_zhi_yj_slider != null:
		she_zhi_yj_slider.value = qiang
	upd_yu_jin_lbl(qiang)

# 语言选项被点击：保存到通用存档、关闭设置并重建场景让所有文本按新语言刷新
func _on_yu_yan_xuan_ze(code: String) -> void:
	json.set_yu_yan(code)
	she_zhi_panel.visible = false
	# Label 的 text 是一次性赋值，切换 locale 后需重建场景才能按新语言渲染
	host.get_tree().reload_current_scene()