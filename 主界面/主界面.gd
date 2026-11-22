extends Node2D
# 主界面编排层：场景初始化、面板显隐调度、开始按钮、二次确认、返回与切场景

# 面板组件脚本
const 设置界面_SCRIPT = preload("res://主界面/设置界面.gd")
const 存档槽位_SCRIPT = preload("res://主界面/存档槽位.gd")
const 人物选择_SCRIPT = preload("res://主界面/人物选择.gd")
const 模式选择面板_SCRIPT = preload("res://主界面/模式选择面板.gd")
const 公告控制_SCRIPT = preload("res://主界面/公告控制.gd")

# 按钮节点引用
@onready var an_niu = $按钮
@onready var bg = $游戏开始0
# 按钮普通状态图片
var an_niu_normal: Texture2D
# 按钮悬停状态图片
var an_niu_hover: Texture2D
# 人物选择面板
@onready var helo_xuan_ze = $人物选择面板
# 二次确定面板
@onready var er_ci = $二次确定
@onready var que_ding = $二次确定/确定按钮
@onready var qu_xiao = $二次确定/取消按钮
# 存档返回按钮
var json_fan_hui: Button
# 存档管理脚本引用
var json: Node
# 当前选中的存档槽位
var json_id: int = 0

# 面板组件实例
var she_zhi = null
var cun_dang = null
var ren_wu = null
var mo_shi = null
var gong_gao = null

# 初始化主界面：加载资源、创建全局存档节点与各面板组件
func _ready() -> void:
	# 预加载内置字体，避免首次打开界面时解析字形造成卡顿
	提示弹幕.get_kai_ti_font()
	# 加载按钮普通状态图片
	an_niu_normal = load("res://主界面/图片/游戏开始1.png")
	# 加载按钮悬停状态图片
	an_niu_hover = load("res://主界面/图片/游戏开始2.png")
	# 加载确定按钮图片
	var que_ding_normal = StyleBoxTexture.new()
	que_ding_normal.texture = load("res://主界面/图片/确定0.png")
	var que_ding_hover = StyleBoxTexture.new()
	que_ding_hover.texture = load("res://主界面/图片/确定1.png")
	que_ding.add_theme_stylebox_override("normal", que_ding_normal)
	que_ding.add_theme_stylebox_override("hover", que_ding_hover)
	que_ding.add_theme_stylebox_override("pressed", que_ding_hover)
	# 加载取消按钮图片
	var qu_xiao_normal = StyleBoxTexture.new()
	qu_xiao_normal.texture = load("res://主界面/图片/取消0.png")
	var qu_xiao_hover = StyleBoxTexture.new()
	qu_xiao_hover.texture = load("res://主界面/图片/取消1.png")
	qu_xiao.add_theme_stylebox_override("normal", qu_xiao_normal)
	qu_xiao.add_theme_stylebox_override("hover", qu_xiao_hover)
	qu_xiao.add_theme_stylebox_override("pressed", qu_xiao_hover)
	# 创建存档返回按钮
	json_fan_hui = Button.new()
	json_fan_hui.set_script(load("res://主界面/返回按钮.gd"))
	json_fan_hui.visible = false
	json_fan_hui.fan_hui.connect(on_json_fan_hui)
	add_child(json_fan_hui)
	# 检查是否已有存档节点，没有则创建
	if not has_node("/root/游戏存档"):
		# 加载存档管理脚本并创建新节点
		json = load("res://主界面/游戏存档.gd").new()
		# 必须命名为"游戏存档"：全局统一通过/root/游戏存档路径访问，缺名会导致按路径查找永远失败
		json.name = "游戏存档"
		# 将节点添加到根节点下（全局单例）
		get_tree().root.call_deferred("add_child", json)
	else:
		# 已有存档节点，直接获取
		json = get_node("/root/游戏存档")
	# 创建存档槽位面板（15 个槽位的布局、配色与点击分发）
	cun_dang = 存档槽位_SCRIPT.new()
	cun_dang.name = "存档槽位"
	add_child(cun_dang)
	cun_dang.chu_shi(self, json)
	cun_dang.cao_wei_dian_ji.connect(dian_ji)
	cun_dang.shan_chu_dian_ji.connect(shan_chu_an_niu)
	# 创建人物选择面板（三英雄布局、锁定状态与建档流程）
	ren_wu = 人物选择_SCRIPT.new()
	ren_wu.name = "人物选择"
	add_child(ren_wu)
	ren_wu.chu_shi(self, json)
	ren_wu.jian_dang_wan_cheng.connect(_ren_wu_jian_dang_wan_cheng)
	ren_wu.fan_hui_dian_ji.connect(_ren_wu_fan_hui)
	# 初始化存档槽位删除按钮
	cun_dang.chu_shi_shan_chu()
	# 创建设置按钮与设置面板
	she_zhi = 设置界面_SCRIPT.new()
	she_zhi.name = "设置界面"
	add_child(she_zhi)
	she_zhi.zhuang_tai_gai_bian.connect(_she_zhi_zhuang_tai)
	she_zhi.chu_shi(self, json)
	# 创建存档模式选择面板（初始隐藏）
	mo_shi = 模式选择面板_SCRIPT.new()
	mo_shi.name = "模式选择面板"
	add_child(mo_shi)
	mo_shi.mo_shi_que_ding.connect(_mo_shi_que_ding)
	mo_shi.mo_shi_qu_xiao.connect(_mo_shi_qu_xiao)
	mo_shi.chu_shi(self)
	# 创建公告控制与复看按钮（设置齿轮正下方）
	gong_gao = 公告控制_SCRIPT.new()
	gong_gao.name = "公告控制"
	add_child(gong_gao)
	gong_gao.chu_shi(self, json, she_zhi, json_fan_hui, an_niu, bg, an_niu_normal)

