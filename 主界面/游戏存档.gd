class_name 游戏存档 extends Node
# 存档槽位数量（支持15个存档）
const cao_wei: int = 15
# 角色最高等级（开放更高等级只需改此处）
const MAX_LV: int = 4
# 动画基础帧率默认值（24帧/秒，即所有动画默认播放速度）
const ZHEN_LV_MO_REN: int = 24
# 动画基础帧率下限（设置界面滑块最小值）
const ZHEN_LV_MIN: int = 10
# 动画基础帧率上限（设置界面滑块最大值）
const ZHEN_LV_MAX: int = 60
# 动画帧率倍率：实际帧率 = 基础帧率 × 倍率（目前所有动画统一为1，保留常量便于后续单独调整）
const DONG_HUA_BEI_LV: float = 1.0
# 动画资源自身的原始帧率（项目所有 .tres SpriteFrames 的 speed 均为60）
const ZI_YUAN_ZHEN_LV: float = 60.0
# 镜头跟随速度默认档位索引（3 = 180像素/秒）
const JING_TOU_SU_DU_MO_REN: int = 3
# 镜头跟随速度档位索引下限（0档 = 画面不移动）
const JING_TOU_SU_DU_MIN: int = 0
# 镜头跟随速度档位索引上限（6档 = ∞像素/秒）
const JING_TOU_SU_DU_MAX: int = 6
# 镜头跟随速度档位数值表（像素/秒，实际速度 = 档位值 × 当前缩放；0档画面不移动；末档为INF且数值不可达，语义是当帧直接居中）
# 设置界面显示与关卡补间共用此表，避免两处各存一份
const JING_TOU_SU_DU_DANG_WEI: Array = [0, 36, 72, 180, 360, 720, INF]
# 余烬滤镜强度设置（百分比，10~60，默认24；1% 一格）
const YU_JIN_QIANG_DU_MO_REN: int = 24
const YU_JIN_QIANG_DU_MIN: int = 10
const YU_JIN_QIANG_DU_MAX: int = 60
# 恢复初始设置时需要重置的通用存档字段（公告版本、历史成就等非设置内容不在其中）
const SHE_ZHI_ZI_DUAN: Array = ["语言", "分贝", "静音", "基础帧率", "镜头跟随速度", "余烬滤镜强度"]
# 公告首读版本号：发版时只改这里
const DANG_QIAN_BAN_BEN: String = "V3.2"
# 通用存档记录已读公告版本的字段名
const BAN_BEN_ZI_DUAN: String = "版本"
# 存档玩法模式标识字段名（与关卡用的"模式"字段 0主线/1诛邪/2支线互不复用）
const MO_SHI_ZI_DUAN: String = "模式标识"
# 模式标识取值：0=标准模式，1=富豪模式
const MO_SHI_BIAO_ZHUN: int = 0
const MO_SHI_FU_HAO: int = 1
# 富豪模式新建存档的初始银币（1亿）
const FU_HAO_CHU_SHI_YIN_BI: int = 100000000
# 当前使用的存档槽位编号(0~14)
var id: int = 0
# 基础帧率内存缓存（-1表示未加载；避免战斗中每次播放动画都读存档文件）
var ji_chu_zhen_lv_huan_cun: int = -1
# 镜头跟随速度内存缓存（-1表示未加载；避免英雄每走一步都读存档文件）
var jing_tou_su_du_huan_cun: int = -1
# 余烬滤镜强度内存缓存（-1表示未加载；遮罩每帧只比较缓存，不读文件）
var yu_jin_qiang_du_huan_cun: int = -1
# 存档文件夹路径（系统用户数据目录下，Windows 为 %APPDATA%\Godot\app_userdata\FOG\迷雾存档）
var mi_wu_json: String = ""

