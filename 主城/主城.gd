# 主城场景
extends Node2D
# 活动开关脚本（preload 静态调用，不依赖 autoload 节点是否已创建）
const 活动开关 = preload("res://全局/活动开关.gd")
# 游戏背景节点引用
@onready var xuan_guan = $选关面板
# 选关按钮节点引用
@onready var xuan_guan_btn = $选关按钮
# 主城返回按钮节点引用
@onready var fan_hui_btn = $主城返回按钮
# 返回初始状态按钮节点引用
@onready var chu_shi_btn = $返回初始状态按钮
# 树屋按钮节点引用
@onready var shu_wu_btn = $树屋按钮
# 树屋面板引用
var shu_wu: Control = null
# 道具选择界面引用
var dao_ju_xz: Control = null
# 道具选择入口按钮（图标，主城直接创建管理，不随选关面板隐藏）
var dao_ju_btn: TextureRect = null
# 背景是否已切换
var mi_wu: bool = false
# 背包引用
var BB: Control = null
# 商店引用
var shop: Control = null
# 强化引用
var QH: Control = null
# 商店NPC节点引用
@onready var npc1: Node2D = $商店NPC
# 强化NPC节点引用
@onready var npc2: Node2D = $强化NPC
# 音量调节引用
var VOL: Control = null
# 树上只留一个蝉蜕位置（可领取多个时重复点击同一个，点一次领一个）
const CHAN_TUI_XIAN_SHI_SHANG_XIAN: int = 1
# 树上蝉蜕位置（50×50显示、64×64热区，避开树屋按钮 734–982 × 200–448）
const CHAN_TUI_WEI_ZHI: Array = [
	Vector2(1000, 100),
]
# 树上蝉蜕节点（外层64×64热区，内层50×50原图）
var chan_tui_jie_dian: Array = []
# 本次结算出的可领取数
var chan_tui_ke_ling_qu: int = 0
# 当前树上应显示个数（-1表示需刷新）
var chan_tui_ying: int = -1

# 场景就绪时执行的初始化函数
func _ready() -> void:
	# 初始隐藏选关按钮
	xuan_guan_btn.modulate = Color(2,2,2,0.1)
	# 鼠标悬停时显示按钮
	xuan_guan_btn.mouse_entered.connect(func(): xuan_guan_btn.modulate = Color(2, 2, 2, 1))
	# 鼠标移出时隐藏按钮
	xuan_guan_btn.mouse_exited.connect(func(): xuan_guan_btn.modulate = Color(2,2,2,0.1))
	# 确保游戏存档节点存在
	var json = get_node("/root/游戏存档") if has_node("/root/游戏存档") else null
	if json == null:
		json = load("res://主界面/游戏存档.gd").new()
		json.name = "游戏存档"
		get_tree().root.add_child(json)
	# 读取并设置当前使用的存档槽位
	json.get_stg()
	# 实例化背包系统
	BB = load("res://全局/空间袋.gd").new()
	BB.name = "背包"
	add_child(BB)
	# 设置主城标志（用于显示出售按钮）
	BB.is_zhu_cheng(true)
	# 从存档读取背包物品并显示
	var data = json.du_qu(json.id)
	var wu_pin = data.get("背包", {})
	BB.xian_shi_wu_pin(wu_pin)
	# 实例化商店系统
	shop = load("res://全局/商店.gd").new()
	shop.name = "商店"
	add_child(shop)
	# 设置商店的NPC引用和背包引用
	shop.npc_1(npc1)
	shop.BB_2(BB)
	# 实例化强化系统
	QH = load("res://主城/强化.gd").new()
	QH.name = "强化"
	add_child(QH)
	# 设置强化的NPC引用、背包引用和商店引用
	QH.npc_1(npc2)
	QH.BB_2(BB)
	QH.shop_2(shop)
	# 设置商店对强化的引用
	shop.QH_2(QH)
	# 实例化树屋系统
	shu_wu = load("res://主城/树屋.gd").new()
	shu_wu.name = "树屋"
	add_child(shu_wu)
	# 实例化道具选择界面
	dao_ju_xz = load("res://主城/道具选择.gd").new()
	dao_ju_xz.name = "道具选择"
	add_child(dao_ju_xz)
	# 创建道具选择入口按钮（主城直接管理）
	chuang_jian_dao_ju_btn()
	# 道具选择关闭：重新显示选关面板
	dao_ju_xz.guan_bi.connect(_on_dao_ju_xz_guan_bi)
	# 实例化音量调节系统
	VOL = load("res://音乐/音量调节.gd").new()
	VOL.name = "音量调节"
	add_child(VOL)
	# 初始完全隐藏树屋按钮
	shu_wu_btn.visible = false
	# 鼠标悬停时显示按钮（变亮）
	shu_wu_btn.mouse_entered.connect(func(): shu_wu_btn.modulate = Color(2, 2, 2, 1))
	# 鼠标移出时恢复虚化效果
	shu_wu_btn.mouse_exited.connect(func(): shu_wu_btn.modulate = Color(2,2,2,0.1))
	# 预创建树上蝉蜕节点；进入主城场景时结算一次
	chuang_jian_chan_tui_jie_dian()
	jie_suan_chan_tui()
	shua_xin_chan_tui_xian_shi()