# 齿轮按钮的输入判定转交设置界面（公告打开期间由 _input 统一拦截）
func _input(event: InputEvent) -> void:
	# 公告打开期间拦截齿轮的悬停/点击，只允许操作公告框
	if gong_gao != null and gong_gao.qu_kuang() != null:
		return
	if she_zhi == null:
		return
	she_zhi.chu_li_input(event)

# 设置面板开/关：同步复看按钮显隐（槽位列表不显示）
func _she_zhi_zhuang_tai(da: bool) -> void:
	if da:
		# 设置遮罩期间不显示复看按钮
		gong_gao.she_fu_kan_ke_jian(false)
	elif an_niu.visible:
		# 关闭设置回到开始界面时恢复复看按钮
		gong_gao.she_fu_kan_ke_jian(true)

# 模式确认：记录选择并进入人物选择
func _mo_shi_que_ding(mo: int) -> void:
	ren_wu.she_zhi_mo_shi(mo)
	helo_xuan_ze.visible = true
	# 进入人物面板时刷新英雄锁定状态
	ren_wu.upd_suo()

# 模式面板取消：回到槽位列表，不创建存档、不写任何文件
func _mo_shi_qu_xiao() -> void:
	json_fan_hui.visible = true
	cun_dang.upd()

# 建档完成：隐藏人物面板、显示存档返回按钮并刷新槽位
func _ren_wu_jian_dang_wan_cheng() -> void:
	helo_xuan_ze.visible = false
	json_fan_hui.visible = true
	cun_dang.upd()

# 人物面板返回：隐藏人物面板、显示存档返回按钮并刷新槽位
func _ren_wu_fan_hui() -> void:
	helo_xuan_ze.visible = false
	json_fan_hui.visible = true
	cun_dang.upd()

# 当鼠标移动到按钮上时，显示悬停图片并将画面调亮
func _on_mouse_entered() -> void:
	# 公告打开期间开始按钮不高亮
	if gong_gao.qu_kuang() != null:
		return
	an_niu.texture = an_niu_hover
	bg.modulate = Color(2, 2, 2, 1)

# 当鼠标离开按钮时，恢复普通图片和正常亮度
func _on_mouse_exited() -> void:
	# 公告打开期间开始按钮不高亮
	if gong_gao.qu_kuang() != null:
		return
	an_niu.texture = an_niu_normal
	bg.modulate = Color(1, 1, 1, 1)

# 当点击开始游戏按钮，显示遮挡层和存档按钮
func _on_button_input(_viewport, event, _shape_idx):
	# 公告打开期间点击开始按钮无效
	if gong_gao.qu_kuang() != null:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			# 隐藏开始游戏按钮
			an_niu.visible = false
			# 显示存档返回按钮
			json_fan_hui.visible = true
			# 隐藏设置齿轮按钮（如果设置面板开着也一并关闭）
			she_zhi.dakai(false)
			she_zhi.she_chi_lun_ke_jian(false)
			# 进入槽位列表后不显示复看按钮
			gong_gao.she_fu_kan_ke_jian(false)
			cun_dang.upd()
			# 槽位列表刷新完成后，同帧压上公告（版本未读或本版本首次进入时）
			gong_gao.kai(true)