func _ready() -> void:
	# 获取系统用户数据目录下的存档根目录
	mi_wu_json = mu_lu()
	# 确保存档文件夹存在
	wen_jian_jia()
	# 启动时主动创建通用存档：不存在时写入默认值，所有档共用
	if not FileAccess.file_exists(get_ty_lu_jing()):
		bao_cun_ty(mo_ren_ty())
	# 手动加载翻译资源（project.godot 的 [locale] 配置在含中文路径"翻译/"时可能加载失败，代码手动加载更可靠）
	_jia_zai_fan_yi()
	# 启动时应用存档中的语言设置
	_ying_yong_yu_yan(get_yu_yan())

# 手动加载所有翻译资源到 TranslationServer（绕过 project.godot 的 [locale] 配置，避免路径含中文导致加载失败）
func _jia_zai_fan_yi() -> void:
	var lu_jing_lie_biao = [
		"res://翻译/翻译.en.translation",
		"res://翻译/翻译.zh_TW.translation",
		"res://翻译/翻译.ja.translation",
	]
	for lu_jing in lu_jing_lie_biao:
		var t = load(lu_jing)
		if t != null:
			TranslationServer.add_translation(t)

# 应用语言设置到引擎
# zh_CN 时用空 locale：引擎不查找任何翻译，tr() 直接返回 key 本身（即中文）
# 这样避免引擎在 zh_CN 找不到翻译时按"同语言族"回退到已注册的 zh_TW 翻译（导致简体界面显示繁体）
func _ying_yong_yu_yan(yu_yan: String) -> void:
	if yu_yan == "zh_CN":
		TranslationServer.set_locale("")
	else:
		TranslationServer.set_locale(yu_yan)

# 获取存档根目录路径
# 统一使用系统用户数据目录（Windows 为 %APPDATA%\FOG）
static func mu_lu() -> String:
	return OS.get_user_data_dir() + "/迷雾存档"

# 检查并创建存档文件夹
func wen_jian_jia() -> bool:
	# 确保存档路径已初始化
	if mi_wu_json.is_empty():
		mi_wu_json = mu_lu()
	var dir = DirAccess.open(mi_wu_json)
	if dir == null:
		# 获取父目录来创建存档文件夹
		var gen_mu_lu = mi_wu_json.get_base_dir()
		dir = DirAccess.open(gen_mu_lu)
		if dir:
			var jie_guo = dir.make_dir(mi_wu_json)
			return jie_guo == OK
		return false
	return true

# 检查存档是否存在
func you_cai_dang(json_id: int) -> bool:
	if json_id < 0 or json_id >= cao_wei:
		return false
	var lu_jing = get_lu_jing(json_id)
	return FileAccess.file_exists(lu_jing)

# 从数据管理节点读取当前档位
func get_dang_wei() -> int:
	wen_jian_jia()
	if has_node("/root/数据管理"):
		id = get_node("/root/数据管理").json
	return id

# 从文件读取当前档位并返回当前进度
func get_stg() -> int:
	get_dang_wei()
	var data = du_qu(id)
	return round(data.get("进度", 1))

# 保存游戏数据到指定槽位
# json_id 存档槽位编号(0~14)
func bao_cun(json_id: int, data: Dictionary) -> bool:
	wen_jian_jia()
	# 获取存档文件路径
	var lu_jing = get_lu_jing(json_id)
	# 打开文件
	var wen_jian = FileAccess.open(lu_jing, FileAccess.WRITE)
	if wen_jian == null:
		return false
	# 将数据字典转为JSON字符串并写入文件
	var json = JSON.stringify(data)
	wen_jian.store_line(json)
	wen_jian.close()
	return true

# 从指定槽位读取游戏数据
func du_qu(json_id: int) -> Dictionary:
	# 检查存档是否存在
	if not you_cai_dang(json_id):
		return {}
	# 获取存档文件路径
	var lu_jing = get_lu_jing(json_id)
	# 打开文件读取内容
	var wen_jian = FileAccess.open(lu_jing, FileAccess.READ)
	if wen_jian == null:
		return {}
	# 读取
	var nei_rong = wen_jian.get_line()
	wen_jian.close()
	# 解析JSON字符串为字典
	var jie_xi = JSON.parse_string(nei_rong)
	if jie_xi == null:
		return {}
	return jie_xi

