extends Node
# 主界面人物选择：三英雄悬停/点击、解锁状态刷新与建档流程

# 建档成功（编排层负责隐藏人物面板、显示返回按钮并刷新槽位）
signal jian_dang_wan_cheng
# 人物面板返回（编排层负责隐藏面板、显示返回按钮并刷新槽位）
signal fan_hui_dian_ji

# 主界面根节点
var host: Node2D = null
# 存档管理节点
var json: Node = null
# 人物选择面板
var helo_xuan_ze: Control = null
var Alice: Button = null
var xuan_ge: Button = null
var cheng_gan_qi: Button = null
var Alice_idle: AnimatedSprite2D = null
var xuan_ge_idle: AnimatedSprite2D = null
var cheng_gan_qi_idle: AnimatedSprite2D = null
var fan_hui: Button = null
# 返回按钮图片
var fan_hui_normal: Texture2D = null
var fan_hui_hover: Texture2D = null
# 爱丽丝是否处于锁定状态（历史成就【救世主Ⅰ】0001 不存在时为true）
var ai_li_si_suo: bool = true
# 秤干戚是否处于锁定状态（历史成就【救世主Ⅱ】0002 不存在时为true）
var cheng_gan_qi_suo: bool = false
# 当前选中的模式（默认标准）
var mo_shi_xuan: int = 游戏存档.MO_SHI_BIAO_ZHUN
# 当前选中的存档槽位
var json_id: int = 0
# 建档中标志：防止连点重复创建存档（模式面板点击条目即生效）
var zheng_jian_zhong: bool = false

# 初始化人物选择：取节点引用并做 1行3列 布局
func chu_shi(zhu: Node2D, cun_dang: Node) -> void:
	host = zhu
	json = cun_dang
	helo_xuan_ze = host.get_node("人物选择面板")
	Alice = helo_xuan_ze.get_node("爱丽丝按钮")
	xuan_ge = helo_xuan_ze.get_node("玄戈按钮")
	cheng_gan_qi = helo_xuan_ze.get_node("秤干戚按钮")
	Alice_idle = helo_xuan_ze.get_node("爱丽丝待机")
	xuan_ge_idle = helo_xuan_ze.get_node("玄戈待机")
	cheng_gan_qi_idle = helo_xuan_ze.get_node("秤干戚待机")
	fan_hui = helo_xuan_ze.get_node("返回按钮")
	# 获取窗口大小
	var size = host.get_viewport_rect().size
	var win_x = size.x
	var win_y = size.y
	# 设置人物选择按钮位置（1行3列布局）：从左到右为玄戈、爱丽丝、秤干戚
	var an_nius_2 = [xuan_ge, Alice, cheng_gan_qi]
	var hang_shu_2 = 1  # 行数
	var lie_shu_2 = 3    # 列数
	var idle = [xuan_ge_idle, Alice_idle, cheng_gan_qi_idle]
	var helo_ming = ["玄戈", "爱丽丝", "秤干戚"]
	for i in range(an_nius_2.size()):
		var m = i % lie_shu_2
		var n = int(i / float(lie_shu_2))
		var x = (2.0 * m + 3.0) / (lie_shu_2 * 2.0 + 4.0) * win_x - 64
		var y = (2.0 * n + 3.0) / (hang_shu_2 * 2.0 + 4.0) * win_y - 64
		an_nius_2[i].position = Vector2(x, y)
		# 设置待机动画位置与按钮相同
		idle[i].position = Vector2(x + 47, y + 47)
		# 加载预定义的待机动画
		idle[i].sprite_frames = load("res://角色/人物/" + helo_ming[i] + "/" + helo_ming[i] + "动画.tres")
		idle[i].play("idle")
		idle[i].speed_scale = json.get_dong_hua_su_du()
		# 设置按钮背景
		var cao_yuan_0 = StyleBoxTexture.new()
		cao_yuan_0.texture = load("res://主界面/图片/模块0.png")
		an_nius_2[i].add_theme_stylebox_override("normal", cao_yuan_0)
		an_nius_2[i].add_theme_stylebox_override("hover", cao_yuan_0)
		an_nius_2[i].add_theme_stylebox_override("pressed", cao_yuan_0)
		an_nius_2[i].add_theme_color_override("font_hover_color", Color.BLACK)
	# 加载并设置返回按钮图片
	fan_hui_normal = load("res://主界面/图片/返回0.png")
	fan_hui_hover = load("res://主界面/图片/返回1.png")
	var fan_hui_0 = StyleBoxTexture.new()
	fan_hui_0.texture = fan_hui_normal
	var fan_hui_1 = StyleBoxTexture.new()
	fan_hui_1.texture = fan_hui_hover
	fan_hui.add_theme_stylebox_override("normal", fan_hui_0)
	fan_hui.add_theme_stylebox_override("hover", fan_hui_1)
	fan_hui.add_theme_stylebox_override("pressed", fan_hui_1)