# 记录选中的槽位号，保存到临时文件，然后根据是否有存档决定下一步操作
func dian_ji(dang_wei: int) -> void:
	# 记录当前选中的存档槽位编号
	json_id = dang_wei
	ren_wu.she_zhi_cao_wei(dang_wei)
	# 检查并创建存档文件夹
	json.wen_jian_jia()
	# 保存槽位号到数据管理节点
	if has_node("/root/数据管理"):
		get_node("/root/数据管理").json = dang_wei
	# 检查该槽位是否有存档
	if json.you_cai_dang(dang_wei):
		# 读取存档数据检查是否缺少字段
		var data = json.du_qu(dang_wei)
		# 检测并修正等级（根据经验值）
		json.chk_lv(data)
		# 检查名字字段
		if not data.has("英雄"):
			data["英雄"] = ""
		# 检查等级字段
		if not data.has("等级"):
			data["等级"] = 1
		# 检查经验字段
		if not data.has("经验"):
			data["经验"] = 0
		# 检查银币字段
		if not data.has("银币"):
			data["银币"] = 0
		# 检查进度字段
		if not data.has("进度"):
			data["进度"] = 1
		# 检查任务字段（已领取任务序号清单，字段不存在或旧格式整数时建空数组）
		if not data.has("任务") or not data["任务"] is Array:
			data["任务"] = []
		# 检查强化字段（按第1~4件装备位的等级数组；旧字典格式存档直接重置）
		if not data.has("强化") or not data["强化"] is Array:
			data["强化"] = [0, 0, 0, 0]
		# 检查成就字段（已领取成就序号清单，字段不存在时建空数组）
		if not data.has("成就") or not data["成就"] is Array:
			data["成就"] = []
		# 检查模式标识字段（旧档缺失时补标准模式；已存在但为非法值时保持原样，读取侧按标准处理）
		if not data.has(游戏存档.MO_SHI_ZI_DUAN):
			data[游戏存档.MO_SHI_ZI_DUAN] = 游戏存档.MO_SHI_BIAO_ZHUN
		# 保存
		json.bao_cun(dang_wei, data)
		# 保存当前存档ID到游戏存档节点
		json.id = dang_wei
		# 将游戏存档节点移到root下，使其在切换场景后继续存在
		if json.get_parent() != get_tree().root:
			get_tree().root.add_child(json)
		# 切换场景前先恢复总线音量：主城背景音乐在场景实例化时即autoplay，
		# 若等音量调节节点_ready再设置，音乐会先以默认0dB响一瞬后才变成设置值
		var yue_liang_bus = AudioServer.get_bus_index("Master")
		# 音量设置存在通用存档里，所有档共用
		var ty_data = json.du_qu_ty()
		if int(ty_data.get("静音", 0)) == 1:
			# 静音状态直接压到-80dB，与音量调节.gd的静音处理一致
			AudioServer.set_bus_volume_db(yue_liang_bus, -80)
		else:
			AudioServer.set_bus_volume_db(yue_liang_bus, clampi(int(ty_data.get("分贝", -40)), -80, 0))
		# 已有存档，进入主城
		get_tree().change_scene_to_file("res://主城/主城.tscn")
	else:
		# 隐藏所有存档按钮和删除按钮
		cun_dang.quan_bu_yin_cang()
		# 隐藏存档返回按钮
		json_fan_hui.visible = false
		# 先选择存档模式，确认后才进入人物选择（英雄锁定态在确认时刷新）
		mo_shi.xian_shi()

# 删除按钮点击处理
func shan_chu_an_niu(dang_wei: int) -> void:
	json_id = dang_wei
	ren_wu.she_zhi_cao_wei(dang_wei)
	# 隐藏存档返回按钮
	json_fan_hui.visible = false
	# 隐藏存档按钮和删除按钮
	cun_dang.quan_bu_yin_cang()
	# 显示确定面板
	er_ci.visible = true

# 点击确定按钮
func _on_确定按钮_input() -> void:
	# 删除存档文件
	json.shan_chu(json_id)
	# 隐藏确定面板
	er_ci.visible = false
	# 显示存档返回按钮
	json_fan_hui.visible = true
	# 刷新存档按钮显示
	cun_dang.upd()

# 点击取消按钮
func _on_取消按钮_input() -> void:
	# 隐藏确定面板
	er_ci.visible = false
	# 显示存档返回按钮
	json_fan_hui.visible = true
	# 刷新存档按钮显示
	cun_dang.upd()

# 存档返回按钮被点击
func on_json_fan_hui() -> void:
	# 隐藏存档返回按钮
	json_fan_hui.visible = false
	# 隐藏存档按钮和删除按钮
	cun_dang.quan_bu_yin_cang()
	# 显示开始游戏按钮
	an_niu.visible = true
	# 恢复显示设置齿轮按钮
	she_zhi.she_chi_lun_ke_jian(true)
	# 恢复显示公告复看按钮
	gong_gao.she_fu_kan_ke_jian(true)

# 点击爱丽丝
func _on_爱丽丝按钮_input() -> void:
	ren_wu.xuan_ai_li_si()

# 点击玄戈
func _on_玄戈按钮_input() -> void:
	ren_wu.xuan_xuan_ge()

# 点击秤干戚
func _on_秤干戚按钮_input() -> void:
	ren_wu.xuan_cheng_gan_qi()

# 爱丽丝按钮悬停
func _on_爱丽丝按钮_hover() -> void:
	ren_wu.ai_li_si_hover()

# 爱丽丝按钮离开
func _on_爱丽丝按钮_exit() -> void:
	ren_wu.ai_li_si_exit()

# 玄戈按钮悬停
func _on_玄戈按钮_hover() -> void:
	ren_wu.xuan_ge_hover()

# 玄戈按钮离开
func _on_玄戈按钮_exit() -> void:
	ren_wu.xuan_ge_exit()

# 秤干戚按钮悬停
func _on_秤干戚按钮_hover() -> void:
	ren_wu.cheng_gan_qi_hover()

# 秤干戚按钮离开
func _on_秤干戚按钮_exit() -> void:
	ren_wu.cheng_gan_qi_exit()

# 点击返回按钮
func _on_返回按钮_input() -> void:
	ren_wu.fan_hui_an_niu()