# 获取存档文件路径
func get_lu_jing(json_id: int) -> String:
	return mi_wu_json + "/存档" + str(json_id + 1) + ".json"

# 删除存档文件
# json_id 存档槽位编号(0~14)
func shan_chu(json_id: int) -> bool:
	wen_jian_jia()
	# 检查存档是否存在
	if not you_cai_dang(json_id):
		return false
	# 获取存档文件路径
	var lu_jing = get_lu_jing(json_id)
	# 打开目录
	var dir = DirAccess.open(mi_wu_json)
	if dir:
		# 删除文件
		dir.remove(lu_jing)
		return true
	return false

# 计算升到指定等级所需的累计经验
# 公式：lv^5 * 10万（1级为0）
static func get_exp_need(lv: int) -> int:
	if lv <= 1:
		return 0
	return int(float(lv) ** 5 * 100000.0)

# 检查并修正等级
func chk_lv(data: Dictionary) -> int:
	var Exp = data.get("经验", 0)
	var lv = 1
	# 从2级往最高等级遍历，累计经验达到阈值则升级，未达到则停止
	for n in range(2, MAX_LV + 1):
		if Exp >= get_exp_need(n):
			lv = n
		else:
			break
	# 读取旧等级（用于判断是否升级）
	var old_lv = int(data.get("等级", 1))
	# 更新数据中的等级
	data["等级"] = lv
	# 升级时重置强化系统并返还金条（用旧等级计算已消耗强化值）
	if lv > old_lv:
		rst_qh(data, old_lv)
	return lv

# 计算强化值（英雄等级n时，装备从(m-1)级升到m级的强化值）
# n 英雄等级, m 目标强化等级
func calc_qh_m(hero_lv: int, m: int) -> int:
	var n = float(hero_lv)
	var base = 25.0 * pow(n, 5.0)
	var term1 = pow(float(m) / (n * 10.0) + 1.0, 4.0)
	var term2 = pow(float(m) / (n * 10.0) + 1.0 - 1.0 / (n * 10.0), 4.0)
	return round(base * (term1 - term2))

# 重置强化系统（英雄升级时调用）
# hero_lv 旧英雄等级（用于计算已消耗的强化值）
func rst_qh(data: Dictionary, hero_lv: int) -> void:
	# 强化数据为按第1~4件装备位的等级数组
	var QHs = data.get("强化", [0, 0, 0, 0])
	# 用旧英雄等级计算总强化值
	var total = 0
	for idx in range(4):
		var qh_lv = int(QHs[idx]) if idx < QHs.size() else 0
		# 累计该装备位从1级到当前等级的强化值
		for m in range(1, qh_lv + 1):
			total += calc_qh_m(hero_lv, m)
	# 按每满1024返1金条（向下取整）
	var jt = int(total / 1024.0)
	if jt > 0:
		var bag = data.get("背包", {})
		bag["金条"] = int(bag.get("金条", 0)) + jt
		data["背包"] = bag
	# 强化全部归零
	data["强化"] = [0, 0, 0, 0]
	# 升级提示弹幕（新等级已在 chk_lv 中写入 data）
	var new_lv = int(data.get("等级", hero_lv))
	提示弹幕.wen_ben(tr("恭喜升到%d级！当前总强化值%d，返还金条×%d！") % [new_lv, total, jt], 0)

# 获取指定关卡的诛邪等级
func get_zx_lv(guan_kia_id: int) -> int:
	get_dang_wei()
	var data = du_qu(id)
	var zx_data = data.get("诛邪等级", {})
	return int(zx_data.get(str(guan_kia_id), 1))

# 更新指定关卡的诛邪等级并保存
func upd_zx_lv(guan_kia_id: int) -> void:
	get_dang_wei()
	var data = du_qu(id)
	var zx_data = data.get("诛邪等级", {})
	var old_lv = int(zx_data.get(str(guan_kia_id), 1))
	zx_data[str(guan_kia_id)] = old_lv + 1
	data["诛邪等级"] = zx_data
	bao_cun(id, data)