# 记录当前槽位（由编排层在点击槽位时写入）
func she_zhi_cao_wei(idx: int) -> void:
	json_id = idx

# 记录已选模式（由编排层在模式确认后写入；非法取值按标准兜底）
func she_zhi_mo_shi(mo: int) -> void:
	mo_shi_xuan = 游戏存档.MO_SHI_BIAO_ZHUN
	if mo == 游戏存档.MO_SHI_FU_HAO:
		mo_shi_xuan = 游戏存档.MO_SHI_FU_HAO

# 点击爱丽丝
func xuan_ai_li_si() -> void:
	# 锁定状态下拦截选择，提示解锁条件，不创建存档
	if ai_li_si_suo:
		提示弹幕.wen_ben(tr("完成成就【%s】解锁英雄【%s】！") % [tr("救世主Ⅰ"), tr("爱丽丝")], 0)
		return
	C_json("爱丽丝")

# 点击玄戈
func xuan_xuan_ge() -> void:
	C_json("玄戈")

# 点击秤干戚
func xuan_cheng_gan_qi() -> void:
	if cheng_gan_qi_suo:
		提示弹幕.wen_ben(tr("完成成就【%s】解锁英雄【%s】！") % [tr("救世主Ⅱ"), tr("秤干戚")], 0)
		return
	C_json("秤干戚")

# 爱丽丝按钮悬停
func ai_li_si_hover() -> void:
	# 锁定时保持暗淡，不响应悬停高亮
	if ai_li_si_suo:
		return
	Alice.modulate = Color(0.5, 1, 2, 1)

# 爱丽丝按钮离开
func ai_li_si_exit() -> void:
	# 锁定时保持暗淡，不恢复亮色
	if ai_li_si_suo:
		return
	Alice.modulate = Color(1, 1, 1, 1)

# 玄戈按钮悬停
func xuan_ge_hover() -> void:
	xuan_ge.modulate = Color(2, 1, 0.5, 1)

# 玄戈按钮离开
func xuan_ge_exit() -> void:
	xuan_ge.modulate = Color(1, 1, 1, 1)

# 秤干戚按钮悬停
func cheng_gan_qi_hover() -> void:
	if cheng_gan_qi_suo:
		return
	cheng_gan_qi.modulate = Color(0.5, 2, 1, 1)

# 秤干戚按钮离开
func cheng_gan_qi_exit() -> void:
	if cheng_gan_qi_suo:
		return
	cheng_gan_qi.modulate = Color(1, 1, 1, 1)

# 人物面板返回按钮被点击
func fan_hui_an_niu() -> void:
	fan_hui_dian_ji.emit()

# 刷新两名需解锁英雄的状态（玄戈为初始英雄，恒可用，不参与刷新）
func upd_suo() -> void:
	upd_ai_li_si_suo()
	upd_cheng_gan_qi_suo()

