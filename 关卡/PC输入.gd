class_name PC输入 extends Node
# 父节点引用（关卡节点）
var guan_qia: Node
# 当前移动的目标网格位置（用于动态更新）
var target_grid_x: int = -1
var target_grid_y: int = -1
# 当前正在进行的tween动画
var current_tween: Tween = null
# 战斗中拖动：按下左键后的待定起点（-1,-1 表示未按下）
var zhan_dou_tuo_dong_dai_ting = Vector2(-1, -1)
# 战斗中拖动：是否已超过阈值进入拖动
var zhan_dou_tuo_dong_zhong: bool = false
# 区分点击与拖动的最小屏幕位移
const TUO_DONG_YU_ZHI: float = 4.0

# 获取父节点引用并启用输入处理
func _ready() -> void:
	var parent = get_parent()
	# 父节点不是关卡基类时向上查找（兼容诛邪等子类场景）
	if not (parent is 关卡基类):
		parent = parent.get_parent()
	guan_qia = parent
	set_process_input(true)
	# 添加到缩放变化监听组
	add_to_group("suo_fang_group")
	# 窗口失焦时结束拖动，避免鼠标在窗口外松开后画面继续跟随
	get_window().focus_exited.connect(_zhan_dou_ting_zhi_tuo_dong)

# 根据输入类型分发到不同的处理逻辑
func _input(event: InputEvent) -> void:
	# 获取战斗系统和UI的引用
	var zhan_dou = guan_qia.zhan_dou
	var guan_ui = guan_qia.guan_ui
	# C键打开/关闭背包（不受背包打开状态限制）
	if event is InputEventKey and event.pressed and event.keycode == KEY_C:
		if guan_ui.BB != null:
			guan_ui.BB.btn_BB()
		return
	# 检查背包是否打开，如果打开则禁止其他操作
	if guan_ui.BB != null and guan_ui.BB.BB_on:
		_zhan_dou_ting_zhi_tuo_dong()
		return
	# 检查音量面板是否打开，如果打开则禁止其他操作
	if guan_ui.YL != null and guan_ui.YL.is_VOL:
		_zhan_dou_ting_zhi_tuo_dong()
		return
	# 时停中：保留缩放、任意位置拖动、右键与撤退快捷键；点格子与键盘移动不产生动作
	if 关卡基类.shi_ting_ing:
		_shi_ting_shu_ru(event)
		return
	# 获取战斗状态标志
	var zhan_dou_ing = zhan_dou.zhan_dou_ing
	var che_tui_ing = zhan_dou.che_tui_ing
	var zhan_bai = zhan_dou.zhan_bai
	# 战斗中的F键撤退（诛邪模式无撤退，禁用快捷键）
	if zhan_dou_ing and not che_tui_ing and not guan_qia.has_method("_zhu_xie_win"):
		if event is InputEventKey and event.pressed and event.keycode == KEY_F:
			guan_ui.on_che_tui()
	# 战斗中：只放行滚轮缩放与左键拖动画面，其余操作禁止
	if zhan_dou_ing:
		# 战斗开始后丢弃非战斗状态遗留的拖动起点
		guan_qia.tuo_dong = Vector2(-1, -1)
		_zhan_dou_hua_mian_kong_zhi(event)
		return
	# 战败时禁止其他操作
	if zhan_bai:
		return
	# 战斗结束后，复位战斗中遗留的拖动状态
	_zhan_dou_ting_zhi_tuo_dong()
	# 检查鼠标是否点击在GUI控件上
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse_xy = guan_qia.get_global_mouse_position()
		for child in guan_qia.get_children():
			if GUI(child, mouse_xy):
				return
	# 键盘按键处理
	if event is InputEventKey:
		if event.pressed:
			# A键向左移动人物
			if event.keycode == KEY_A:
				WSAD(guan_qia.helo_x-2,guan_qia.helo_y-1)
			# D键向右移动人物
			elif event.keycode == KEY_D:
				WSAD(guan_qia.helo_x,guan_qia.helo_y-1)
			# W键向上移动人物
			elif event.keycode == KEY_W:
				WSAD(guan_qia.helo_x-1,guan_qia.helo_y-2)
			# S键向下移动人物
			elif event.keycode == KEY_S:
				WSAD(guan_qia.helo_x-1,guan_qia.helo_y)
	# 鼠标操作统一处理
	if event is InputEventMouseButton:
		# 滚轮向上放大
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			guan_ui.suo_fang_upd(true)
		# 滚轮向下缩小
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			guan_ui.suo_fang_upd(false)
	# 鼠标拖拽游戏容器
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			var mouse_xy = guan_qia.get_local_mouse_position()
			var GZ_xy = win_xy_GZ(mouse_xy)
			# 只有点击在网格外才允许拖拽
			if GZ_xy.x < 0 or GZ_xy.y < 0:
				if event.pressed:
					# 如果画面正在移动，停止移动
					if current_tween != null and current_tween.is_valid():
						current_tween.kill()
						current_tween = null
						target_grid_x = -1
						target_grid_y = -1
					guan_qia.tuo_dong = event.position
				else:
					guan_qia.tuo_dong = Vector2(-1, -1)
	# 鼠标拖拽移动容器
	if event is InputEventMouseMotion and guan_qia.tuo_dong.x >= 0:
		guan_qia.rong_qi.position += event.position - guan_qia.tuo_dong
		guan_qia.tuo_dong = event.position
	# 鼠标点击格子处理
	if event is InputEventMouseButton:
		var mouse_xy = guan_qia.get_local_mouse_position()
		var GZ_xy = win_xy_GZ(mouse_xy)
		# 鼠标左键点击：翻开格子或触发战斗
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			LMB_1(int(GZ_xy.x), int(GZ_xy.y))
		# 鼠标右键点击：标记/取消标记/查看怪物信息
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			var click_x = int(GZ_xy.x)
			var click_y = int(GZ_xy.y)
			RMB(click_x, click_y)