# 删除指定关卡的诛邪等级记录（选关面板×重置用，删除后get_zx_lv恢复默认1级）
func rst_zx_lv(guan_kia_id: int) -> void:
	get_dang_wei()
	var data = du_qu(id)
	var zx_data = data.get("诛邪等级", {})
	# 存在该关记录时才删除并写回，避免无意义的存档写入
	if zx_data.has(str(guan_kia_id)):
		zx_data.erase(str(guan_kia_id))
		data["诛邪等级"] = zx_data
		bao_cun(id, data)

# 获取关卡道具携带配置（道具选择界面保存的物品名有序数组，最多10个）
# 存档无记录或记录为空数组时均返回默认顺序；有内容时按内容来
func get_dao_ju_xz() -> Array:
	get_dang_wei()
	var data = du_qu(id)
	# 字段不存在或为空数组=从未主动选择/主动全取消，均走默认顺序
	# 默认顺序：按候选池顺序取玩家当前拥有（背包数量>0）的道具，最多10种
	if not data.has("道具选择") or data.get("道具选择", []).is_empty():
		var bag = data.get("背包", {})
		var mo_ren: Array = []
		for wu_ming in 物品信息.guan_kia_dao_ju:
			if int(bag.get(wu_ming, 0)) > 0:
				mo_ren.append(wu_ming)
				if mo_ren.size() >= 10:
					break
		return mo_ren
	# 字段存在且有内容：过滤掉已不在可用道具表中的项、去重、截断10个
	var jie_guo: Array = []
	for wu_ming in data.get("道具选择", []):
		if 物品信息.guan_kia_dao_ju.has(wu_ming) and not jie_guo.has(wu_ming):
			jie_guo.append(wu_ming)
		if jie_guo.size() >= 10:
			break
	return jie_guo

# 保存关卡道具携带配置（xz为物品名有序数组，允许空数组）
func bao_cun_dao_ju_xz(xz: Array) -> void:
	get_dang_wei()
	var data = du_qu(id)
	data["道具选择"] = xz
	bao_cun(id, data)

# 获取存档的模式（0=主线，1=诛邪，2=支线）
func get_mode() -> int:
	get_dang_wei()
	var data = du_qu(id)
	return int(data.get("模式", 0))

# 更新存档的模式并保存
func upd_mode(mode: int) -> void:
	get_dang_wei()
	var data = du_qu(id)
	data["模式"] = mode
	bao_cun(id, data)

# 从存档字典推导玩法模式标识：数值严格等于1时视为富豪，其余（缺字段/0/≥2/true/"1"）一律标准
# 存档经 JSON 往返后数字统一为 float，因此 int/float 均接受；纯函数，不修改字典、不做迁移
static func mo_shi_biao_zhi_of(data: Dictionary) -> int:
	var zhi = data.get(MO_SHI_ZI_DUAN, MO_SHI_BIAO_ZHUN)
	var lei_xing: int = typeof(zhi)
	if lei_xing == TYPE_INT or lei_xing == TYPE_FLOAT:
		if float(zhi) == float(MO_SHI_FU_HAO):
			return MO_SHI_FU_HAO
	return MO_SHI_BIAO_ZHUN

# 读取指定槽位（缺省当前槽位）的玩法模式标识，最多读档一次；不写文件、不缓存
func get_mo_shi_biao_zhi(json_id: int = -1) -> int:
	var dang_wei: int = get_dang_wei() if json_id < 0 else json_id
	var data = du_qu(dang_wei)
	return mo_shi_biao_zhi_of(data)

# 当前槽位（或指定槽位）是否为富豪模式
func shi_fu_hao(json_id: int = -1) -> bool:
	return get_mo_shi_biao_zhi(json_id) == MO_SHI_FU_HAO

