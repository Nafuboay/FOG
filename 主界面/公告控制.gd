extends Node
# 主界面公告控制：复看按钮、公告打开/关闭、首读版本写入与显隐快照

# 公告框脚本
const 公告框_SCRIPT = preload("res://主界面/公告框.gd")

# 主界面根节点
var host: Node2D = null
# 存档管理节点
var json: Node = null
# 设置界面面板（用于读取/恢复齿轮可见性与图标）
var she_zhi = null
# 存档返回按钮
var json_fan_hui: Button = null
# 开始按钮与背景（关闭/打开公告时复位悬停态）
var an_niu: Node = null
var bg: Node = null
# 开始按钮普通状态图片
var an_niu_normal: Texture2D = null

# 公告复看按钮（设置按钮正下方，仅开始主界面显示）
var fu_kan: Button = null
# 当前打开的公告框节点（非 null 表示公告打开中）
var gong_gao_kuang: Control = null
# 本次公告打开是否首读（关闭时据此写版本）
var gong_gao_shou_du: bool = false
# 公告打开前的设置/复看可见性快照（关闭后恢复）
var gong_gao_she_zhi_ke_jian: bool = true
var gong_gao_fu_kan_ke_jian: bool = false
var gong_gao_fan_hui_ke_jian: bool = false
# 本次运行是否自动弹过公告（写档失败兜底，避免反复弹）
var gong_gao_hui_hua_yi_tan: bool = false

# 初始化公告控制：注入依赖并创建复看按钮
func chu_shi(zhu: Node2D, cun_dang: Node, she_zhi_dui_xiang, hui_btn: Button, kai_shi_niu: Node, bei_jing: Node, pu_tong_tu: Texture2D) -> void:
	host = zhu
	json = cun_dang
	she_zhi = she_zhi_dui_xiang
	json_fan_hui = hui_btn
	an_niu = kai_shi_niu
	bg = bei_jing
	an_niu_normal = pu_tong_tu
	chuang_jian_fu_kan()

# 当前打开的公告框（null 表示未打开）
func qu_kuang() -> Control:
	return gong_gao_kuang

# 设置复看按钮可见性（编排层在开始/返回/设置切换时调用）
func she_fu_kan_ke_jian(ke_jian: bool) -> void:
	if fu_kan != null:
		fu_kan.visible = ke_jian

# 创建公告复看按钮：设置齿轮正下方 64×64，两态贴图
func chuang_jian_fu_kan() -> void:
	var size = host.get_viewport_rect().size
	var win_x = size.x
	fu_kan = Button.new()
	fu_kan.position = Vector2(win_x - 96, 104)
	fu_kan.size = Vector2(64, 64)
	fu_kan.custom_minimum_size = Vector2(64, 64)
	fu_kan.z_index = 1001
	fu_kan.focus_mode = Control.FOCUS_NONE
	var pu_tong = load("res://主界面/图片/公告0.png")
	var xuan_ting = load("res://主界面/图片/公告1.png")
	if pu_tong != null and xuan_ting != null:
		var st_0 = StyleBoxTexture.new()
		st_0.texture = pu_tong
		var st_1 = StyleBoxTexture.new()
		st_1.texture = xuan_ting
		fu_kan.add_theme_stylebox_override("normal", st_0)
		fu_kan.add_theme_stylebox_override("hover", st_1)
		fu_kan.add_theme_stylebox_override("pressed", st_1)
	else:
		# 贴图缺失时降级为文字按钮
		fu_kan.text = tr("公告")
		fu_kan.add_theme_color_override("font_color", Color.BLACK)
	fu_kan.pressed.connect(_on_fu_kan)
	host.add_child(fu_kan)

# 打开公告：auto=true 为点开始游戏自动触发，false 为复看按钮打开
# 版本未读（旧档无字段/为空/版本不同）才显示 3 秒倒计时；复看打开也走同一判定
func kai(auto: bool) -> void:
	if gong_gao_kuang != null:
		return
	if auto and gong_gao_hui_hua_yi_tan:
		return
	var wen_an = 公告框_SCRIPT.jia_zai_wen_an()
	if wen_an == null or wen_an.KUAI.is_empty():
		日志.打印("公告：文案为空，跳过弹出")
		return
	var yi_du: bool = json.yi_kan_gong_gao()
	if auto and yi_du:
		return
	gong_gao_hui_hua_yi_tan = true
	# 记录打开前的显隐，关闭后按原样恢复
	gong_gao_she_zhi_ke_jian = she_zhi != null and she_zhi.qu_chi_lun_ke_jian()
	gong_gao_fu_kan_ke_jian = fu_kan != null and fu_kan.visible
	gong_gao_fan_hui_ke_jian = json_fan_hui != null and json_fan_hui.visible
	if she_zhi != null:
		she_zhi.she_chi_lun_ke_jian(false)
	if fu_kan != null:
		fu_kan.visible = false
	if json_fan_hui != null:
		json_fan_hui.visible = false
	# 复看打开时开始按钮可能仍在悬停高亮，先复位
	an_niu.texture = an_niu_normal
	bg.modulate = Color(1, 1, 1, 1)
	gong_gao_shou_du = not yi_du
	var kuang = 公告框_SCRIPT.new()
	kuang.name = "公告框"
	host.add_child(kuang)
	kuang.guan_bi.connect(_on_gong_gao_guan_bi)
	kuang.kai_chuang(gong_gao_shou_du)
	gong_gao_kuang = kuang
	日志.打印("公告：打开 首读=%s 版本=%s" % [str(gong_gao_shou_du), 游戏存档.DANG_QIAN_BAN_BEN])

# 复看按钮：不推进存档流程，关闭后回到打开前的开始主界面
func _on_fu_kan() -> void:
	if gong_gao_kuang != null:
		return
	kai(false)

# 公告关闭：首读写版本，释放节点并恢复设置/复看的显隐
func _on_gong_gao_guan_bi() -> void:
	if gong_gao_kuang == null:
		return
	var shou_du = gong_gao_shou_du
	if shou_du and json != null:
		if not json.biao_ji_gong_gao_yi_kan():
			日志.打印("公告：版本写入失败（不阻断关闭）")
	if is_instance_valid(gong_gao_kuang):
		gong_gao_kuang.visible = false
		gong_gao_kuang.queue_free()
	gong_gao_kuang = null
	if she_zhi != null:
		she_zhi.she_chi_lun_ke_jian(gong_gao_she_zhi_ke_jian)
		she_zhi.chong_zhi_chi_lun_tu()
	if fu_kan != null:
		fu_kan.visible = gong_gao_fu_kan_ke_jian
	if json_fan_hui != null:
		json_fan_hui.visible = gong_gao_fan_hui_ke_jian
	日志.打印("公告：关闭 首读=%s" % str(shou_du))