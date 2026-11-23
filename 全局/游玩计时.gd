extends Node
# 游玩计时：从进程启动（autoload 初始化）计到正常关闭，用单调时基累积，每满 60 秒与关闭时把整秒增量累加进通用存档"游玩时间(秒)"
# 通用存档字段名（唯一来源，其他位置不得硬编码）
const ZI_DUAN: String = "游玩时间(秒)"
# 定期落盘间隔（秒）
const LUO_PAN_JIAN_GE: int = 60
# 休眠判定阈值（秒）：单次调度间隔超过该值，且墙钟与单调时基同步推进，判定进程被整机挂起
const XIU_MIAN_ZHI: int = 60
# 启动时的绝对单调时基（微秒）
var _qi_dong_wei: int = 0
# 上次落盘对应的有效游玩刻度（相对启动、已扣休眠，微秒）；余数不结转
var _shang_ci_luo_pan_wei: int = 0
# 本局已成功写入通用存档的整秒数（水位）
var _yi_luo_pan_miao: int = 0
# 本局已识别并扣除的休眠总量（微秒）
var _xiu_mian_wei: int = 0
# 上帧绝对单调时基（微秒）
var _shang_ci_jian_cha_wei: int = 0
# 上帧墙钟（秒，仅用于休眠识别，不作为计时依据）
var _shang_ci_qiang_zhong: float = 0.0
# 关闭结算是否已完成
var _yi_jie_suan: bool = false

func _ready() -> void:
	# 游戏内暂停/时停不得停止计时
	process_mode = Node.PROCESS_MODE_ALWAYS
	_qi_dong_wei = Time.get_ticks_usec()
	_shang_ci_luo_pan_wei = 0
	_shang_ci_jian_cha_wei = _qi_dong_wei
	_shang_ci_qiang_zhong = Time.get_unix_time_from_system()
	_ri_zhi("游玩计时：启动，单调时基=%d" % _qi_dong_wei)

func _process(_delta: float) -> void:
	if _yi_jie_suan:
		return
	var xian_zai: int = Time.get_ticks_usec()
	_jian_cha_xiu_mian(xian_zai)
	if _you_xiao_wei() - _shang_ci_luo_pan_wei >= LUO_PAN_JIAN_GE * 1000000:
		_luo_pan("定期")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_jie_suan_guan_bi()

# 本局有效游玩时长（微秒）：单调时基差值扣除已识别的休眠区间，非负
func _you_xiao_wei() -> int:
	return maxi(0, Time.get_ticks_usec() - _qi_dong_wei - _xiu_mian_wei)

# 休眠识别：单调时基停摆的休眠本就没有计入；只有时基仍推进时才需要扣除该区间
func _jian_cha_xiu_mian(xian_zai: int) -> void:
	var jian_ge: int = xian_zai - _shang_ci_jian_cha_wei
	if jian_ge > XIU_MIAN_ZHI * 1000000:
		var qiang_zhong_jian_ge: float = Time.get_unix_time_from_system() - _shang_ci_qiang_zhong
		if qiang_zhong_jian_ge >= XIU_MIAN_ZHI * 0.9 and absf(qiang_zhong_jian_ge * 1000000.0 - float(jian_ge)) <= 2000000.0:
			_xiu_mian_wei += jian_ge
			_ri_zhi("游玩计时：识别到休眠 %d 秒，已从本局扣除" % int(jian_ge / 1000000.0))
		else:
			_ri_zhi("游玩计时：单次间隔 %d 秒（墙钟 %d 秒），不判定休眠，照常计入" % [int(jian_ge / 1000000.0), int(qiang_zhong_jian_ge)])
	_shang_ci_jian_cha_wei = xian_zai
	_shang_ci_qiang_zhong = Time.get_unix_time_from_system()

# 关闭结算：只追加水位之后的部分；重复关闭事件只结算一次
func _jie_suan_guan_bi() -> void:
	if _yi_jie_suan:
		return
	_yi_jie_suan = true
	_luo_pan("关闭")

# 落盘：本段整秒 = floor(当前有效时刻 - 上次落盘刻度)，成功才推进水位
func _luo_pan(lai_yuan: String) -> void:
	var you_xiao: int = _you_xiao_wei()
	var duan_miao: int = int((you_xiao - _shang_ci_luo_pan_wei) / 1000000.0)
	if duan_miao < 0:
		duan_miao = 0
	if _xie_ru_lei_ji(duan_miao):
		_yi_luo_pan_miao += duan_miao
		# 余数不结转：刻度推进到当前有效时刻
		_shang_ci_luo_pan_wei = you_xiao
		_ri_zhi("游玩计时：%s落盘，本段 %d 秒，本局已落盘 %d 秒" % [lai_yuan, duan_miao, _yi_luo_pan_miao])
	else:
		_ri_zhi("游玩计时：%s落盘失败，水位保持 %d 秒" % [lai_yuan, _yi_luo_pan_miao])

# 读写通用存档并叠加本段秒数；存档不可读/损坏/写入失败一律不动原记录
func _xie_ru_lei_ji(duan_miao: int) -> bool:
	var lu_jing: String = 游戏存档.mu_lu() + "/通用存档.json"
	DirAccess.make_dir_recursive_absolute(lu_jing.get_base_dir())
	var shu_ju: Dictionary
	if FileAccess.file_exists(lu_jing):
		var du: FileAccess = FileAccess.open(lu_jing, FileAccess.READ)
		if du == null:
			return false
		var nei_rong: String = du.get_line()
		du.close()
		var jie_xi = JSON.parse_string(nei_rong)
		if jie_xi == null or not (jie_xi is Dictionary):
			return false
		shu_ju = jie_xi
	else:
		shu_ju = 游戏存档.mo_ren_ty()
	var li_shi: int = _gui_yi_miao(shu_ju.get(ZI_DUAN, 0))
	shu_ju[ZI_DUAN] = li_shi + duan_miao
	var xie: FileAccess = FileAccess.open(lu_jing, FileAccess.WRITE)
	if xie == null:
		return false
	xie.store_line(JSON.stringify(shu_ju))
	xie.close()
	return true

# 历史累计归一化：负数、非数值、非法字符串按 0；浮点数向下取整；纯数字字符串转整数
func _gui_yi_miao(zhi) -> int:
	if zhi is int or zhi is float:
		return maxi(0, int(floor(float(zhi))))
	if zhi is String and zhi.is_valid_int():
		return maxi(0, int(zhi))
	return 0

func _ri_zhi(nei_rong: String) -> void:
	var ri_zhi_jie_dian = get_node_or_null("/root/日志")
	if ri_zhi_jie_dian != null:
		ri_zhi_jie_dian.打印(nei_rong)