# 获取通用存档文件路径（所有档位共用一个文件）
func get_ty_lu_jing() -> String:
	return mi_wu_json + "/通用存档.json"

# 从通用存档读取数据（文件不存在或解析失败返回空字典）
func du_qu_ty() -> Dictionary:
	# 确保存档路径已初始化
	if mi_wu_json.is_empty():
		mi_wu_json = mu_lu()
	var lu_jing = get_ty_lu_jing()
	# 通用存档不存在时返回空字典（读取方用get默认值兜底）
	if not FileAccess.file_exists(lu_jing):
		return {}
	var wen_jian = FileAccess.open(lu_jing, FileAccess.READ)
	if wen_jian == null:
		return {}
	var nei_rong = wen_jian.get_line()
	wen_jian.close()
	var jie_xi = JSON.parse_string(nei_rong)
	if jie_xi == null:
		return {}
	return jie_xi

# 保存数据到通用存档（整体覆盖写入）
func bao_cun_ty(data: Dictionary) -> bool:
	# 确保存档路径已初始化
	if mi_wu_json.is_empty():
		mi_wu_json = mu_lu()
	var wen_jian = FileAccess.open(get_ty_lu_jing(), FileAccess.WRITE)
	if wen_jian == null:
		return false
	wen_jian.store_line(JSON.stringify(data))
	wen_jian.close()
	return true

# 把存档"成就"字段归一化为已领取序号清单（去重、仅保留非空字符串）
# 缺失、非数组、含非字符串项一律忽略，行为与改动前一致
static func ach_lq_of(data: Dictionary) -> Array:
	var lq = data.get("成就", [])
	var jg: Array = []
	if lq is Array:
		for x in lq:
			if x is String and not x.is_empty() and not jg.has(x):
				jg.append(x)
	return jg

# 读取当前存档的已领取成就序号清单（4位字符串序号，保留前导零）
func get_ach_lq() -> Array:
	return ach_lq_of(du_qu(id))

# 记录成就到通用存档历史（某存档领取成就后调用，永久保留）
# xu_hao 成就序号（4位字符串，如"0001"）
func add_ach_ty(xu_hao: String) -> bool:
	# 富豪模式封禁成就：不读取/不写入通用存档，直接拒绝
	if shi_fu_hao():
		# 不在 class_name 脚本中直接引用 autoload 标识符，按路径取日志节点避免编译顺序问题
		var ri_zhi = get_node_or_null("/root/日志")
		if ri_zhi != null:
			ri_zhi.打印("富豪模式拒绝写入历史成就：" + xu_hao + " 槽位=" + str(id))
		return false
	var data = du_qu_ty()
	# 读取现有历史成就序号清单（旧格式/非字符串项一律忽略，视为空）
	var his_ach = data.get("历史成就", [])
	var jg: Array = []
	if his_ach is Array:
		for x in his_ach:
			if x is String and not x.is_empty() and not jg.has(x):
				jg.append(x)
	# 追加本次领取的序号
	if not jg.has(xu_hao):
		jg.append(xu_hao)
	data["历史成就"] = jg
	return bao_cun_ty(data)

# 检查某成就是否已在通用存档历史中被领取过
# xu_hao 成就序号（4位字符串，如"1000"）
func has_ach_ty(xu_hao: String) -> bool:
	var data = du_qu_ty()
	var his_ach = data.get("历史成就", [])
	if his_ach is Array:
		for x in his_ach:
			if x is String and x == xu_hao:
				return true
	return false

# 判断英雄是否已解锁：唯一依据为通用存档历史成就（不做迁移、不新增字段、不缓存）
# 第一英雄爱丽丝恒为可用；未绑定来源成就或历史成就不可读时一律返回 false
func has_hero_jie_suo(ying_xiong: String) -> bool:
	if ying_xiong.is_empty() or ying_xiong == "爱丽丝":
		return true
	var lai_yuan: String = 成就配置.lai_yuan_ying_xiong(ying_xiong)
	if not lai_yuan.is_empty() and has_ach_ty(lai_yuan):
		return true
	return false