# 每帧只刷新树上蝉蜕显隐（界面打开时隐藏），不做结算、不读存档
func _process(_delta: float) -> void:
	shua_xin_chan_tui_xian_shi()

# 输入处理
func _input(_event: InputEvent) -> void:
	# C键打开/关闭背包
	if _event is InputEventKey and _event.pressed and _event.keycode == KEY_C:
		if BB != null and BB.BB_btn.visible:
			BB.btn_BB()
		return
	# 获取当前打开的界面
	var dang_qian_jie_mian = ""
	if BB != null and BB.BB_on:
		dang_qian_jie_mian = "BB"
	elif shop != null and shop.BB_on:
		dang_qian_jie_mian = "shop"
	elif QH != null and QH.QH_on:
		dang_qian_jie_mian = "QH"
	elif shu_wu != null and shu_wu.visible:
		dang_qian_jie_mian = "shu_wu"
	elif dao_ju_xz != null and dao_ju_xz.visible:
		dang_qian_jie_mian = "dao_ju"
	# 根据当前界面状态调整UI
	if dang_qian_jie_mian != "":
		# 有界面打开时，隐藏通用UI
		fan_hui_btn.visible = false
		chu_shi_btn.visible = false
		# 树屋界面不释放焦点，以便树屋按钮能正常接收点击事件
		if dang_qian_jie_mian != "shu_wu":
			get_viewport().gui_release_focus()
		# 隐藏其他两个NPC
		if npc1 != null:
			npc1.visible = (dang_qian_jie_mian == "shop")
		if npc2 != null:
			npc2.visible = (dang_qian_jie_mian == "QH")
		# 隐藏空间袋按钮（除非当前界面就是空间袋）
		if BB != null:
			BB.BB_btn.visible = (dang_qian_jie_mian == "BB")
		# 通知其他界面状态变化
		get_tree().call_group("BB_3", "BB_4", true)
	else:
		# 没有界面打开时，恢复UI
		if mi_wu and not xuan_guan.visible:
			# 迷雾背景且未显示选关面板时，显示NPC和按钮
			npc1.visible = true
			npc2.visible = true
			BB.BB_btn.visible = true
		# 选关面板打开时，强制隐藏NPC和按钮
		if xuan_guan.visible:
			npc1.visible = false
			npc2.visible = false
			BB.BB_btn.visible = false
		# 选关面板没有显示时，恢复对应的返回按钮
		if not xuan_guan.visible:
			if mi_wu:
				# 已经切换到迷雾背景，显示返回初始状态按钮
				chu_shi_btn.visible = true
				fan_hui_btn.visible = false
			else:
				# 初始状态，显示主城返回按钮
				fan_hui_btn.visible = true
				chu_shi_btn.visible = false
		# 通知其他界面状态变化
		get_tree().call_group("BB_3", "BB_4", false)
	# 检测商店NPC点击
	if npc1 != null and npc1.visible:
		if _event is InputEventMouseButton and _event.button_index == MOUSE_BUTTON_LEFT and _event.pressed:
			var mouse_pos = get_global_mouse_position()
			var npc_pos = npc1.global_position
			if mouse_pos.x >= npc_pos.x - 30 and mouse_pos.x <= npc_pos.x + 64 and mouse_pos.y >= npc_pos.y - 30 and mouse_pos.y <= npc_pos.y + 64:
				shop.btn_BB()
				return
	# 检测强化NPC点击
	if npc2 != null and npc2.visible:
		if _event is InputEventMouseButton and _event.button_index == MOUSE_BUTTON_LEFT and _event.pressed:
			var mouse_pos = get_global_mouse_position()
			var npc_pos = npc2.global_position
			if mouse_pos.x >= npc_pos.x - 30 and mouse_pos.x <= npc_pos.x + 64 and mouse_pos.y >= npc_pos.y - 30 and mouse_pos.y <= npc_pos.y + 64:
				QH.QH_On1()
				return