# 时停期间的输入：缩放/拖动/右键照常，左键点格不移动不翻格，键盘移动不响应
func _shi_ting_shu_ru(event: InputEvent) -> void:
	# 撤退快捷键：只登记撤退意图（诛邪模式无撤退）
	if event is InputEventKey and event.pressed and event.keycode == KEY_F:
		if not guan_qia.has_method("_zhu_xie_win"):
			guan_qia.guan_ui.on_che_tui()
		return
	# 其余键位不响应
	if event is InputEventKey:
		return
	# 右键：查看信息/标记/取消标记
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		var mouse_xy = guan_qia.get_local_mouse_position()
		var GZ_xy = win_xy_GZ(mouse_xy)
		RMB(int(GZ_xy.x), int(GZ_xy.y))
		return
	# 滚轮缩放与左键拖动（含从格子起拖；单击不产生任何动作）
	_zhan_dou_hua_mian_kong_zhi(event)

# 时停开始/结束时暂停或恢复镜头跟随动画
func shi_ting_zhuang_tai(b: bool) -> void:
	if current_tween != null and current_tween.is_valid():
		if b:
			current_tween.pause()
		else:
			current_tween.play()

# 战斗中画面控制：滚轮缩放 + 任意非 UI 区域左键拖动
func _zhan_dou_hua_mian_kong_zhi(event: InputEvent) -> void:
	# 滚轮缩放（与按钮共用同一入口）
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			guan_qia.guan_ui.suo_fang_upd(true)
			return
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			guan_qia.guan_ui.suo_fang_upd(false)
			return
	# 左键按下/松开：确定拖动起止
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var mouse_xy = guan_qia.get_global_mouse_position()
			# 点在固定 UI 控件上不启动拖动
			for child in guan_qia.get_children():
				if GUI(child, mouse_xy):
					return
			# 点在随画面移动的撤退按钮上不启动拖动
			var che_tui = guan_qia.guan_ui.che_tui
			if che_tui != null and is_instance_valid(che_tui) and che_tui.visible:
				if che_tui.get_global_rect().has_point(mouse_xy):
					return
			zhan_dou_tuo_dong_dai_ting = event.position
			zhan_dou_tuo_dong_zhong = false
		else:
			_zhan_dou_ting_zhi_tuo_dong()
		return
	# 鼠标移动：超过阈值后平移画面
	if event is InputEventMouseMotion and zhan_dou_tuo_dong_dai_ting.x >= 0:
		if not zhan_dou_tuo_dong_zhong:
			if event.position.distance_to(zhan_dou_tuo_dong_dai_ting) < TUO_DONG_YU_ZHI:
				return
			zhan_dou_tuo_dong_zhong = true
			# 进入拖动时停止镜头补间，避免画面被拉回
			if current_tween != null and current_tween.is_valid():
				current_tween.kill()
			current_tween = null
			target_grid_x = -1
			target_grid_y = -1
		guan_qia.rong_qi.position += event.position - zhan_dou_tuo_dong_dai_ting
		zhan_dou_tuo_dong_dai_ting = event.position