# 获取当前语言设置（从通用存档读取，默认简体中文 zh_CN）
func get_yu_yan() -> String:
	var data = du_qu_ty()
	return str(data.get("语言", "zh_CN"))

# 保存语言设置到通用存档并立即切换生效
# yu_yan 语言代码，如 "zh_CN"、"en"、"zh_TW"、"ja"
func set_yu_yan(yu_yan: String) -> void:
	var data = du_qu_ty()
	data["语言"] = yu_yan
	bao_cun_ty(data)
	# 立即切换引擎语言（zh_CN 走空 locale 避免回退到繁体）
	_ying_yong_yu_yan(yu_yan)

# 获取动画基础帧率（首次调用读存档并缓存，之后直接返回缓存值）
func get_ji_chu_zhen_lv() -> int:
	if ji_chu_zhen_lv_huan_cun < 0:
		ji_chu_zhen_lv_huan_cun = clampi(int(du_qu_ty().get("基础帧率", ZHEN_LV_MO_REN)), ZHEN_LV_MIN, ZHEN_LV_MAX)
	return ji_chu_zhen_lv_huan_cun

# 保存动画基础帧率到通用存档（限制在10~60之间后写入，并同步更新缓存）
# zhen_lv 基础帧率（帧/秒）
func set_ji_chu_zhen_lv(zhen_lv: int) -> void:
	var data = du_qu_ty()
	data["基础帧率"] = clampi(zhen_lv, ZHEN_LV_MIN, ZHEN_LV_MAX)
	bao_cun_ty(data)
	ji_chu_zhen_lv_huan_cun = int(data["基础帧率"])

# 获取镜头跟随速度档位索引（0~6；首次调用读存档并缓存，缺失/非法值回落默认档位3）
func get_jing_tou_su_du() -> int:
	if jing_tou_su_du_huan_cun < 0:
		var v = du_qu_ty().get("镜头跟随速度", JING_TOU_SU_DU_MO_REN)
		var dang: int = JING_TOU_SU_DU_MO_REN
		if v is int or v is float:
			dang = int(v)
		elif v is String and v.is_valid_int():
			dang = int(v)
		# 旧存档多出的档位（如第8档 1800像素/秒）直接改成默认档，其余档位原样保留、不做重映射
		if dang < JING_TOU_SU_DU_MIN or dang > JING_TOU_SU_DU_MAX:
			print("[镜头跟随速度] 存档档位 %d 越界，已改为默认档 %d" % [dang, JING_TOU_SU_DU_MO_REN])
			dang = JING_TOU_SU_DU_MO_REN
			var data = du_qu_ty()
			data["镜头跟随速度"] = dang
			bao_cun_ty(data)
		jing_tou_su_du_huan_cun = dang
	return jing_tou_su_du_huan_cun

# 保存镜头跟随速度档位索引到通用存档（clamp到0~6后写入，并同步更新缓存）
func set_jing_tou_su_du(dang: int) -> void:
	var data = du_qu_ty()
	data["镜头跟随速度"] = clampi(dang, JING_TOU_SU_DU_MIN, JING_TOU_SU_DU_MAX)
	bao_cun_ty(data)
	jing_tou_su_du_huan_cun = int(data["镜头跟随速度"])

# 获取余烬滤镜强度（百分比，10~60，默认24；首次读档后缓存）
func get_yu_jin_qiang_du() -> int:
	if yu_jin_qiang_du_huan_cun < 0:
		var v = du_qu_ty().get("余烬滤镜强度", YU_JIN_QIANG_DU_MO_REN)
		var qiang: int = YU_JIN_QIANG_DU_MO_REN
		# 非法/非数字一律回落默认24（不先转成0再夹紧，否则会错误落到下限10）
		if v is int or v is float:
			qiang = int(v)
		elif v is String and v.is_valid_int():
			qiang = int(v)
		yu_jin_qiang_du_huan_cun = clampi(qiang, YU_JIN_QIANG_DU_MIN, YU_JIN_QIANG_DU_MAX)
	return yu_jin_qiang_du_huan_cun