# 选关按钮点击事件处理
func _on_选关按钮_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_on_选关按钮_pressed()

# 根据当前模式刷新迷雾背景（仅迷雾状态mi_wu=true时生效；初始主城1背景不动）
func gen_xin_mi_wu_bei_jing() -> void:
	if not mi_wu:
		return
	var bg = get_node("游戏背景")
	var cur_mode = 0
	if has_node("/root/数据管理"):
		cur_mode = get_node("/root/数据管理").mode
	if cur_mode == 2:
		bg.texture = load("res://主城/图片/主城2.png")
	else:
		bg.texture = load("res://主城/图片/主城0.png")

# 选关按钮被按下时的回调函数
func _on_选关按钮_pressed() -> void:
	# 第一次点击：切换背景并显示弹幕
	if not mi_wu:
		mi_wu = true
		gen_xin_mi_wu_bei_jing()
		提示弹幕.wen_ben("迷雾来袭，请做好战斗准备！", 0)
		# 显示背包按钮
		BB.BB_1()
		# 隐藏主城返回按钮
		fan_hui_btn.visible = false
		# 显示返回初始状态按钮
		chu_shi_btn.visible = true
		# 显示树屋按钮（虚化效果）
		shu_wu_btn.visible = true
		shu_wu_btn.modulate = Color(2,2,2,0.1)
		# 首次进入迷雾背景：结算一次可领取数
		jie_suan_chan_tui()
		# 显示NPC
		shop.on_npc()
		QH.on_npc()
		return
	# 第二次点击：触发功能
	# 显示选关面板
	提示弹幕.wen_ben("已激活浮空岛传送阵，请选择传送关卡。",0.5)
	xuan_guan.xian_shi()
	# 显示道具选择入口按钮
	if dao_ju_btn != null:
		dao_ju_btn.visible = true
	# 隐藏选关按钮
	xuan_guan_btn.visible = false
	# 隐藏树屋按钮
	shu_wu_btn.visible = false
	# 隐藏返回初始状态按钮
	chu_shi_btn.visible = false
	# 隐藏背包按钮
	BB.BB_0()
	# 先关闭界面（如果打开）
	if shop.BB_on:
		shop.btn_BB()
	if QH != null and QH.QH_on:
		QH.QH_On1()
	# 再隐藏NPC
	shop.off_npc()
	QH.off_npc()