# 结束战斗中拖动并复位状态
func _zhan_dou_ting_zhi_tuo_dong() -> void:
	zhan_dou_tuo_dong_dai_ting = Vector2(-1, -1)
	zhan_dou_tuo_dong_zhong = false

# 递归检查是否点击了任何GUI控件（包括嵌套控件）
func GUI(node: Node, mouse_xy: Vector2) -> bool:
	if node is Control and node.visible:
		# 检查当前节点是否被点击
		if node.get_global_rect().has_point(mouse_xy):
			return true
		# 递归检查所有子节点
		for child in node.get_children():
			if GUI(child, mouse_xy):
				return true
	return false

# 左键大部分功能
func LMB_1(dian_x: int, dian_y: int) -> void:
	var zhan_dou = guan_qia.zhan_dou
	# 检查格子是否有效
	if not you_xiao_GZ(dian_x, dian_y):
		return
	# 获取格子数据
	var GZ1 = guan_qia.GZ[dian_y][dian_x]
	# 已标记的格子不能翻开
	if GZ1["biao_ji"] == true:
		return
	# 点击到宝箱：移动到附近可站位置并开启宝箱
	if GZ1.get("BX", false) == true:
		# 计算移动目标位置（按单格怪物的位置顺序查找）
		var mu_biao = move_xy(dian_x, dian_y, true, false, false)
		helo_move(int(mu_biao.x), int(mu_biao.y))
		# 开启宝箱逻辑
		kai_qi_BX(dian_x, dian_y)
		return
	# 点击到NPC：移动到位置(1,2)并恢复血量
	if GZ1["NPC"] == true:
		# 人物移动
		helo_move(0, 1)
		# 检查人物是否满血
		if guan_qia.helo_hp < guan_qia.helo_shp:
			# 计算回满所需的血量
			var hp1 = guan_qia.helo_shp - guan_qia.helo_hp
			# 获取NPC剩余可恢复量
			var hp2 = GZ1["NPC_hp"]
			# 实际恢复量取两者中较小的值
			var hp3 = min(hp1, hp2)
			# 恢复人物血量
			zhan_dou.hui_fu(0, 0, hp3, true)
			# 显示治愈弹幕
			提示弹幕.wen_ben("花精灵·沙华：\"治愈术！\"", 0)
			# 刷新信息面板
			guan_qia.XX.look_helo_upd()
			# 更新NPC剩余可恢复量
			GZ1["NPC_hp"] = hp2 - hp3
			# 如果恢复量已用完，NPC消失
			if GZ1["NPC_hp"] <= 0:
				guan_qia.NPC_xiao_shi(dian_x, dian_y)
		else:
			# 满血时显示提示弹幕
			提示弹幕.wen_ben("花精灵·沙华：\"我可以为你疗伤。\"", 0)
		return
	# 点击到已翻开的花格：执行采摘（英雄瞬移到花格）
	if GZ1["fan_kai"] == true and GZ1.get("hua", false) == true:
		# 英雄瞬移到花所在格
		helo_move(dian_x, dian_y)
		var hua_id = GZ1.get("hua_id", "")
		# 1% 判定成功（randi() % 100 == 0）
		var success = (randi() % 100) == 0
		if success:
			# 紫锋特性：爱丽丝摘花不会受伤
			var mian_shang = guan_qia.helo != null and is_instance_valid(guan_qia.helo) and guan_qia.helo.get_name() == "爱丽丝"
			var shang = 0
			if not mian_shang:
				# 成功：至多 99 点非致命伤害（hp 至少剩 1）
				var max_shang = guan_qia.helo_hp - 1
				shang = min(99, max_shang)
				if shang > 0:
					guan_qia.helo_hp -= shang
					# 真伤灰色飘字（与战斗系统英雄受击同位置同写法）
					guan_qia.zhan_dou.xue_tiao_qi.piao_zi(guan_qia.helo_x - 1, guan_qia.helo_y - 1, shang, false, false, true)
			# 采摘得花进临时背包
			if hua_id != "":
				guan_qia.BB_ls[hua_id] = guan_qia.BB_ls.get(hua_id, 0) + 1
			# 提示弹幕
			if mian_shang:
				提示弹幕.wen_ben(tr("采摘到【%s】！毫发无伤。") % [tr(hua_id)], 0)
			else:
				提示弹幕.wen_ben(tr("采摘到【%s】！受到%d点伤害。") % [tr(hua_id), shang], 0)
		else:
			# 失败：恢复 1 生命（满血则不回）
			if guan_qia.helo_hp < guan_qia.helo_shp:
				guan_qia.helo_hp = min(guan_qia.helo_hp + 1, guan_qia.helo_shp)
				# 恢复绿色飘字（满血未恢复则不显示）
				guan_qia.zhan_dou.xue_tiao_qi.piao_zi(guan_qia.helo_x - 1, guan_qia.helo_y - 1, 1, true, false)
		# 无论成功失败，花消失
		GZ1["hua"] = false
		GZ1["hua_id"] = ""
		guan_qia.qi_hua.hua_xiao_shi(dian_x, dian_y)
		# 从 hua_xy 里移除
		var removed_pos = Vector2(dian_x, dian_y)
		guan_qia.qi_hua.hua_xy.erase(removed_pos)
		# 本格复原：number>0 变成数字格，number==0 变成空白格并递归展开
		var num = GZ1["number"]
		if num > 0:
			GZ1["shu_zi"] = true
			GZ1["kong_bai"] = false
			guan_qia.GZs[dian_y][dian_x].texture = guan_qia.tile_shu_zi[num - 1]
		else:
			GZ1["kong_bai"] = true
			GZ1["shu_zi"] = false
			guan_qia.GZs[dian_y][dian_x].texture = guan_qia.tile_fan_kai
			# 空白格递归展开（同翻开系统的 flood_fill 逻辑）
			guan_qia.fan_kai.flood_fill(dian_x, dian_y)
		# 重算周围怪物的花香加成（由奇花系统管理）
		guan_qia.qi_hua.hua_xiang_chong_suan_zhou_wei(dian_x, dian_y)
		# 刷新信息面板（生命变化）
		guan_qia.shu_wu_upd.emit()
		return
	# 如果点击的是已翻开的怪物格，触发战斗
	if GZ1["fan_kai"] == true and (GZ1["guai_wu"] == true or GZ1["BOSS"] == true):
		# 计算移动目标位置（移动到怪物附近的已翻开格）
		var mu_biao = move_xy(dian_x, dian_y, true, false, false)
		helo_move(int(mu_biao.x), int(mu_biao.y))
		zhan_dou.zhan_dou(dian_x, dian_y)
	else:
		# 翻开前记录格子状态
		var yi_kai = guan_qia.GZ[dian_y][dian_x]["fan_kai"] == true
		var GZ_shu_zi = guan_qia.GZ[dian_y][dian_x]["shu_zi"]
		var GZ_kong_bai = guan_qia.GZ[dian_y][dian_x]["kong_bai"]
		# 翻开格子（玩家直接点击视为踩雷）
		guan_qia.fan_kai.kai_ge_zi(dian_x, dian_y, true)
		# 计算移动目标位置
		var mu_biao = move_xy(dian_x, dian_y, yi_kai, GZ_shu_zi, GZ_kong_bai)
		# 移动人物到目标位置
		helo_move(int(mu_biao.x), int(mu_biao.y))
		# 翻开后的格子如果是怪物格，触发战斗
		if guan_qia.GZ[dian_y][dian_x]["guai_wu"] == true:
			zhan_dou.zhan_dou(dian_x, dian_y)