# 刷新爱丽丝的解锁状态：历史成就【救世主Ⅰ】（序号0001）不存在时锁定
func upd_ai_li_si_suo() -> void:
	# 解锁依据由 has_hero_jie_suo 按历史成就实时推导（不迁移、不读当前存档英雄字段）
	ai_li_si_suo = not json.has_hero_jie_suo("爱丽丝")
	if ai_li_si_suo:
		# 锁定：按钮与待机动画一起暗淡
		Alice.modulate = Color(0.5, 0.5, 0.5, 1)
		Alice_idle.modulate = Color(0.5, 0.5, 0.5, 1)
	else:
		# 已解锁：恢复正常亮度
		Alice.modulate = Color(1, 1, 1, 1)
		Alice_idle.modulate = Color(1, 1, 1, 1)

# 刷新秤干戚的解锁状态：历史成就【救世主Ⅱ】（序号0002）不存在时锁定
func upd_cheng_gan_qi_suo() -> void:
	cheng_gan_qi_suo = not json.has_hero_jie_suo("秤干戚")
	if cheng_gan_qi_suo:
		cheng_gan_qi.modulate = Color(0.5, 0.5, 0.5, 1)
		cheng_gan_qi_idle.modulate = Color(0.5, 0.5, 0.5, 1)
	else:
		cheng_gan_qi.modulate = Color(1, 1, 1, 1)
		cheng_gan_qi_idle.modulate = Color(1, 1, 1, 1)

# 选择人物并创建存档（按所选模式写入模式标识与初始银币）
func C_json(helo_name: String) -> void:
	# 防连点：建档尚未结束时忽略后续点击
	if zheng_jian_zhong:
		return
	# 槽位已被占用时不覆盖已有存档
	if json.you_cai_dang(json_id):
		提示弹幕.wen_ben(tr("保存失败，请稍后重试"), 0)
		日志.打印("新建存档失败：槽位已被占用 槽位=" + str(json_id))
		return
	# 拼接人物场景路径并加载
	var helo_path = "res://角色/人物/" + helo_name + "/" + helo_name + ".tscn"
	var helo_tscn = load(helo_path)
	if helo_tscn == null:
		提示弹幕.wen_ben(tr("保存失败，请稍后重试"), 0)
		日志.打印("新建存档失败：角色加载失败 " + helo_path)
		return
	# 非法模式取值一律按标准模式
	if mo_shi_xuan != 游戏存档.MO_SHI_FU_HAO:
		mo_shi_xuan = 游戏存档.MO_SHI_BIAO_ZHUN
	# 实例化人物节点获取属性
	var helo = helo_tscn.instantiate()
	var chu_shi_yin_bi: int = 游戏存档.FU_HAO_CHU_SHI_YIN_BI if mo_shi_xuan == 游戏存档.MO_SHI_FU_HAO else 0
	# 创建初始存档数据
	var data = {
		"英雄": helo.get_name(),
		"等级": 1,
		"经验": 0,
		"银币": chu_shi_yin_bi,
		"进度": 1,
		"任务": [],
		"强化": [0, 0, 0, 0],
		"成就": []
	}
	data[游戏存档.MO_SHI_ZI_DUAN] = mo_shi_xuan
	# 释放临时人物节点
	helo.free()
	# 单次写入并校验结果
	zheng_jian_zhong = true
	var cg: bool = json.bao_cun(json_id, data)
	zheng_jian_zhong = false
	if not cg:
		提示弹幕.wen_ben(tr("保存失败，请稍后重试"), 0)
		日志.打印("新建存档失败：保存失败 槽位=" + str(json_id) + " 模式=" + str(mo_shi_xuan))
		return
	日志.打印("新建存档：槽位%d 模式=%d" % [json_id, mo_shi_xuan])
	# 建档完成，交回编排层隐藏面板并刷新槽位
	jian_dang_wan_cheng.emit()