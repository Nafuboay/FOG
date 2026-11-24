# 成就配置静态模块：成就序号 / 名称 / 图标 / 条件 / 奖励 / 英雄绑定的唯一来源
# Steam 后台 API 映射仍由 全局/Steam管理.gd 的 ACH_API 维护，两边序号必须一致
# 本模块不承担存档迁移或解锁状态持久化职责；英雄可选状态由历史成就实时推导
class_name 成就配置
extends RefCounted
# 成就条件类型：0=当前槽位背包物品 / 1=进度 / 2=四种奇花 / 3=当前槽位银币
# 4=通用存档物品当前持有量（跨15档共享、只读、不消耗）
const TIAO_JIAN_TY_CHI_YOU: int = 4

const ACH_DATA: Array = [
	{
		"xu_hao": "0001", "ming": "救世主Ⅰ", "tu_biao": "救世主1",
		"tiao_jian": 1, "zhi": 31, "wu_pin": "", "shu_liang": 0,
		"miao_shu": "通关主线", "ying_xiong": "爱丽丝",
	},
	{
		"xu_hao": "0002", "ming": "救世主Ⅱ", "tu_biao": "救世主2",
		"tiao_jian": 1, "zhi": 61, "wu_pin": "", "shu_liang": 0,
		"miao_shu": "通关支线", "ying_xiong": "秤干戚",
	},
	{
		"xu_hao": "1000", "ming": "不朽者", "tu_biao": "不朽者",
		"tiao_jian": 0, "zhi": "破损稻草人", "wu_pin": "朱雀圣像", "shu_liang": 1,
		"miao_shu": "拥有【破损稻草人】", "ying_xiong": "",
	},
	{
		"xu_hao": "1001", "ming": "饮虹使", "tu_biao": "饮虹使",
		"tiao_jian": 0, "zhi": "彩虹", "wu_pin": "彩虹", "shu_liang": 7,
		"miao_shu": "拥有【彩虹】", "ying_xiong": "",
	},
	{
		"xu_hao": "1004", "ming": "采花贼", "tu_biao": "采花贼",
		"tiao_jian": 2, "zhi": "", "wu_pin": "奇花", "shu_liang": 99,
		"miao_shu": "拥有四种奇花", "ying_xiong": "",
	},
	{
		"xu_hao": "0107", "ming": "A7富豪", "tu_biao": "A7",
		"tiao_jian": 3, "zhi": 1000, "wu_pin": "银币", "shu_liang": 1,
		"miao_shu": "拥有1000银币", "ying_xiong": "",
	},
	{
		"xu_hao": "0108", "ming": "A8富豪", "tu_biao": "A8",
		"tiao_jian": 3, "zhi": 10000, "wu_pin": "银币", "shu_liang": 10,
		"miao_shu": "拥有1万银币", "ying_xiong": "",
	},
	{
		"xu_hao": "0109", "ming": "A9富豪", "tu_biao": "A9",
		"tiao_jian": 3, "zhi": 100000, "wu_pin": "银币", "shu_liang": 100,
		"miao_shu": "拥有10万银币", "ying_xiong": "",
	},
	{
		"xu_hao": "0110", "ming": "A10富豪", "tu_biao": "A10",
		"tiao_jian": 3, "zhi": 1000000, "wu_pin": "银币", "shu_liang": 1000,
		"miao_shu": "拥有100万银币", "ying_xiong": "",
	},
	{
		"xu_hao": "0111", "ming": "A11富豪", "tu_biao": "A11",
		"tiao_jian": 3, "zhi": 10000000, "wu_pin": "银币", "shu_liang": 10000,
		"miao_shu": "拥有1000万银币", "ying_xiong": "",
	},
	{
		"xu_hao": "0112", "ming": "A12富豪", "tu_biao": "A12",
		"tiao_jian": 3, "zhi": 100000000, "wu_pin": "银币", "shu_liang": 100000,
		"miao_shu": "拥有1亿银币", "ying_xiong": "",
	},
	{
		"xu_hao": "0113", "ming": "A13富豪", "tu_biao": "A13",
		"tiao_jian": 3, "zhi": 1000000000, "wu_pin": "银币", "shu_liang": 1000000,
		"miao_shu": "拥有10亿银币", "ying_xiong": "",
	},
	{
		"xu_hao": "0114", "ming": "A14富豪", "tu_biao": "A14",
		"tiao_jian": 3, "zhi": 10000000000, "wu_pin": "银币", "shu_liang": 10000000,
		"miao_shu": "拥有100亿银币", "ying_xiong": "",
	},
	{
		"xu_hao": "0115", "ming": "A15富豪", "tu_biao": "A15",
		"tiao_jian": 3, "zhi": 100000000000, "wu_pin": "银币", "shu_liang": 100000000,
		"miao_shu": "拥有1000亿银币", "ying_xiong": "",
	},
	{
		"xu_hao": "0116", "ming": "A16富豪", "tu_biao": "A16",
		"tiao_jian": 3, "zhi": 1000000000000, "wu_pin": "银币", "shu_liang": 1000000000,
		"miao_shu": "拥有1万亿银币", "ying_xiong": "",
	},
	# 听蝉人系列：判定只看通用存档「通用背包.时之蝉蜕」的当前持有量（跨档共享）
	# 名称拆「可翻译前缀 + 不翻译罗马数字」；条件文案共用一条带 %d 的 key，数值由 zhi 填充
	# 奖励落地当前槽位背包，每档各领一次；图标正式资源就绪前临时复用时之蝉蜕图
	{
		"xu_hao": "0201", "ming": "听蝉人Ⅰ", "ming_qian": "听蝉人", "ming_hou": "Ⅰ", "tu_biao": "听蝉人01",
		"tiao_jian": TIAO_JIAN_TY_CHI_YOU, "zhi": 1, "wu_pin": "青龙圣像", "shu_liang": 1,
		"miao_shu": "拥有【时之蝉蜕】×%d", "ying_xiong": "",
	},
	{
		"xu_hao": "0202", "ming": "听蝉人Ⅱ", "ming_qian": "听蝉人", "ming_hou": "Ⅱ", "tu_biao": "听蝉人02",
		"tiao_jian": TIAO_JIAN_TY_CHI_YOU, "zhi": 2, "wu_pin": "黄金沙漏", "shu_liang": 20,
		"miao_shu": "拥有【时之蝉蜕】×%d", "ying_xiong": "",
	},
	{
		"xu_hao": "0203", "ming": "听蝉人Ⅲ", "ming_qian": "听蝉人", "ming_hou": "Ⅲ", "tu_biao": "听蝉人03",
		"tiao_jian": TIAO_JIAN_TY_CHI_YOU, "zhi": 5, "wu_pin": "黄金沙漏", "shu_liang": 50,
		"miao_shu": "拥有【时之蝉蜕】×%d", "ying_xiong": "",
	},
	{
		"xu_hao": "0204", "ming": "听蝉人Ⅳ", "ming_qian": "听蝉人", "ming_hou": "Ⅳ", "tu_biao": "听蝉人04",
		"tiao_jian": TIAO_JIAN_TY_CHI_YOU, "zhi": 10, "wu_pin": "黄金沙漏", "shu_liang": 100,
		"miao_shu": "拥有【时之蝉蜕】×%d", "ying_xiong": "",
	},
	{
		"xu_hao": "0205", "ming": "听蝉人Ⅴ", "ming_qian": "听蝉人", "ming_hou": "Ⅴ", "tu_biao": "听蝉人05",
		"tiao_jian": TIAO_JIAN_TY_CHI_YOU, "zhi": 20, "wu_pin": "黄金沙漏", "shu_liang": 200,
		"miao_shu": "拥有【时之蝉蜕】×%d", "ying_xiong": "",
	},
	{
		"xu_hao": "0206", "ming": "听蝉人Ⅵ", "ming_qian": "听蝉人", "ming_hou": "Ⅵ", "tu_biao": "听蝉人06",
		"tiao_jian": TIAO_JIAN_TY_CHI_YOU, "zhi": 50, "wu_pin": "黄金沙漏", "shu_liang": 500,
		"miao_shu": "拥有【时之蝉蜕】×%d", "ying_xiong": "",
	},
	{
		"xu_hao": "0207", "ming": "听蝉人Ⅶ", "ming_qian": "听蝉人", "ming_hou": "Ⅶ", "tu_biao": "听蝉人07",
		"tiao_jian": TIAO_JIAN_TY_CHI_YOU, "zhi": 100, "wu_pin": "黄金沙漏", "shu_liang": 1000,
		"miao_shu": "拥有【时之蝉蜕】×%d", "ying_xiong": "",
	},
	{
		"xu_hao": "0208", "ming": "听蝉人Ⅷ", "ming_qian": "听蝉人", "ming_hou": "Ⅷ", "tu_biao": "听蝉人08",
		"tiao_jian": TIAO_JIAN_TY_CHI_YOU, "zhi": 200, "wu_pin": "黄金沙漏", "shu_liang": 2000,
		"miao_shu": "拥有【时之蝉蜕】×%d", "ying_xiong": "",
	},
	{
		"xu_hao": "0209", "ming": "听蝉人Ⅸ", "ming_qian": "听蝉人", "ming_hou": "Ⅸ", "tu_biao": "听蝉人09",
		"tiao_jian": TIAO_JIAN_TY_CHI_YOU, "zhi": 500, "wu_pin": "黄金沙漏", "shu_liang": 5000,
		"miao_shu": "拥有【时之蝉蜕】×%d", "ying_xiong": "",
	},
	{
		"xu_hao": "0210", "ming": "听蝉人Ⅹ", "ming_qian": "听蝉人", "ming_hou": "Ⅹ", "tu_biao": "听蝉人10",
		"tiao_jian": TIAO_JIAN_TY_CHI_YOU, "zhi": 1000, "wu_pin": "黄金沙漏", "shu_liang": 10000,
		"miao_shu": "拥有【时之蝉蜕】×%d", "ying_xiong": "",
	},
]