# 右键：标记/解除标记/查看
func RMB(x: int, y: int) -> void:
	# 检查是否点击到人物
	if x == guan_qia.helo_x - 1 and y == guan_qia.helo_y - 1:
		# 切换人物面板显示状态
		guan_qia.look_helo.visible = not guan_qia.look_helo.visible
		guan_qia.kuai_1.visible = guan_qia.look_helo.visible
		if guan_qia.look_helo.visible:
			guan_qia.XX.look_helo_upd()
		return
	# 检查坐标是否在网格范围内
	if x < 0 or x >= guan_qia.GZ_x or y < 0 or y >= guan_qia.GZ_y:
		return
	# 获取格子数据
	var GZ1 = guan_qia.GZ[y][x]
	# 点击到已翻开的怪物或BOSS
	if GZ1["fan_kai"] == true and (GZ1["guai_wu"] == true or GZ1["BOSS"] == true):
		# 如果是BOSS，找到BOSS主格位置
		var look_x = x
		var look_y = y
		if GZ1["BOSS"] == true:
			for boss_xy in guan_qia.BOSS_xy:
				var bx = int(boss_xy.x)
				var by = int(boss_xy.y)
				if x >= bx and x < bx + 2 and y >= by and y < by + 2:
					look_x = bx
					look_y = by
					break
		# 如果怪物面板已显示同一只怪物，则关闭
		if guan_qia.look_guai_wu != null and guan_qia.guai_wu_x_ing == look_x and guan_qia.guai_wu_y_ing == look_y:
			guan_qia.look_guai_wu.queue_free()
			guan_qia.look_guai_wu = null
			if guan_qia.kuai_2 != null:
				guan_qia.kuai_2.queue_free()
				guan_qia.kuai_2 = null
			guan_qia.guai_wu_x_ing = -1
			guan_qia.guai_wu_y_ing = -1
		else:
			guan_qia.XX.look(false, look_x, look_y, x, y)
	# 点击到NPC：显示NPC信息面板
	elif GZ1["NPC"] == true:
		# 如果NPC面板已显示同一个NPC，则关闭
		if guan_qia.look_guai_wu != null and guan_qia.guai_wu_x_ing == x and guan_qia.guai_wu_y_ing == y:
			guan_qia.look_guai_wu.queue_free()
			guan_qia.look_guai_wu = null
			if guan_qia.kuai_2 != null:
				guan_qia.kuai_2.queue_free()
				guan_qia.kuai_2 = null
			guan_qia.guai_wu_x_ing = -1
			guan_qia.guai_wu_y_ing = -1
		else:
			guan_qia.XX.look(false, x, y)
	# 点击到已翻开的障碍：显示障碍信息面板
	elif GZ1["fan_kai"] == true and GZ1.get("zhang_ai", false) == true:
		# 如果障碍面板已显示同一个障碍，则关闭
		if guan_qia.look_guai_wu != null and guan_qia.guai_wu_x_ing == x and guan_qia.guai_wu_y_ing == y:
			guan_qia.look_guai_wu.queue_free()
			guan_qia.look_guai_wu = null
			if guan_qia.kuai_2 != null:
				guan_qia.kuai_2.queue_free()
				guan_qia.kuai_2 = null
			guan_qia.guai_wu_x_ing = -1
			guan_qia.guai_wu_y_ing = -1
		else:
			guan_qia.XX.look(false, x, y)
	# 点击到已翻开的花：显示奇花信息面板
	elif GZ1["fan_kai"] == true and GZ1.get("hua", false) == true:
		if guan_qia.look_guai_wu != null and guan_qia.guai_wu_x_ing == x and guan_qia.guai_wu_y_ing == y:
			guan_qia.look_guai_wu.queue_free()
			guan_qia.look_guai_wu = null
			if guan_qia.kuai_2 != null:
				guan_qia.kuai_2.queue_free()
				guan_qia.kuai_2 = null
			guan_qia.guai_wu_x_ing = -1
			guan_qia.guai_wu_y_ing = -1
		else:
			guan_qia.XX.look(false, x, y)
	# 未翻开的格子：切换标记状态
	elif GZ1["fan_kai"] == false:
		if GZ1["biao_ji"] == true:
			# 取消标记
			GZ1["biao_ji"] = false
			# 障碍格子使用紫地版本的未翻开图片
			guan_qia.GZs[y][x].texture = guan_qia.tile_wei_fan_kai_zi if GZ1.get("zhang_ai", false) else guan_qia.tile_wei_fan_kai
		else:
			# 添加标记
			GZ1["biao_ji"] = true
			# 障碍格子使用紫地版本的标记图片
			guan_qia.GZs[y][x].texture = guan_qia.tile_biao_ji_zi if GZ1.get("zhang_ai", false) else guan_qia.tile_biao_ji
	# 调试信息
	var guai_wu_str = "BOSS" if GZ1.get("BOSS", false) else ("怪物" if GZ1["guai_wu"] else ("障碍" if GZ1.get("zhang_ai",false) else "空地"))
	var yi_kai_str = "已翻开" if GZ1["fan_kai"] else "未翻开"
	var biao_ji_str = "已标记" if GZ1["biao_ji"] else "未标记"
	日志.打印("(%d,%d) %s %s %s" % [x+1, y+1, yi_kai_str, biao_ji_str, guai_wu_str])