# 创建道具选择入口按钮（图标版：道具1/道具2.png 悬停切换，64×64原始大小，位于模式切换按钮(1000,600)右侧）
# 由主城直接创建管理，不随选关面板隐藏；z_index=1001 保证在道具选择界面(1000)之上仍可点击
func chuang_jian_dao_ju_btn() -> void:
	var dao_ju_1 = load("res://主城/图片/道具1.png")
	var dao_ju_2 = load("res://主城/图片/道具2.png")
	dao_ju_btn = TextureRect.new()
	dao_ju_btn.texture = dao_ju_1
	dao_ju_btn.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dao_ju_btn.size = Vector2(64, 64)
	dao_ju_btn.position = Vector2(1080, 600)
	dao_ju_btn.z_index = 1001 # 高于道具选择界面的 1000，保证打开道具选择后按钮仍可点击
	dao_ju_btn.visible = false # 初始隐藏，打开选关面板时显示
	# 悬停切换贴图
	dao_ju_btn.mouse_entered.connect(func(): dao_ju_btn.texture = dao_ju_2)
	dao_ju_btn.mouse_exited.connect(func(): dao_ju_btn.texture = dao_ju_1)
	# 点击切换道具选择界面开关
	dao_ju_btn.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_on_dao_ju_an_niu_pressed()
	)
	add_child(dao_ju_btn)

# 道具选择按钮：切换道具选择界面开关（已打开则关闭，未打开则打开）
func _on_dao_ju_an_niu_pressed() -> void:
	if dao_ju_xz.visible:
		# 道具选择已打开，再点一次关闭
		dao_ju_xz.guan_bi_zk()
	else:
		# 打开道具选择，选关面板隐藏但道具按钮保持显示
		xuan_guan.yin_cang()
		dao_ju_xz.open()

# 道具选择界面关闭：重新显示选关面板
func _on_dao_ju_xz_guan_bi() -> void:
	xuan_guan.xian_shi()

# 选关返回按钮被按下时的回调函数
func _on_选关返回按钮_pressed() -> void:
	# 隐藏选关面板
	xuan_guan.yin_cang()
	# 隐藏道具选择入口按钮
	if dao_ju_btn != null:
		dao_ju_btn.visible = false
	# 显示选关按钮
	xuan_guan_btn.visible = true
	# 显示树屋按钮
	shu_wu_btn.visible = true
	# 显示返回初始状态按钮
	chu_shi_btn.visible = true
	# 重新显示背包按钮
	BB.BB_1()
	# 显示NPC
	shop.on_npc()
	QH.on_npc()

# 返回初始状态按钮被按下时的回调函数
func _on_返回初始状态按钮_pressed() -> void:
	# 恢复初始背景
	var bg = get_node("游戏背景")
	bg.texture = load("res://主城/图片/主城1.png")
	# 重置mi_wu
	mi_wu = false
	# 显示主城返回按钮
	fan_hui_btn.visible = true
	# 隐藏返回初始状态按钮
	chu_shi_btn.visible = false
	# 隐藏背包按钮
	BB.BB_0()
	# 隐藏树屋按钮
	shu_wu_btn.visible = false
	# 先关闭界面（如果打开）
	if shop.BB_on:
		shop.btn_BB()
	if QH != null and QH.QH_on:
		QH.QH_On1()
	if shu_wu != null:
		shu_wu.visible = false
	# 隐藏NPC
	shop.off_npc()
	QH.off_npc()

# 树屋按钮点击事件处理
func _on_树屋按钮_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_on_树屋按钮_pressed()

# 树屋按钮被按下时的回调函数
func _on_树屋按钮_pressed() -> void:
	# 如果树屋界面已打开，关闭它
	if shu_wu != null and shu_wu.visible:
		shu_wu.visible = false
		# 恢复UI显示
		fan_hui_btn.visible = true
		BB.BB_1()
		# 显示选关按钮
		xuan_guan_btn.visible = true
		# 显示NPC（商店和强化）
		shop.on_npc()
		QH.on_npc()
		return
	# 显示树屋面板
	shu_wu.open()
	# 隐藏其他UI
	chu_shi_btn.visible = false
	BB.BB_0()
	# 隐藏选关按钮
	xuan_guan_btn.visible = false
	# 关闭其他界面
	if shop.BB_on:
		shop.btn_BB()
	if QH != null and QH.QH_on:
		QH.QH_On1()
	# 隐藏NPC（商店和强化）
	shop.off_npc()
	QH.off_npc()

