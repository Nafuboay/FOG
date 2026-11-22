extends Node
# 主界面存档槽位：15 个槽位的布局、配色、内容刷新与点击分发

# 槽位被点击（编排层负责读档/切场景/弹模式面板）
signal cao_wei_dian_ji(idx: int)
# 删除按钮被点击（编排层负责弹二次确认）
signal shan_chu_dian_ji(idx: int)

# 主界面根节点（UI 挂在它下面，保持原有节点路径与层级）
var host: Node2D = null
# 存档管理节点
var json: Node = null
# 存档槽位按钮数组（在 chu_shi 中按节点名动态获取）
var an_nius: Array = []
# 存档槽位删除按钮数组
var shan_chus: Array = []
# 存档槽位待机动画数组
var json_idles: Array = []
# 存档数量
const cao_wei: int = 15
# 每个存档槽位的颜色码（三位数字，每位0/1/2对应RGB的0/128/255）
const yan_se_mas: Array = ["200", "210", "220", "120", "020", "021", "022", "012", "002", "102", "202", "201", "222", "111", "000"]
# 颜色码单值到modulate通道值的映射
# modulate是乘法混合：值<1压暗、=1原色、>1提亮
# 0→0.25（深灰，避免全黑遮挡背景），1→0.6（中间调），2→1.2（提亮，使白色可见）
const yan_se_zhi: Array = [0.2, 0.6, 1.2]

# 将三位颜色码转为Color对象
func yan_se_ma_to_color(ma: String) -> Color:
	return Color(yan_se_zhi[int(ma[0])], yan_se_zhi[int(ma[1])], yan_se_zhi[int(ma[2])], 1.0)

# 初始化槽位按钮：收集节点、写样式、算 3行5列 布局并连接悬停/点击
func chu_shi(zhu: Node2D, cun_dang: Node) -> void:
	host = zhu
	json = cun_dang
	# 按节点名收集存档按钮、删除按钮、待机动画
	for i in range(cao_wei):
		an_nius.append(host.get_node("存档按钮" + str(i)))
		shan_chus.append(host.get_node("删除按钮" + str(i)))
		json_idles.append(host.get_node("存档待机" + str(i)))
	# 默认隐藏存档按钮
	for btn in an_nius:
		btn.visible = false
	for s in json_idles:
		s.visible = false
	# 获取窗口大小（提前定义以便在后续代码中使用）
	var size = host.get_viewport_rect().size
	var win_x = size.x
	var win_y = size.y
	# 计算按钮位置（3行5列布局）
	var hang_shu_1 = 3  # 行数
	var lie_shu_1 = 5   # 列数
	for i in range(cao_wei):
		var m = i % lie_shu_1
		var n = int(i / float(lie_shu_1))
		var x = (2.0 * m + 3.0) / (lie_shu_1 * 2.0 + 4.0) * win_x - 64
		var y = (2.0 * n + 3.0) / (hang_shu_1 * 2.0 + 4.0) * win_y - 64
		an_nius[i].position = Vector2(x, y)
		# 设置存档待机动画位置
		json_idles[i].position = Vector2(x + 47, y + 47)
		var cao_yuan_0 = StyleBoxTexture.new()
		cao_yuan_0.texture = load("res://主界面/图片/模块0.png")
		an_nius[i].add_theme_stylebox_override("normal", cao_yuan_0)
		an_nius[i].add_theme_stylebox_override("hover", cao_yuan_0)
		an_nius[i].add_theme_stylebox_override("pressed", cao_yuan_0)
		an_nius[i].add_theme_color_override("font_hover_color", Color.BLACK)
		# 程序化连接存档按钮的悬停/离开/点击信号
		an_nius[i].mouse_entered.connect(_on_cao_wei_hover.bind(i))
		an_nius[i].mouse_exited.connect(_on_cao_wei_exit.bind(i))
		an_nius[i].pressed.connect(_on_cao_wei_dian_ji.bind(i))