# 坐标转换：将屏幕坐标转换为网格坐标
func win_xy_GZ(xy: Vector2) -> Vector2:
	# 容器缩放比例
	var rong_qi_suo_fang = guan_qia.rong_qi.scale.x
	# 容器在屏幕中心，先减去容器位置，再除以缩放
	var rong_qi_xy = (xy - guan_qia.rong_qi.position) / rong_qi_suo_fang
	# 根据偏移量和格子大小计算网格索引
	var x = int(floor((rong_qi_xy.x - guan_qia.WG_pian_yi_x) / guan_qia.GZ_size))
	var y = int(floor((rong_qi_xy.y - guan_qia.WG_pian_yi_y) / guan_qia.GZ_size))
	# 返回有效的网格坐标
	if x >= 0 and x < guan_qia.GZ_x and y >= 0 and y < guan_qia.GZ_y:
		return Vector2(x, y)
	return Vector2(-1, -1)

# 检查坐标是否在有效网格范围内
func you_xiao_GZ(x: int, y: int) -> bool:
	# 检查是否在网格范围内
	if x < 0 or x >= guan_qia.GZ_x or y < 0 or y >= guan_qia.GZ_y:
		return false
	var GZ1 = guan_qia.GZ[y][x]
	# 已翻开可直接点击
	if GZ1["fan_kai"] == true:
		return true
	# 未翻开的格子，检查九宫格是否有数字或空白的已翻开格
	if GZ1["fan_kai"] == false:
		for ny in range(max(0, y - 1), min(guan_qia.GZ_y, y + 2)):
			for nx in range(max(0, x - 1), min(guan_qia.GZ_x, x + 2)):
				if nx == x and ny == y:
					continue
				var GZ2 = guan_qia.GZ[ny][nx]
				# 检查是否是已翻开且是数字或空白
				if GZ2["fan_kai"] == true and (GZ2["shu_zi"] == true or GZ2["kong_bai"] == true):
					return true
	return false