# 预创建树上蝉蜕节点（外层64×64热区接收点击，内层50×50原图显示，初始隐藏）
func chuang_jian_chan_tui_jie_dian() -> void:
	var tu = load("res://全局/图片/时之蝉蜕.png")
	for wei_zhi in CHAN_TUI_WEI_ZHI:
		var re_dian = Control.new()
		re_dian.position = wei_zhi
		re_dian.size = Vector2(64, 64)
		re_dian.mouse_filter = Control.MOUSE_FILTER_STOP
		re_dian.gui_input.connect(func(event): _on_chan_tui_gui_input(event))
		var xian_shi = TextureRect.new()
		xian_shi.texture = tu
		xian_shi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		xian_shi.size = Vector2(50, 50)
		xian_shi.position = Vector2(7, 7)
		xian_shi.mouse_filter = Control.MOUSE_FILTER_IGNORE
		re_dian.add_child(xian_shi)
		re_dian.visible = false
		add_child(re_dian)
		chan_tui_jie_dian.append(re_dian)

# 结算可领取数：floor(游玩时间/3600) − 已领取数，最小0
func jie_suan_chan_tui() -> void:
	var json = get_node_or_null("/root/游戏存档")
	if json == null:
		return
	var miao = json.get_wan_shua_miao()
	var ying_de = int(floor(miao / 3600.0))
	chan_tui_ke_ling_qu = maxi(0, ying_de - json.get_chan_tui_huo_qu())
	chan_tui_ying = -1
	shua_xin_chan_tui_xian_shi()

# 当前是否有主城界面打开（界面打开时树上蝉蜕全部隐藏）
func _you_jie_mian_kai() -> bool:
	if BB != null and BB.BB_on:
		return true
	if shop != null and shop.BB_on:
		return true
	if QH != null and QH.QH_on:
		return true
	if shu_wu != null and shu_wu.visible:
		return true
	if dao_ju_xz != null and dao_ju_xz.visible:
		return true
	if xuan_guan != null and xuan_guan.visible:
		return true
	if VOL != null and VOL.is_VOL:
		return true
	return false

# 按当前应显示个数刷新树上蝉蜕（只在迷雾背景、无界面打开时显示）
func shua_xin_chan_tui_xian_shi() -> void:
	var ying = 0
	if mi_wu and not _you_jie_mian_kai():
		ying = clampi(chan_tui_ke_ling_qu, 0, CHAN_TUI_XIAN_SHI_SHANG_XIAN)
	if ying == chan_tui_ying:
		return
	chan_tui_ying = ying
	for i in range(chan_tui_jie_dian.size()):
		chan_tui_jie_dian[i].visible = i < ying

# 点击树上蝉蜕：领取1个（通用背包持有+1、获取量+1）
func _on_chan_tui_gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return
	if chan_tui_ke_ling_qu <= 0:
		return
	var json = get_node_or_null("/root/游戏存档")
	if json == null:
		return
	if not json.chan_tui_ling_qu():
		return
	chan_tui_ke_ling_qu -= 1
	chan_tui_ying = -1
	shua_xin_chan_tui_xian_shi()
	提示弹幕.wen_ben(tr("获得【时之蝉蜕】×1"), 0)

# 关卡按钮被按下时进入指定关卡
func _on_关卡按钮0_pressed() -> void:
	jin_ru_guan_kia(0)
func _on_关卡按钮1_pressed() -> void:
	jin_ru_guan_kia(1)
func _on_关卡按钮2_pressed() -> void:
	jin_ru_guan_kia(2)
func _on_关卡按钮3_pressed() -> void:
	jin_ru_guan_kia(3)
func _on_关卡按钮4_pressed() -> void:
	jin_ru_guan_kia(4)
func _on_关卡按钮5_pressed() -> void:
	jin_ru_guan_kia(5)
func _on_关卡按钮6_pressed() -> void:
	jin_ru_guan_kia(6)
func _on_关卡按钮7_pressed() -> void:
	jin_ru_guan_kia(7)
func _on_关卡按钮8_pressed() -> void:
	jin_ru_guan_kia(8)
