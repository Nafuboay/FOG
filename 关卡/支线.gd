# 【支线模式】关卡逻辑
# 与主线共用同一套关卡数据：地图尺寸、怪物配置、BOSS配置全部沿用主线
# 与主线的差异有五类：
#   1. 属性倍率：排雷怪×3、踩雷怪×4（等级/生命/力量/防御/穿透）
#      显示大小：排雷0.75，踩雷1.0
#      BOSS：等级×4、血量 = 基础HP×32×BOSS等级（=×128）、大小2
#   2. 生成逻辑：不生成魔法树，改为生成奇花（每棵原魔法树对应 4 种花各 1 株，
#      总数 = zhang_ai_n0 × 4 朵；摆放顺序 BOSS → 奇花 → 普通怪物）
#   3. 花香加成：普通怪扫周围 8 格，BOSS 扫周围 12 格，分别累加
#   4. 采摘：点花→英雄瞬移到花格→1% 成功（花消失+临时背包+1该花+至多99非致命伤害）
#      99% 失败（花消失+恢复1生命 满血不回）；花消失清除本朵花对周围怪物的加成
#   5. 不生成 NPC：花精灵·沙华只属于主线，支线全图无 NPC（原 NPC 格按普通格处理）
# 胜利流程用支线专属 _zhi_xian_win()，经验/进度/存档单独处理

extends 关卡基类

# ---- 覆写 _ready：先设支线倍率，再执行基类 _ready（C_GZ 内会调用我们覆写的生成函数）----
func _ready() -> void:
	_zhi_xian_bei_zhi()
	super()
	# 光照遮罩由基类创建（白天默认：不压暗、无英雄夜视）；
	# 支线切换为夜晚：压暗 + 英雄夜视 2.5 格 + 余烬主色
	if zhao_ming != null:
		zhao_ming.she_zhi(1.0, true)

# ---- 支线专属属性倍率 ----
func _zhi_xian_bei_zhi() -> void:
	pai_lei_bei = 3
	pai_lei_scale = 0.75
	cai_lei_bei = 4
	cai_lei_scale = 1.0
	BOSS_lv_bei = 4
	BOSS_xue_bei = 32.0
	BOSS_scale = 2.0

# ---- 覆写读取：关卡数据读完后设置 BOSS 主格合法区间 ----
# 保证 BOSS 外圈 12 格不越界、不压英雄初始 2x2（界面 (1,1)~(2,2)）
func du_qu_guan_kia() -> void:
	super()
	BOSS_zhu_ge_min_x = 3
	BOSS_zhu_ge_max_x = GZ_x - 3
	BOSS_zhu_ge_min_y = 3
	BOSS_zhu_ge_max_y = GZ_y - 3

# ---- 支线覆写：不再生成魔法树，改为由花取代 ----
func zhang_ai_n(_n: int) -> void:
	# 支线没有魔法树，直接返回；花在 sheng_cheng_BOSS() 之后按关卡配置生成
	return

# ---- 支线覆写：先生成 BOSS（与主线/诛邪相同），再生成奇花 ----
func sheng_cheng_BOSS() -> void:
	super()
	# 花贴图由奇花系统管理（load_zi_yuan 时已加载）；无花贴图就不生成花
	if qi_hua == null or qi_hua.tile_hua.is_empty():
		return
	# 每种花数量：关卡可用 hua_n 覆盖，缺省沿用障碍数量
	var mei_zhong = int(guan_kia.get("hua_n", zhang_ai_n0))
	qi_hua.hua_sheng_cheng(mei_zhong)

# ---- 支线覆写：不生成 NPC（花精灵·沙华仅属于主线）----
func npc_chu_sheng() -> void:
	return

# ---- 支线覆写：收集可用位置时跳过已被花占用的格子 ----
func guai_wu_n0() -> void:
	var min_x = helo_x - 1
	var max_x = helo_x
	var min_y = helo_y - 1
	var max_y = helo_y
	var guai_wu_fan_wei = []
	for y in range(GZ_y):
		for x in range(GZ_x):
			if x >= min_x and x <= max_x and y >= min_y and y <= max_y:
				continue
			if GZ[y][x]["BOSS"] == true:
				continue
			if GZ[y][x].get("hua", false) == true:
				continue  # 花先于怪物放置，怪物要避开花格
			guai_wu_fan_wei.append(Vector2(x, y))
	guai_wu_fan_wei.shuffle()
	var n2 = guan_kia.get("guai_wu", ["null"])
	var n0 = 0
	for n1 in range(n2.size()):
		var n3 = n2[n1]
		var n4 = 0
		if n1 < guai_wu_n.size():
			n4 = guai_wu_n[n1]
		else:
			n4 = 0
		for j in range(n4):
			if n0 >= guai_wu_fan_wei.size():
				break
			var xy = guai_wu_fan_wei[n0]
			var x = int(xy.x)
			var y = int(xy.y)
			GZ[y][x]["guai_wu"] = true
			GZ[y][x]["guai_wu_id"] = n3
			guai_wu_xy.append(xy)
			n0 += 1

# ---- 支线胜利流程钩子（供死亡处理.gd 通过 has_method 调用）----
func _zhi_xian_win() -> void:
	if guan_ui != null:
		guan_ui.C_zhi_xian_sheng_li()