# 计算移动目标位置
func move_xy(x: int, y: int, GZ_fan_kai: bool, GZ_shu_zi: bool, GZ_kong_bai: bool) -> Vector2:
	# 边界检查
	if x < 0 or x >= guan_qia.GZ_x or y < 0 or y >= guan_qia.GZ_y:
		return Vector2(-1, -1)
	# 如果是BOSS，使用BOSS专用移动计算
	if guan_qia.GZ[y][x].get("BOSS", false) == true:
		return guan_qia.zhan_dou.move_xy_BOSS(x, y)
	# 调用战斗系统的移动计算
	return guan_qia.zhan_dou.move_xy(x, y, GZ_fan_kai, GZ_shu_zi, GZ_kong_bai)

# 键盘上下左右移动人物
func WSAD(dian_x: int, dian_y: int) -> void:
	if not you_xiao_GZ(dian_x, dian_y):
		return
	LMB_1(dian_x, dian_y)

# 人物移动
func helo_move(x: int, y: int) -> void:
	if guan_qia.helo == null:
		return
	# 记录目标网格位置（用于缩放变化时重新计算）
	target_grid_x = x
	target_grid_y = y
	# 更新人物位置记录
	guan_qia.helo_x = x + 1
	guan_qia.helo_y = y + 1
	# 计算格子中心位置
	var GZ_z = guan_qia.GZ_zhong(x, y)
	# 人物偏移
	guan_qia.helo.position = Vector2(GZ_z.x + guan_qia.role_pian_yi_x, GZ_z.y - guan_qia.role_pian_yi_y)
	# 血条位置（血条显示逻辑在血条飘字.gd）
	if guan_qia.zhan_dou.xue_tiao_qi != null and guan_qia.zhan_dou.xue_tiao_qi.xue_tiao_0 != null:
		guan_qia.zhan_dou.xue_tiao_qi.xue_tiao_0.position = Vector2(GZ_z.x - guan_qia.zhan_dou.xue_tiao_qi.xue_tiao_0.size.x / 2, GZ_z.y - 74)
		# 血条层级 = 人物层级 + 1，确保角色变大时血条仍显示在角色之上
		guan_qia.zhan_dou.xue_tiao_qi.xue_tiao_0.z_index = (guan_qia.GZ_x - x) + y * guan_qia.GZ_y + 1
	# 人物层级
	guan_qia.helo.z_index = (guan_qia.GZ_x - x) + y * guan_qia.GZ_y
	# 重新播放待机动画
	if guan_qia.helo.has_method("play_idle"):
		guan_qia.helo.play_idle(true)
	# 更新人物面板
	if guan_qia.look_helo != null and guan_qia.look_helo.visible:
		guan_qia.kuai_1.visible = true
		guan_qia.XX.look_helo_upd()
	# 容器跟随人物移动，保持人物在屏幕中心
	rong_qi_move_to_center(GZ_z)