static func quan_bu() -> Array:
	return ACH_DATA

static func qu(xu_hao: String) -> Dictionary:
	for cfg in ACH_DATA:
		if str(cfg.get("xu_hao", "")) == xu_hao:
			return cfg
	return {}

static func lai_yuan_ying_xiong(ying_xiong: String) -> String:
	if ying_xiong.is_empty():
		return ""
	for cfg in ACH_DATA:
		if str(cfg.get("ying_xiong", "")) == ying_xiong:
			return str(cfg.get("xu_hao", ""))
	return ""

static func you_wu_zhi_jiang_li(cfg: Dictionary) -> bool:
	return not str(cfg.get("wu_pin", "")).is_empty() and int(cfg.get("shu_liang", 0)) > 0

# 条件类型4要求 zhi 为正整数（阈值为时之蝉蜕个数）；其余类型沿用原有宽松口径
static func tiao_jian_zhi_he_fa(cfg: Dictionary) -> bool:
	if int(cfg.get("tiao_jian", -1)) != TIAO_JIAN_TY_CHI_YOU:
		return true
	var zhi = cfg.get("zhi", 0)
	if zhi is bool:
		return false
	if zhi is int or zhi is float:
		var n: float = float(zhi)
		return n > 0 and n == floor(n)
	if zhi is String and zhi.is_valid_int():
		return int(zhi) > 0
	return false

static func he_fa(cfg: Dictionary) -> bool:
	if cfg.is_empty():
		return false
	var xu_hao: String = str(cfg.get("xu_hao", ""))
	if xu_hao.length() != 4 or not xu_hao.is_valid_int():
		return false
	if str(cfg.get("ming", "")).is_empty():
		return false
	if str(cfg.get("tu_biao", "")).is_empty():
		return false
	if str(cfg.get("miao_shu", "")).is_empty():
		return false
	var tiao_jian: int = int(cfg.get("tiao_jian", -1))
	if tiao_jian < 0 or tiao_jian > TIAO_JIAN_TY_CHI_YOU:
		return false
	if int(cfg.get("shu_liang", -1)) < 0:
		return false
	return tiao_jian_zhi_he_fa(cfg)