func _on_关卡按钮9_pressed() -> void:
	jin_ru_guan_kia(9)
func _on_关卡按钮10_pressed() -> void:
	jin_ru_guan_kia(10)
func _on_关卡按钮11_pressed() -> void:
	jin_ru_guan_kia(11)
func _on_关卡按钮12_pressed() -> void:
	jin_ru_guan_kia(12)
func _on_关卡按钮13_pressed() -> void:
	jin_ru_guan_kia(13)
func _on_关卡按钮14_pressed() -> void:
	jin_ru_guan_kia(14)
func _on_关卡按钮15_pressed() -> void:
	jin_ru_guan_kia(15)
func _on_关卡按钮16_pressed() -> void:
	jin_ru_guan_kia(16)
func _on_关卡按钮17_pressed() -> void:
	jin_ru_guan_kia(17)
func _on_关卡按钮18_pressed() -> void:
	jin_ru_guan_kia(18)
func _on_关卡按钮19_pressed() -> void:
	jin_ru_guan_kia(19)
func _on_关卡按钮20_pressed() -> void:
	jin_ru_guan_kia(20)
func _on_关卡按钮21_pressed() -> void:
	jin_ru_guan_kia(21)
func _on_关卡按钮22_pressed() -> void:
	jin_ru_guan_kia(22)
func _on_关卡按钮23_pressed() -> void:
	jin_ru_guan_kia(23)
func _on_关卡按钮24_pressed() -> void:
	jin_ru_guan_kia(24)
func _on_关卡按钮25_pressed() -> void:
	jin_ru_guan_kia(25)
func _on_关卡按钮26_pressed() -> void:
	jin_ru_guan_kia(26)
func _on_关卡按钮27_pressed() -> void:
	jin_ru_guan_kia(27)
func _on_关卡按钮28_pressed() -> void:
	jin_ru_guan_kia(28)
func _on_关卡按钮29_pressed() -> void:
	jin_ru_guan_kia(29)

# 进入指定关卡的函数
func jin_ru_guan_kia(guan_kia_id: int) -> void:
	# 读取存档进度
	var json = get_node("/root/游戏存档") if has_node("/root/游戏存档") else null
	if json == null:
		json = load("res://主界面/游戏存档.gd").new()
		json.name = "游戏存档"
		get_tree().root.add_child(json)
	var stg = json.get_stg()
	var guan_num = guan_kia_id + 1
	# 获取当前模式
	var cur_mode = 0
	if has_node("/root/数据管理"):
		cur_mode = get_node("/root/数据管理").mode
	# 诛邪模式下检查关卡
	if cur_mode == 1:
		# 诛邪模式：跟其他诛邪一样按主线进度解锁（第二关为节日副本，无特殊禁用）
		# 主线n关通过，诛邪最多能打到n-1关
		if guan_num >= stg:
			提示弹幕.wen_ben("本关未开放！", 1)
			return
	elif cur_mode == 2:
		# 支线模式：主线30关全通（进度≥31）后开放「支线·1关」，之后按进度逐关开放（支线·n关需进度≥30+n）
		if 30 + guan_num > stg:
			提示弹幕.wen_ben("本关未开放！", 1)
			return
	else:
		# 主线模式：检查是否已解锁
		if guan_num > stg:
			提示弹幕.wen_ben("本关未开放！", 1)
			return
	# 检查并创建存档文件夹
	json.wen_jian_jia()
	# 将关卡ID和模式保存到数据管理节点
	if has_node("/root/数据管理"):
		var dm = get_node("/root/数据管理")
		dm.stg = guan_kia_id
		dm.zx_guan_kia_id = guan_num
	# 切换到关卡场景
	if cur_mode == 1:
		# 诛邪模式使用诛邪场景
		get_tree().change_scene_to_file("res://关卡/诛邪.tscn")
	elif cur_mode == 2:
		# 支线模式使用支线场景
		get_tree().change_scene_to_file("res://关卡/支线.tscn")
	else:
		# 主线模式使用主线场景
		get_tree().change_scene_to_file("res://关卡/关卡.tscn")