# 容器移动到人物居中位置（速度取通用存档「镜头跟随速度」档位，0档=画面完全不移动，末档=当帧直接居中）
func rong_qi_move_to_center(GZ_z: Vector2) -> void:
	var suo_fang = guan_qia.rong_qi.scale.x
	# 档位与档位数值（像素/秒），无存档节点时按默认档位兜底
	var dang: int = 游戏存档.JING_TOU_SU_DU_MO_REN
	var dang_wei = float(游戏存档.JING_TOU_SU_DU_DANG_WEI[游戏存档.JING_TOU_SU_DU_MO_REN])
	var json = get_node_or_null("/root/游戏存档")
	if json != null and json.has_method("get_jing_tou_su_du"):
		dang = json.get_jing_tou_su_du()
		dang_wei = json.get_jing_tou_su_du_zhi()
	# 末档「∞像素/秒」：当帧直接居中，不参与距离÷速度的时长计算
	if dang >= 游戏存档.JING_TOU_SU_DU_MAX:
		if current_tween != null and current_tween.is_valid():
			current_tween.kill()
		current_tween = null
		target_grid_x = -1
		target_grid_y = -1
		guan_qia.rong_qi.position = guan_qia.get_viewport_rect().size / 2 - GZ_z * suo_fang
		return
	# 实际速度 = 档位值 × 当前缩放（保持原倍率方案，诛邪317%等放大档位同样更快）
	var speed = dang_wei * suo_fang
	# 0档：不做补间，同时清理可能残留的动画与目标位置，避免容器卡在中间位置
	if speed <= 0.0:
		if current_tween != null and current_tween.is_valid():
			current_tween.kill()
		current_tween = null
		target_grid_x = -1
		target_grid_y = -1
		return
	# 使用视口大小
	var viewport_size = guan_qia.get_viewport_rect().size
	var mu_biao = viewport_size / 2 - GZ_z * suo_fang
	# 计算移动距离和时间
	var distance = guan_qia.rong_qi.position.distance_to(mu_biao)
	var duration = distance / speed
	# 如果正在移动，先停止当前动画
	if current_tween != null and current_tween.is_valid():
		current_tween.kill()
	# 创建新的动画
	current_tween = guan_qia.create_tween()
	current_tween.tween_property(guan_qia.rong_qi, "position", mu_biao, duration).set_trans(Tween.TRANS_SINE)
	# 动画完成后重置目标位置
	current_tween.finished.connect(func():
		target_grid_x = -1
		target_grid_y = -1
		current_tween = null
	)

