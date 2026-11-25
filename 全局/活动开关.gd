# 活动开关 / 节日选择：管理当前节日
# 当前只有「感恩节」一个节日（常开）；未来可扩展「圣诞节」等
# 缺失或解析失败时默认「感恩节」，即常开
# 通过 preload + static 调用，不依赖 autoload 节点是否已创建
extends Node

# 配置文件相对路径（用户数据目录下的迷雾存档/活动配置.json）
const PEI_ZHI_LU_JING: String = "迷雾存档/活动配置.json"
# 当前节日缓存（类级别，所有调用共享）
static var _yi_du_qu: bool = false
static var _dang_qian_jie_ri: String = "感恩节"

# 返回当前节日（首次调用读文件，后续用缓存）
static func 当前节日() -> String:
	if not _yi_du_qu:
		_du_qu_pei_zhi()
	return _dang_qian_jie_ri

# 当前是否为感恩节副本
static func 是感恩节() -> bool:
	return 当前节日() == "感恩节"

# 读取配置：缺失或解析失败默认「感恩节」（常开）
static func _du_qu_pei_zhi() -> void:
	_yi_du_qu = true
	_dang_qian_jie_ri = "感恩节"
	var lu_jing = OS.get_user_data_dir() + "/" + PEI_ZHI_LU_JING
	if not FileAccess.file_exists(lu_jing):
		return
	var f = FileAccess.open(lu_jing, FileAccess.READ)
	if f == null:
		return
	var wen_ben = f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(wen_ben)
	if parsed is Dictionary:
		_dang_qian_jie_ri = parsed.get("当前节日", "感恩节")