# 保存余烬滤镜强度（夹紧10~60后写入通用存档并同步缓存）
func set_yu_jin_qiang_du(qiang: int) -> void:
	var data = du_qu_ty()
	data["余烬滤镜强度"] = clampi(qiang, YU_JIN_QIANG_DU_MIN, YU_JIN_QIANG_DU_MAX)
	bao_cun_ty(data)
	yu_jin_qiang_du_huan_cun = int(data["余烬滤镜强度"])

# 余烬滤镜强度换算成 shader 用的 0~1 浮点值
func get_yu_jin_qiang_du_bi() -> float:
	return float(get_yu_jin_qiang_du()) / 100.0

# 获取当前镜头跟随速度数值（像素/秒；0表示画面不移动，实际速度还需乘当前缩放）
func get_jing_tou_su_du_zhi() -> float:
	return float(JING_TOU_SU_DU_DANG_WEI[get_jing_tou_su_du()])

# 计算 AnimatedSprite2D 的播放速度缩放值
# 动画资源原始帧率为60，speed_scale=基础帧率/60×倍率，实际帧率即等于基础帧率×倍率
func get_dong_hua_su_du() -> float:
	return get_ji_chu_zhen_lv() / ZI_YUAN_ZHEN_LV * DONG_HUA_BEI_LV

# 立即刷新当前场景内所有动画节点的播放速度（用于主界面改完基础帧率后马上生效）
func shua_xin_dong_hua_su_du() -> void:
	# 当前场景为空（切换场景过程中）时直接返回
	var chang_jing = get_tree().current_scene
	if chang_jing == null:
		return
	var su_du = get_dong_hua_su_du()
	# 递归查找场景内所有 AnimatedSprite2D 并统一设置速度
	for dong_hua in chang_jing.find_children("*", "AnimatedSprite2D", true, false):
		if dong_hua is AnimatedSprite2D:
			dong_hua.speed_scale = su_du

# 恢复初始设置：把全部设置项写回默认值并让语言立即生效，其余字段（公告版本、历史成就等）保持不变
func rst_she_zhi() -> bool:
	var data = du_qu_ty()
	var mo_ren = mo_ren_ty()
	for zi_duan in SHE_ZHI_ZI_DUAN:
		data[zi_duan] = mo_ren[zi_duan]
	var cheng_gong = bao_cun_ty(data)
	# 清空内存缓存，后续读取直接得到重置后的默认值
	ji_chu_zhen_lv_huan_cun = -1
	jing_tou_su_du_huan_cun = -1
	yu_jin_qiang_du_huan_cun = -1
	# 语言回到简体中文（zh_CN 走空 locale，避免回退到繁体）
	_ying_yong_yu_yan(str(mo_ren["语言"]))
	return cheng_gong

# 通用背包字段名（通用物品统一存放于此，跨15个存档共享）
const TY_BB_ZI_DUAN: String = "通用背包"
# 时之蝉蜕在通用背包中的键名
const CHAN_TUI_ZI_DUAN: String = "时之蝉蜕"
# 时之蝉蜕累计已领取个数（只增不减）
const CHAN_TUI_HUO_QU: String = "时之蝉蜕获取量"

# 通用存档整数归一化：数字取整，纯数字字符串转整数，其余0
func _gui_yi_chan_tui(zhi) -> int:
	if zhi is int or zhi is float:
		return maxi(0, int(floor(float(zhi))))
	if zhi is String and zhi.is_valid_int():
		return maxi(0, int(zhi))
	return 0

# 读取通用背包中的时之蝉蜕持有数（缺失/非法按0）
func get_chan_tui_chi_you() -> int:
	var bb = du_qu_ty().get(TY_BB_ZI_DUAN, {})
	if not (bb is Dictionary):
		return 0
	return _gui_yi_chan_tui(bb.get(CHAN_TUI_ZI_DUAN, 0))