# 缩放变化时重新计算居中位置
func on_suo_fang_changed() -> void:
	if target_grid_x >= 0 and guan_qia.helo != null:
		# 根据目标位置重新计算格子中心
		var GZ_z = guan_qia.GZ_zhong(target_grid_x, target_grid_y)
		rong_qi_move_to_center(GZ_z)

# 缩放处理
func suo_fang_ing() -> float:
	return guan_qia.rong_qi.scale.x

# 容器居中
func rong_qi_ju_zhong() -> void:
	var mu_biao = guan_qia.get_viewport_rect().size / 2
	var tween = guan_qia.create_tween()
	tween.tween_property(guan_qia.rong_qi, "position", mu_biao, 1).set_trans(Tween.TRANS_SINE)

# 开启宝箱
func kai_qi_BX(x: int, y: int) -> void:
	var GZ1 = guan_qia.GZ[y][x]
	# 检查宝箱是否存在
	if not GZ1.get("BX", false):
		return
	# 获取宝箱名称
	var BX_id = GZ1.get("BX_id", "")
	# 获取开启次数
	var kao_ci = GZ1.get("BX_n", 0)
	# 判断是否是首次开启
	var is_first = kao_ci == 0
	# 如果不是首次开启，需要消耗已携带的钥匙
	if not is_first:
		# 检查是否携带了可用的钥匙
		if not 掉落物.you_yao_shi(guan_qia):
			提示弹幕.wen_ben("需要携带钥匙才能继续开启宝箱！", 0)
			return
		# 消耗钥匙
		if not 掉落物.add_yao_shi(guan_qia):
			提示弹幕.wen_ben("你遇上BUG了，快去通知作者！", 0)
			return
		# 刷新道具栏（钥匙数量可能减少至0）
		if guan_qia.guan_ui != null:
			guan_qia.guan_ui.dao_ju_upd()
	# 计算掉落物品
	var diao_luo_ing = 掉落物.diao_luo_wu_2(guan_qia, BX_id, is_first)
	# 在背包中显示掉落的物品
	guan_qia.get_node("背包").xian_shi_wu_pin(guan_qia.BB_ls)
	# 判断是否通关（怪物数量为0），通关后继续游戏时需要保存物品到存档
	if guan_qia.guai_wu_xian == 0 and diao_luo_ing.size() > 0:
		# 获取存档节点
		var json = get_node("/root/游戏存档")
		# 读取当前存档数据
		var data = json.du_qu(guan_qia.json_id)
		# 获取当前存档中的背包物品
		var wu_pin = data.get("背包", {})
		# 遍历这次获得的物品，添加到存档
		for wu_ming in diao_luo_ing:
			wu_pin[wu_ming] = wu_pin.get(wu_ming, 0) + diao_luo_ing[wu_ming]
		# 更新存档中的背包数据
		data["背包"] = wu_pin
		# 保存到文件
		json.bao_cun(guan_qia.json_id, data)
	# 更新开启次数
	GZ1["BX_n"] = kao_ci + 1
	# 显示获得物品弹幕
	if diao_luo_ing.size() > 0:
		for wu_ming in diao_luo_ing:
			var n = diao_luo_ing[wu_ming]
			# 根据开启次数显示不同提示
			var ti_shi = ""
			if kao_ci == 0:
				ti_shi = tr("免费开启获得【%s】×%d！") % [tr(wu_ming), n]
			else:
				ti_shi = tr("第%d次消耗钥匙获得【%s】×%d！") % [kao_ci, tr(wu_ming), n]
			提示弹幕.wen_ben(ti_shi, 0)
	else:
		提示弹幕.wen_ben("不够好运，没能获得宝物！", 0)