# 初始化删除按钮：设置尺寸、3行5列 布局与两态图片，连接点击信号
func chu_shi_shan_chu() -> void:
	# 获取窗口大小
	var size = host.get_viewport_rect().size
	var win_x = size.x
	var win_y = size.y
	# 加载删除按钮图片
	var shan_chu_normal: Texture2D = load("res://主界面/图片/×号0.png")
	var shan_chu_hover: Texture2D = load("res://主界面/图片/×号1.png")
	# 设置删除按钮图片和位置
	var hang_shu_3 = 3  # 行数
	var lie_shu_3 = 5    # 列数
	for i in range(shan_chus.size()):
		shan_chus[i].custom_minimum_size = Vector2(32, 32)
		var m = i % lie_shu_3
		var n = int(i / float(lie_shu_3))
		var x = (2.0 * m + 3.0) / (lie_shu_3 * 2.0 + 4.0) * win_x + 40
		var y = (2.0 * n + 3.0) / (hang_shu_3 * 2.0 + 4.0) * win_y - 72
		shan_chus[i].position = Vector2(x, y)
		var shan_chu_00 = StyleBoxTexture.new()
		shan_chu_00.texture = shan_chu_normal
		var shan_chu_11 = StyleBoxTexture.new()
		shan_chu_11.texture = shan_chu_hover
		shan_chus[i].add_theme_stylebox_override("normal", shan_chu_00)
		shan_chus[i].add_theme_stylebox_override("hover", shan_chu_11)
		shan_chus[i].add_theme_stylebox_override("pressed", shan_chu_11)
		# 程序化连接删除按钮的点击信号
		shan_chus[i].pressed.connect(_on_shan_chu.bind(i))

# 存档槽位悬停：应用该槽位对应的颜色
func _on_cao_wei_hover(idx: int) -> void:
	an_nius[idx].modulate = yan_se_ma_to_color(yan_se_mas[idx])

# 存档槽位离开：恢复原始图片色（无滤镜）
func _on_cao_wei_exit(idx: int) -> void:
	an_nius[idx].modulate = Color(1, 1, 1, 1)

# 存档槽位点击：转交编排层处理
func _on_cao_wei_dian_ji(idx: int) -> void:
	cao_wei_dian_ji.emit(idx)

# 删除按钮点击：转交编排层弹二次确认
func _on_shan_chu(idx: int) -> void:
	shan_chu_dian_ji.emit(idx)

# 刷新存档按钮显示状态
func upd() -> void:
	for btn in an_nius:
		btn.visible = true
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	for i in range(cao_wei):
		if json.you_cai_dang(i):
			var data = json.du_qu(i)
			var lv = data.get("等级", 1)
			# 富豪模式复用本次已读取的 data 判定，不额外读档
			if 游戏存档.mo_shi_biao_zhi_of(data) == 游戏存档.MO_SHI_FU_HAO:
				an_nius[i].text = "   %d\n\n\n\n  %s" % [i + 1, tr("富豪Lv.%d") % lv]
			else:
				an_nius[i].text = "   %d\n\n\n\n    Lv.%d" % [i + 1, lv]
			shan_chus[i].visible = true
			# 显示待机动画（英雄名无效时跳过，避免加载失败）
			var ming_zi = data.get("英雄", "")
			var dong_hua = load("res://角色/人物/" + ming_zi + "/" + ming_zi + "动画.tres")
			if dong_hua != null:
				json_idles[i].sprite_frames = dong_hua
				json_idles[i].visible = true
				json_idles[i].play("idle")
				json_idles[i].speed_scale = json.get_dong_hua_su_du()
		else:
			an_nius[i].text = "   %d\n\n\n\n\n" % (i + 1)
			# 隐藏删除按钮
			shan_chus[i].visible = false
			# 隐藏待机动画
			json_idles[i].visible = false

# 一次性隐藏全部槽位按钮、删除按钮与待机动画
func quan_bu_yin_cang() -> void:
	for btn in an_nius:
		btn.visible = false
	for btn in shan_chus:
		btn.visible = false
	for s in json_idles:
		s.visible = false