# 读取时之蝉蜕累计领取数（缺失/非法按0）
func get_chan_tui_huo_qu() -> int:
	return _gui_yi_chan_tui(du_qu_ty().get(CHAN_TUI_HUO_QU, 0))

# 读取累计游玩秒数（"游玩时间(秒)"，缺失/非法按0）
func get_wan_shua_miao() -> int:
	return _gui_yi_chan_tui(du_qu_ty().get("游玩时间(秒)", 0))

# 领取1个时之蝉蜕：持有+1、获取量+1，一次写回通用存档
func chan_tui_ling_qu() -> bool:
	var data = du_qu_ty()
	var bb = data.get(TY_BB_ZI_DUAN, {})
	if not (bb is Dictionary):
		bb = {}
	bb[CHAN_TUI_ZI_DUAN] = _gui_yi_chan_tui(bb.get(CHAN_TUI_ZI_DUAN, 0)) + 1
	data[TY_BB_ZI_DUAN] = bb
	data[CHAN_TUI_HUO_QU] = get_chan_tui_huo_qu() + 1
	return bao_cun_ty(data)

# 拆解消耗1个时之蝉蜕：持有-1（不足返回false，不写档）
func chan_tui_chai_jie() -> bool:
	var data = du_qu_ty()
	var bb = data.get(TY_BB_ZI_DUAN, {})
	if not (bb is Dictionary):
		return false
	var n = _gui_yi_chan_tui(bb.get(CHAN_TUI_ZI_DUAN, 0))
	if n < 1:
		return false
	bb[CHAN_TUI_ZI_DUAN] = n - 1
	data[TY_BB_ZI_DUAN] = bb
	return bao_cun_ty(data)

# 拆解失败回滚：通用背包持有+1
func chan_tui_hui_bu() -> bool:
	var data = du_qu_ty()
	var bb = data.get(TY_BB_ZI_DUAN, {})
	if not (bb is Dictionary):
		bb = {}
	bb[CHAN_TUI_ZI_DUAN] = _gui_yi_chan_tui(bb.get(CHAN_TUI_ZI_DUAN, 0)) + 1
	data[TY_BB_ZI_DUAN] = bb
	return bao_cun_ty(data)

# 通用存档默认字段单一来源（启动建档与公告写回重建共用）
static func mo_ren_ty() -> Dictionary:
	return {
		"分贝": 0,
		"静音": 0,
		"历史成就": [],
		"语言": "zh_CN",
		"基础帧率": ZHEN_LV_MO_REN,
		"镜头跟随速度": JING_TOU_SU_DU_MO_REN,
		"余烬滤镜强度": YU_JIN_QIANG_DU_MO_REN,
		"通用背包": {},
		"时之蝉蜕获取量": 0,
	}

# 读取通用存档记录的公告已读版本（缺失/非字符串/为空一律返回空串）
func get_ban_ben() -> String:
	var zhi = du_qu_ty().get(BAN_BEN_ZI_DUAN, "")
	if zhi is String:
		return zhi
	if zhi != null:
		var ri_zhi = get_node_or_null("/root/日志")
		if ri_zhi != null:
			ri_zhi.打印("公告：通用存档版本字段类型非法，按首次观看")
	return ""

# 当前版本是否已看过公告（严格字符串相等；旧档无字段/空值→首次观看）
func yi_kan_gong_gao() -> bool:
	return get_ban_ben() == DANG_QIAN_BAN_BEN

# 公告首读关闭后把版本写为当前版本，保留通用存档其余字段
func biao_ji_gong_gao_yi_kan() -> bool:
	var data = du_qu_ty()
	if data.is_empty():
		data = mo_ren_ty()
		var ri_zhi = get_node_or_null("/root/日志")
		if ri_zhi != null:
			ri_zhi.打印("公告：通用存档为空，按默认字段重建后写版本")
	data[BAN_BEN_ZI_DUAN] = DANG_QIAN_BAN_BEN
	return bao_cun_ty(data)
