extends Node3D
## 移动模拟器 MoveSim2 0.1.25:原创 HK416 加入阵容 idx0(A2B Vanguard 机匣+原厂 marksman 长枪管/quad 四联弹匣/vertical 前握把改装,红点默认,800rpm/40发);原 Vanguard 显示名改 MK416(id 不变,存档/改枪选择不串);阵容 HK416/MK416/SCAR-H/AK-47/M9刀;未用 LK 上传的 118/HK416/头盔任何资产。0.1.24:改枪瞄具版(全枪可换 A2B 全部瞄具+机瞄,每枪独立保存);掉落物手动拾取+查看全部(不自动拾取);红点窗框加粗(SCAR-H 全息加圆润厚框/HK416 镜身微扩);AK/HK/SCAR 机瞄准星柱再加粗缩短、护耳加粗压低。0.1.23:GLoot v2.4.13(MIT,Peter Kish)背包 6x7 网格/拖拽/旋转/堆叠/丢弃拾取/存档;搜索与改枪未做(LK 暂缓);HK416 瞄具不变(原红点,镜内黑环变薄只留一点轮廓);AK/HK 机瞄短粗化;Mongrel 换 A2B Reaver 显示名 SCAR-H(全息红点 holo_sight,600rpm/20发,后坐力介于 HK416 与 AK 之间)
## 0.1.22(独立包 com.lk.movesim2,不覆盖旧版 com.lk.movesim)
## 0.1.21: 枪+手模换 Project A2B 免费 Core Pack(Vanguard红点/Mongrel四倍ACOG/AK-47机瞄+M9刀,机器人双臂)
## 动画用 A2B 自带 JSON clips(equip/idle/fire/reload/inspect/unequip),双手按 grip/support socket 定位+每枪手指姿态
## 疾跑持枪套用旧版姿势逻辑;后续背包/搜索/改枪分阶段加进本新版,不在本次
## 0.1.20: 按 LK 要求删除原 AK 长枪与 SCAR 开镜贴图;阵容 SCAR/AUG/AKS-74U+M9刀,SCAR 开镜恢复模型红点(枪身/手模可见)
## 0.1.17: 脚步音效重上,每种7-8段不同步段随机不重复;后坐力 74U最大 SCAR居中 AUG最小
## 0.1.14: 逐枪瞄具按参考 SCAR开放式红点/AUG四倍大圆镜筒十字红点/AK机瞄左手扶护木
## 0.1.13: AK开镜按和平精英参考(机匣导轨下中延伸/照门大准星居中,Ayush整套开镜不再藏枪),袖子缩小,后坐力加强(枪口上跳+相机上抬连发累积停火回正)
## 0.1.12: 持刀姿态重做(对标暗区式右手握柄+刀身左前斜出)
## 0.1.10(手模): 手模位置/比例/左手姿态/开镜缩放重调,减少穿模与巨手
## 0.1.10: 疾跑持枪改为标准 FPS 姿态(枪适度下沉+枪口略朝左前下,不再横置右半屏)
## 0.1.9: 合并左手按枪数据驱动(lh_swing/lh_ads_swing/疾跑收手),开镜隐手臂/枪缩小后移/Ayush 缩小
## 单独游戏:手模套现成动画(GDQuest/Ayush 整套 AK),不再自写 IK 拧手。原生安卓键鼠 + 自定义绑定 + 真实视角摇晃 + 触摸。
## raidpoint 只借鉴设计思路(数据驱动武器表/ADS 与腰射灵敏度分开),代码全部自写。

const VERSION := "0.1.26"

# ---------- 数据驱动武器表 ----------
# A2B 坐标:+Z 枪口 +X 枪左;eye/attach_pos/muzzle 为 A2B 空间,ads 为 gun_root 空间
const GUNS := [
	{"name": "HK416", "id": "hk416", "path": "res://assets/models/a2b/vanguard.glb",
		"attach": "res://assets/models/a2b/red_dot.glb", "attach_pos": Vector3(0, 0.026, -0.11),
		"eye": Vector3(0, 0.05, -0.283), "muzzle": Vector3(0, 0, 0.482),
		"ads": Vector3(0.0, -0.049, -0.22), "ads_fov": 52.0, "reddot": true, "ads_scale": 0.98,
		"hk416_parts": true,
		"rpm": 800.0, "mag": 40, "kick": 0.46, "reload": 2.5},
	{"name": "MK416", "id": "vanguard", "path": "res://assets/models/a2b/vanguard.glb",
		"attach": "res://assets/models/a2b/red_dot.glb", "attach_pos": Vector3(0, 0.026, -0.11),
		"eye": Vector3(0, 0.05, -0.283), "muzzle": Vector3(0, 0, 0.362),
		"ads": Vector3(0.0, -0.049, -0.22), "ads_fov": 52.0, "reddot": true, "ads_scale": 0.98,
		"rpm": 750.0, "mag": 30, "kick": 0.50, "reload": 2.3},
	{"name": "SCAR-H", "id": "reaver", "path": "res://assets/models/a2b/reaver.glb",
		"attach": "res://assets/models/a2b/holo_sight.glb", "attach_pos": Vector3(0, 0.036, -0.12),
		"eye": Vector3(0, 0.062, -0.293), "muzzle": Vector3(0, 0, 0.43),
		"ads": Vector3(0.0, -0.060, -0.28), "ads_fov": 52.0, "reddot": true, "ads_scale": 1.0,
		"rpm": 600.0, "mag": 20, "kick": 0.62, "reload": 2.35},
	{"name": "AK-47", "id": "ak47", "path": "res://assets/models/a2b/ak47.glb",
		"attach": "", "attach_pos": Vector3(0, 0.030, -0.06),
		"eye": Vector3(0, 0.054, -0.20), "muzzle": Vector3(0, 0, 0.402),
		"ads": Vector3(0.0, -0.042, -0.31), "ads_fov": 48.0, "ads_scale": 0.92, "hip_scale": 0.92, "hip_pos": Vector3(0.16, -0.16, -0.80),
		"rpm": 600.0, "mag": 30, "kick": 0.78, "reload": 2.4},
	{"name": "M9刺刀", "id": "knife", "path": "", "knife": true,
		"ads": Vector3(0.12, -0.14, -0.36), "ads_fov": 75.0, "ads_scale": 0.92,
		"rpm": 130.0, "mag": 0, "kick": 0.0, "reload": 0.0},
]

# ---------- 改枪:全部 A2B 瞄具(每枪可换,独立保存) ----------
# id, 显示名, 倍率, eye socket 高度(开镜对齐用)
const OPTICS := [
	["none", "机瞄", 1.0, 0.024],
	["red_dot", "红点", 1.0, 0.024],
	["holo_sight", "全息", 1.0, 0.026],
	["reflex_sight", "Reflex", 1.0, 0.024],
	["tube_red_dot", "筒式红点", 1.0, 0.028],
	["micro_dot", "微型红点", 1.05, 0.025],
	["diamond_sight", "菱形机瞄", 1.0, 0.028],
	["ghost_ring", "圆环机瞄", 1.0, 0.028],
	["trident_sight", "三叉机瞄", 1.0, 0.028],
	["prism_sight", "棱镜2x", 2.0, 0.0255],
	["compact_scope", "紧凑2x", 2.0, 0.027],
	["scout_scope", "侦察2.5x", 2.5, 0.039],
	["acog", "ACOG 4x", 4.0, 0.030],
	["hunting_scope", "猎用6x", 6.0, 0.0384],
	["sniper_scope", "狙击8x", 8.0, 0.040],
	["ranging_scope", "测距12x", 12.0, 0.044],
	["target_scope", "靶用12x", 12.0, 0.041],
]
var gun_optics := {"hk416": "red_dot", "vanguard": "red_dot", "reaver": "holo_sight", "ak47": "none"}
var bp_ground_open := false
var bp_gunsmith_open := false
var bp_near: Dictionary = {}

func _optic_row(oid: String) -> Array:
	for row in OPTICS:
		if row[0] == oid:
			return row
	return OPTICS[0]

func _current_optic_id() -> String:
	return str(gun_optics.get(str(GUNS[gun_idx].id), "none"))

func _current_mag() -> float:
	return float(_optic_row(_current_optic_id())[2])

# ---------- 动作与默认绑定 ----------
# kind: key=物理键码, mouse=鼠标键序号(1左 2右 3中 4滚轮上 5滚轮下 8/9侧键)
const ACTIONS := [
	["forward", "前进", "key", KEY_W],
	["back", "后退", "key", KEY_S],
	["left", "左移", "key", KEY_A],
	["right", "右移", "key", KEY_D],
	["sprint", "疾跑", "key", KEY_SHIFT],
	["crouch", "蹲下", "key", KEY_CTRL],
	["prone", "趴下", "key", KEY_C],
	["jump", "跳跃", "key", KEY_SPACE],
	["lean_left", "左探头", "key", KEY_Q],
	["lean_right", "右探头", "key", KEY_E],
	["fire", "开火", "mouse", 1],
	["ads", "开镜", "mouse", 2],
	["reload", "换弹", "key", KEY_R],
	["next_weapon", "切枪(滚轮也可)", "key", KEY_TAB],
	["knife", "M9刺刀", "key", KEY_3],
	["inspect", "检视武器", "key", KEY_I],
	["backpack", "背包", "key", KEY_B],
	["pickup", "拾取", "key", KEY_F],
	["ground", "查看地面物品", "key", KEY_G],
	["gunsmith", "改枪", "key", KEY_T],
	["menu", "绑定/设置", "key", KEY_ESCAPE],
]

var bindings := {}          # action -> {"kind":..., "code":int}
# A2B 机器人双臂(截取自 scout_hands 整身,只留双臂);双手按枪 grip/support socket 定位
var a2b_root: Node3D
var arms_root: Node3D
var arm_nodes := {}
var hand_opt := 0            # 0=防毒面具士兵手臂(默认) 1=A2B机器人手
var gm_root: Node3D
var gm_skel: Skeleton3D
var gm_bones := {}           # "UpperArm.L" -> bone idx       # upper_arm_l/forearm_l/hand_l/... -> Node3D
var gun_parts := {}       # A2B 枪部件名 -> Node3D
var gun_rest := {}        # 部件名 -> rest position
var gun_clips := {}       # clip名 -> 解析后的 JSON
var clip_name := ""
var clip_t := 0.0
var grip_socket: Node3D
var support_socket: Node3D
var sprint_dist := 110.0  # 疾跑点离轮盘中心的距离(px,设置可调60..220);触摸越过疾跑点即疾跑
var mouse_mode_opt := 0       # 0=指针捕获 1=隐藏并边缘回中(安卓捕获失效兜底)
var sprint_t := 0.0           # 战术疾跑姿态混合
var is_sprinting := false
var joy_sprinting := false  # 摇杆推过触发高度时疾跑,不锁定:松回线下/松手立即停
var raise_t := 0.0            # 疾跑中按开火后的抬枪延迟
var sprint_suppress := false  # 开火按住期间抑制疾跑
var warp_ignore := false      # 边缘回中后忽略一次鼠标移动事件
var scope_vp: SubViewport
var scope_cam: Camera3D
var scope_rect: TextureRect
var sway_amount := 1.0      # 视角摇晃强度 0..1
var mouse_sens := 0.0022
var ads_sens_mul := 0.55    # ADS 灵敏度与腰射分开(借鉴思路)

var player: CharacterBody3D
var head: Node3D
var camera: Camera3D
var gun_root: Node3D
var gun_model: Node3D
var muzzle: Node3D
var flash_light: OmniLight3D
var flash_quad: MeshInstance3D
var yaw := 0.0
var pitch := 0.0
var vel_y := 0.0
var jump_buffer := 0.0
var coyote := 0.0
var reload_total := 2.2
var knife_root: Node3D
var swing_t := 0.0  # 挥砍动画剩余时间
var swing_total := 0.46
var switch_t := 0.0  # 切枪过渡剩余时间:新枪从下方抬起入画
var stance := 0             # 0站 1蹲 2趴
var eye_h := 1.62
var lean := 0.0             # -1..1
var ads := false
var ads_t := 0.0
var gun_idx := 0
var ammo := 30
var reloading := 0.0
var fire_cd := 0.0
var shots_fired := 0
var hits := 0

var bob_phase := 0.0
var bob_amt := 0.0
var land_dip := 0.0
var land_vel := 0.0
var was_on_floor := true
var fall_speed := 0.0
var sway_pos := Vector2.ZERO   # 枪身惯性滞后(位置)
var sway_rot := Vector2.ZERO   # 枪身惯性滞后(旋转)
var look_vel := Vector2.ZERO
var recoil := 0.0
var recoil_cam := 0.0  # 相机后坐上抬,连发累积停火回正
var recoil_cam_y := 0.0
var bloom := 0.0  # 连发散布累积,停火衰减
var time_alive := 0.0

var menu_open := false
var listening_action := ""
# 0.1.1:按键状态自己用事件跟踪,不再全局轮询 Input.is_mouse_button_pressed。
# 根因:emulate_mouse_from_touch=true 时,手指摸摇杆/划视角会被模拟成鼠标左键按住,
# 轮询 is_mouse_button_pressed(1) 恒为 true -> 摸着屏幕按什么键都像在开火。
# 现在只认真实设备事件:触摸模拟出的鼠标事件 device=-1(DEVICE_ID_TOUCH_MOUSE),一律忽略。
var keys_down := {}         # physical keycode -> true
var mouse_down := {}        # 真实鼠标 button_index -> true
var flash_t := 0.0          # 枪口火焰剩余显示时间
var prev_state := {}        # action -> bool 上一帧
var targets: Array = []     # {body, home_rot, down_t}

# 触摸状态
var joy_touch := -1
var joy_origin := Vector2.ZERO
var joy_vec := Vector2.ZERO
var joy_touch_pos := Vector2.ZERO  # 手指触摸位置(疾跑判定看它是否越过疾跑点)
var look_touch := -1
var look_last := Vector2.ZERO
var btn_touch := {}         # touch_index -> button id
var touch_held := {}        # button id -> bool
var touch_ads_toggle := false
var ads_press_at := {}      # touch_index -> 按下时刻(混合开镜判短点/长按)
# ---- 体验设置(全部保存重启不丢) ----
var ads_mode := 2           # 开镜方式:0长按开镜 1点击开镜 2混合开镜
var ads_slide := true       # 开镜可滑动屏幕:按住开镜按钮滑动转视角
var lean_slide := true      # 探头可滑动屏幕:按住探头按钮滑动转视角
var fire_mode := 0          # 0自动 1三连点射
var burst_left := 0
var vibrate_on := true      # 开火震动
var touch_sens_mul := 1.0   # 腰射触摸灵敏度倍率
var gyro_on := false
var gyro_sens := 1.0
var fov_base := 75.0
var fps_opt := 120
var crosshair_size := 1.0
var crosshair_color_idx := 0
const CROSSHAIR_COLORS := [Color(0.4, 1.0, 0.55), Color(1, 1, 1), Color(1, 0.25, 0.25), Color(1, 0.85, 0.2)]
var global_btn_alpha := 1.0 # 按钮透明度全局
var joy_follow := false     # 摇杆跟随(落点为原点)/固定
var master_volume := 0.85   # 总音量 0..1
var step_idx := 0           # 脚步声轮换序号
var step_acc := 0.0         # 脚步计时
var reload_gen := 0         # 换弹音效代次:切枪/新换弹时取消旧的待播段
var shot_player: AudioStreamPlayer  # 枪声专用播放器:新一发停掉上一发尾巴,不糊成一片
var ambient_player: AudioStreamPlayer

var layout := {}            # button id -> {fx, fy, scale, alpha} 触摸布局自定义
var layout_edit := false
var layout_sel := "fire"
var layout_drag := false
var layout_grab_off := Vector2.ZERO
var layout_title: Label
var menu_dim: ColorRect
var menu_close_btn: Button
var menu_scroll: ScrollContainer
var layout_panel: PanelContainer
var layout_body: HBoxContainer
var layout_collapse_btn: Button
var layout_collapsed := false
var layout_controls: Array = []  # 编辑面板内真正可交互的控件,选键时避开它们,其余面板区域可穿透选键
var layout_size_slider: HSlider
var layout_alpha_slider: HSlider
var hud: Control
var menu_panel: PanelContainer
var bind_rows := {}
var status_label: Label
var ammo_label: Label
var font: Font

var shot_mode := ""
var simtest := false
var keytest := false
var sim_step := 0
var sim_start_pos := Vector3.ZERO
var sim_start_yaw := 0.0

func _ready() -> void:
	font = load("res://assets/fonts/cjk.ttf")
	_load_config()
	Engine.max_fps = fps_opt
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			shot_mode = a.trim_prefix("--shot=")
		if a == "--simtest":
			simtest = true
		if a == "--keytest":
			keytest = true
	_build_world()
	_build_player()
	_build_hud()
	_build_menu()
	_bp_init()
	var env_optic := OS.get_environment("MOVESIM_OPTIC")
	if env_optic.contains(":"):
		var parts := env_optic.split(":")
		gun_optics[str(GUNS[int(parts[0])].id)] = parts[1]
	_equip_gun(0)
	_start_ambient()
	if shot_mode in ["backpack", "backpackdrag", "pickup", "groundlist"]:
		if OS.get_environment("MOVESIM_BP_RESET") == "1":
			_bp_reset_initial()
			_save_config()
		if shot_mode in ["backpack", "backpackdrag"]:
			_bp_open(true)
			bp_selected = bp_inv.get_item_by_id("gpu")
	elif shot_mode == "bind":
		_open_menu(true)
	elif shot_mode == "layout":
		_set_layout_edit(true)
	elif shot_mode == "" and not simtest and not keytest:
		_apply_mouse_mode()
	if shot_mode != "" or simtest or keytest:
		_run_capture()

func _apply_mouse_mode() -> void:
	# 安卓指针捕获:部分机型 MOUSE_MODE_CAPTURED 不生效(光标仍是绝对位置,到边转不动)。
	# 模式0请求捕获;模式1隐藏光标+到边缘回中兜底。菜单/布局编辑时释放。
	if menu_open or bp_open or layout_edit or shot_mode != "" or simtest or keytest:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif mouse_mode_opt == 0:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

# ================= 配置/绑定持久化 =================
func _default_bindings() -> Dictionary:
	var d := {}
	for row in ACTIONS:
		d[row[0]] = {"kind": row[2], "code": int(row[3])}
	return d

func _load_config() -> void:
	bindings = _default_bindings()
	var cfg := ConfigFile.new()
	if cfg.load("user://movesim.cfg") == OK:
		for row in ACTIONS:
			var act: String = row[0]
			if cfg.has_section_key("bind", act):
				var v: String = str(cfg.get_value("bind", act))
				var parts := v.split(":")
				# 校验存档绑定:kind 必须是 key/mouse 且 code>0,否则保留默认(防坏存档把任意键当开火)
				if parts.size() == 2 and (parts[0] == "key" or parts[0] == "mouse") and int(parts[1]) > 0:
					bindings[act] = {"kind": parts[0], "code": int(parts[1])}
		sway_amount = clampf(float(cfg.get_value("set", "sway", 1.0)), 0.0, 1.0)
		mouse_sens = clampf(float(cfg.get_value("set", "sens", 0.0022)), 0.0005, 0.008)
		# 旧手模设置键(hand/hand2/hand3)直接忽略:0.1.21 起只有 A2B 手模
		sprint_dist = clampf(float(cfg.get_value("set", "sprint_dist", 110.0)), 60.0, 220.0)
		mouse_mode_opt = clampi(int(cfg.get_value("set", "mouse_mode", 0)), 0, 1)
		hand_opt = clampi(int(cfg.get_value("set", "hand_opt", 0)), 0, 1)
		ads_mode = clampi(int(cfg.get_value("set", "ads_mode", 2)), 0, 2)
		# 旧档里已删除功能的设置键直接忽略,不影响启动
		ads_slide = bool(cfg.get_value("set", "ads_slide", true))
		lean_slide = bool(cfg.get_value("set", "lean_slide", true))
		fire_mode = clampi(int(cfg.get_value("set", "fire_mode", 0)), 0, 1)
		vibrate_on = bool(cfg.get_value("set", "vibrate", true))
		touch_sens_mul = clampf(float(cfg.get_value("set", "touch_sens", 1.0)), 0.3, 2.5)
		ads_sens_mul = clampf(float(cfg.get_value("set", "ads_sens", 0.55)), 0.1, 1.5)
		gyro_on = bool(cfg.get_value("set", "gyro", false))
		gyro_sens = clampf(float(cfg.get_value("set", "gyro_sens", 1.0)), 0.2, 3.0)
		fov_base = clampf(float(cfg.get_value("set", "fov", 75.0)), 60.0, 100.0)
		fps_opt = int(cfg.get_value("set", "fps", 120))
		if fps_opt not in [60, 90, 120]:
			fps_opt = 120
		crosshair_size = clampf(float(cfg.get_value("set", "cross_size", 1.0)), 0.5, 2.0)
		crosshair_color_idx = clampi(int(cfg.get_value("set", "cross_color", 0)), 0, 3)
		global_btn_alpha = clampf(float(cfg.get_value("set", "btn_alpha", 1.0)), 0.2, 1.0)
		joy_follow = bool(cfg.get_value("set", "joy_follow", false))
		master_volume = clampf(float(cfg.get_value("set", "volume", 0.85)), 0.0, 1.0)
		for b in BTNS + [JOY_BTN]:
			if cfg.has_section_key("layout", b[0]):
				var parts := str(cfg.get_value("layout", b[0])).split(",")
				if parts.size() == 4:
					layout[b[0]] = {"fx": clampf(float(parts[0]), 0.03, 0.97),
						"fy": clampf(float(parts[1]), 0.05, 0.95),
						"scale": clampf(float(parts[2]), 0.6, 1.6),
						"alpha": clampf(float(parts[3]), 0.2, 1.0)}
		for gid in gun_optics:
			var ov := str(cfg.get_value("gunsmith", gid, ""))
			if ov != "":
				gun_optics[gid] = ov
		bp_saved_raw = str(cfg.get_value("backpack", "data", ""))
		bp_dropped_raw = str(cfg.get_value("backpack", "dropped", ""))

func _save_config() -> void:
	var cfg := ConfigFile.new()
	for act in bindings:
		cfg.set_value("bind", act, "%s:%d" % [bindings[act].kind, int(bindings[act].code)])
	cfg.set_value("set", "sway", sway_amount)
	cfg.set_value("set", "sens", mouse_sens)
	cfg.set_value("set", "sprint_dist", sprint_dist)
	cfg.set_value("set", "mouse_mode", mouse_mode_opt)
	cfg.set_value("set", "hand_opt", hand_opt)
	cfg.set_value("set", "ads_mode", ads_mode)
	cfg.set_value("set", "ads_slide", ads_slide)
	cfg.set_value("set", "lean_slide", lean_slide)
	cfg.set_value("set", "fire_mode", fire_mode)
	cfg.set_value("set", "vibrate", vibrate_on)
	cfg.set_value("set", "touch_sens", touch_sens_mul)
	cfg.set_value("set", "ads_sens", ads_sens_mul)
	cfg.set_value("set", "gyro", gyro_on)
	cfg.set_value("set", "gyro_sens", gyro_sens)
	cfg.set_value("set", "fov", fov_base)
	cfg.set_value("set", "fps", fps_opt)
	cfg.set_value("set", "cross_size", crosshair_size)
	cfg.set_value("set", "cross_color", crosshair_color_idx)
	cfg.set_value("set", "btn_alpha", global_btn_alpha)
	cfg.set_value("set", "joy_follow", joy_follow)
	cfg.set_value("set", "volume", master_volume)
	for id in layout:
		var l: Dictionary = layout[id]
		cfg.set_value("layout", id, "%.4f,%.4f,%.3f,%.3f" % [l.fx, l.fy, l.scale, l.alpha])
	# 背包随现有存档保存(GLoot serialize);bp_inv 未建好时保留读到的原文,不清档
	if bp_inv != null:
		cfg.set_value("backpack", "data", JSON.stringify(bp_inv.serialize()))
		cfg.set_value("backpack", "dropped", _bp_serialize_dropped())
	elif bp_saved_raw != "":
		cfg.set_value("backpack", "data", bp_saved_raw)
		cfg.set_value("backpack", "dropped", bp_dropped_raw)
	for gid in gun_optics:
		cfg.set_value("gunsmith", gid, str(gun_optics[gid]))
	cfg.save("user://movesim.cfg")

func _bind_name(act: String) -> String:
	var b: Dictionary = bindings[act]
	if b.kind == "mouse":
		match int(b.code):
			1: return "鼠标左键"
			2: return "鼠标右键"
			3: return "鼠标中键"
			4: return "滚轮上"
			5: return "滚轮下"
			8: return "鼠标侧键1"
			9: return "鼠标侧键2"
			_: return "鼠标键%d" % int(b.code)
	var s := OS.get_keycode_string(int(b.code) as Key)
	return s if s != "" else "键%d" % int(b.code)

func _action_down(act: String) -> bool:
	if touch_held.get(act, false):
		return true
	var b: Dictionary = bindings[act]
	if b.kind == "mouse":
		var c := int(b.code)
		if c == 4 or c == 5:
			return false  # 滚轮是事件型,不轮询
		if mouse_down.get(c, false):
			return true
		# 兜底:安卓鼠标左右键同按时个别机型只报一个按下事件;
		# 无任何手指触摸时才轮询真实鼠标状态(有触摸时轮询会被摸屏模拟污染,正是旧误触根因)
		if OS.has_feature("android") and joy_touch < 0 and look_touch < 0 and btn_touch.is_empty():
			return Input.is_mouse_button_pressed(c as MouseButton)
		return false
	var code := int(b.code)
	if code == 0:
		return false  # 坏绑定(键码0)绝不能当"任意键"
	return keys_down.get(code, false)

func _action_just(act: String) -> bool:
	var now := _action_down(act)
	var was: bool = prev_state.get(act, false)
	return now and not was

func _poll_prev() -> void:
	for row in ACTIONS:
		prev_state[row[0]] = _action_down(row[0])

# ================= 世界 =================
func _mat(c: Color, rough := 0.9, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m

func _box(parent: Node, pos: Vector3, size: Vector3, c: Color, collide := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = _mat(c)
	mi.mesh = bm
	mi.position = pos
	parent.add_child(mi)
	if collide:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		body.add_child(cs)
		mi.add_child(body)
	return mi

func _build_world() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.32, 0.40, 0.48)
	sm.sky_horizon_color = Color(0.55, 0.58, 0.58)
	sm.ground_bottom_color = Color(0.18, 0.19, 0.18)
	sm.ground_horizon_color = Color(0.45, 0.47, 0.45)
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.5
	env.fog_enabled = true
	env.fog_light_color = Color(0.52, 0.56, 0.56)
	env.fog_density = 0.0035
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

	# 地面一半水泥板(x<0)一半钢板(x>=0),脚步声按区域对应材质
	_box(self, Vector3(-22.5, -0.25, 0), Vector3(45, 0.5, 90), Color(0.42, 0.42, 0.40))
	var steel := _box(self, Vector3(22.5, -0.25, 0), Vector3(45, 0.5, 90), Color(0.23, 0.26, 0.30))
	(steel.mesh as BoxMesh).material = _mat(Color(0.23, 0.26, 0.30), 0.35, 0.85)
	# 水泥板接缝
	for i in range(-8, 0):
		_box(self, Vector3(i * 5.0, 0.005, 0), Vector3(0.08, 0.01, 80), Color(0.30, 0.30, 0.29), false)
	for i in range(-8, 9):
		_box(self, Vector3(-22.5, 0.005, i * 5.0), Vector3(45, 0.01, 0.08), Color(0.30, 0.30, 0.29), false)
	# 钢板接缝(更密、深色)
	for i in range(1, 18):
		_box(self, Vector3(i * 2.5, 0.005, 0), Vector3(0.05, 0.01, 80), Color(0.13, 0.15, 0.18), false)
	for i in range(-16, 17):
		_box(self, Vector3(22.5, 0.005, i * 2.5), Vector3(45, 0.01, 0.05), Color(0.13, 0.15, 0.18), false)
	# 分界黄线
	_box(self, Vector3(0, 0.008, 0), Vector3(0.18, 0.012, 80), Color(0.75, 0.58, 0.12), false)

	var wall_c := Color(0.30, 0.32, 0.31)
	var dark_c := Color(0.17, 0.19, 0.19)
	var crate_c := Color(0.28, 0.26, 0.20)
	# 掩体墙/箱子/轮胎墙
	_box(self, Vector3(-6, 0.6, -10), Vector3(5, 1.2, 0.4), wall_c)
	_box(self, Vector3(5, 0.9, -14), Vector3(0.4, 1.8, 6), wall_c)
	_box(self, Vector3(-3, 0.5, -18), Vector3(1, 1, 1), crate_c)
	_box(self, Vector3(-3, 1.5, -18), Vector3(1, 1, 1), crate_c)
	_box(self, Vector3(-1.9, 0.5, -18), Vector3(1, 1, 1), dark_c)
	_box(self, Vector3(8, 0.5, -8), Vector3(1.2, 1, 1.2), crate_c)
	_box(self, Vector3(8, 1.5, -8), Vector3(1, 1, 1), crate_c)
	_box(self, Vector3(-10, 1.1, -22), Vector3(8, 2.2, 0.4), dark_c)
	_box(self, Vector3(12, 1.1, -24), Vector3(0.4, 2.2, 10), wall_c)
	_box(self, Vector3(0, 0.45, -6), Vector3(3.2, 0.9, 0.35), dark_c)
	# 楼梯台(测落地沉降/跳)
	for i in 4:
		_box(self, Vector3(-9, 0.2 + i * 0.4, -4 - i * 0.9), Vector3(2.4, 0.4 + i * 0.8, 0.9), wall_c)
	# 边界墙
	_box(self, Vector3(0, 2, -40), Vector3(82, 4, 0.5), dark_c)
	_box(self, Vector3(0, 2, 40), Vector3(82, 4, 0.5), dark_c)
	_box(self, Vector3(-40, 2, 0), Vector3(0.5, 4, 82), dark_c)
	_box(self, Vector3(40, 2, 0), Vector3(0.5, 4, 82), dark_c)
	# 靶子:钢靶圆盘,打中倒下再立起
	var spots := [Vector3(-6, 0, -16), Vector3(0, 0, -22), Vector3(6, 0, -18),
		Vector3(-12, 0, -28), Vector3(3, 0, -32), Vector3(10, 0, -30), Vector3(-4, 0, -36)]
	for p in spots:
		_make_target(p)

func _make_target(p: Vector3) -> void:
	var root := Node3D.new()
	root.position = p
	add_child(root)
	_box(root, Vector3(0, 0.5, 0), Vector3(0.12, 1.0, 0.12), Color(0.2, 0.2, 0.2))
	var pivot := Node3D.new()
	pivot.position = Vector3(0, 1.0, 0)
	root.add_child(pivot)
	var disc := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.42
	cyl.bottom_radius = 0.42
	cyl.height = 0.06
	cyl.material = _mat(Color(0.75, 0.72, 0.68), 0.5, 0.6)
	disc.mesh = cyl
	disc.rotation_degrees = Vector3(90, 0, 0)
	disc.position = Vector3(0, 0.45, 0)
	pivot.add_child(disc)
	var ring := MeshInstance3D.new()
	var rc := CylinderMesh.new()
	rc.top_radius = 0.2
	rc.bottom_radius = 0.2
	rc.height = 0.07
	rc.material = _mat(Color(0.65, 0.16, 0.12), 0.6)
	ring.mesh = rc
	ring.rotation_degrees = Vector3(90, 0, 0)
	ring.position = Vector3(0, 0.45, 0.005)
	pivot.add_child(ring)
	var body := StaticBody3D.new()
	body.set_meta("target_pivot", pivot)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.9, 0.95, 0.15)
	cs.shape = bs
	cs.position = Vector3(0, 0.45, 0)
	body.add_child(cs)
	pivot.add_child(body)
	targets.append({"pivot": pivot, "down_t": 0.0})

# ================= 玩家与枪 =================
func _build_player() -> void:
	player = CharacterBody3D.new()
	player.position = Vector3(0, 0.1, 4)
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.7
	cs.shape = cap
	cs.position = Vector3(0, 0.85, 0)
	player.add_child(cs)
	add_child(player)
	head = Node3D.new()
	head.position = Vector3(0, eye_h, 0)
	player.add_child(head)
	camera = Camera3D.new()
	camera.fov = 75.0
	camera.near = 0.05
	camera.far = 200.0
	head.add_child(camera)
	# AUG 瞄具子视口:镜内放大单独渲染,镜外主画面保持正常视野(和平精英式)
	scope_vp = SubViewport.new()
	scope_vp.size = Vector2i(640, 640)
	scope_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(scope_vp)
	scope_cam = Camera3D.new()
	scope_cam.fov = 38.0
	scope_cam.near = 0.05
	scope_cam.far = 200.0
	scope_cam.cull_mask = 1  # 只看世界层1;枪/手在层2,开镜不进镜内
	scope_vp.add_child(scope_cam)
	gun_root = Node3D.new()
	gun_root.position = Vector3(0.17, -0.19, -0.50)
	gun_root.scale = Vector3.ONE * 0.92
	camera.add_child(gun_root)
	muzzle = Node3D.new()
	gun_root.add_child(muzzle)
	flash_light = OmniLight3D.new()
	flash_light.light_color = Color(1.0, 0.72, 0.35)
	flash_light.light_energy = 0.0
	flash_light.omni_range = 6.0
	muzzle.add_child(flash_light)
	flash_quad = MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.2, 0.2)
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.albedo_texture = _make_flash_texture()
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	fm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	fm.no_depth_test = false
	qm.material = fm
	flash_quad.mesh = qm
	flash_quad.layers = 2
	flash_quad.visible = false
	muzzle.add_child(flash_quad)

	# A2B 枪根:转 180 度把 A2B +Z 枪口对齐相机 -Z
	a2b_root = Node3D.new()
	a2b_root.rotation_degrees = Vector3(0, 180, 0)
	gun_root.add_child(a2b_root)
	_build_a2b_arms()
	_build_gasmask_arms()

func _build_a2b_arms() -> void:
	# Project A2B 免费 Core Pack 机器人双臂(许可:可商用,不可转售资产本身)
	var scene := load("res://assets/models/a2b/arms.glb") as PackedScene
	if scene == null:
		return
	arms_root = scene.instantiate() as Node3D
	arms_root.rotation_degrees = Vector3(0, 180, 0)  # A2B 朝向 +Z -> 相机 -Z
	arms_root.scale = Vector3.ONE * 1.16  # 手/前臂放大,腰射开镜都要明确可见
	gun_root.add_child(arms_root)
	for nm in ["upper_arm_l", "forearm_l", "hand_l", "upper_arm_r", "forearm_r", "hand_r"]:
		arm_nodes[nm] = arms_root.find_child(nm, true, false)
	# arms.glb 截取时丢了 rig 静止偏移(节点全在原点),按 A2B rig.json 恢复,否则手/手指全叠在肩点看不见
	var rest := {
		"forearm_l": Vector3(0.0, -0.29, 0.0), "forearm_r": Vector3(0.0, -0.29, 0.0),
		"hand_l": Vector3(0.0, -0.27, 0.0), "hand_r": Vector3(0.0, -0.27, 0.0),
		"index_a_l": Vector3(-0.007, -0.114, 0.037), "index_a_r": Vector3(0.007, -0.114, 0.037),
		"index_b_l": Vector3(0.0, -0.049, 0.0), "index_b_r": Vector3(0.0, -0.049, 0.0),
		"index_c_l": Vector3(0.0, -0.021, 0.0), "index_c_r": Vector3(0.0, -0.021, 0.0),
		"middle_a_l": Vector3(-0.007, -0.117, 0.015), "middle_a_r": Vector3(0.007, -0.117, 0.015),
		"middle_b_l": Vector3(0.0, -0.053, 0.0), "middle_b_r": Vector3(0.0, -0.053, 0.0),
		"middle_c_l": Vector3(0.0, -0.022, 0.0), "middle_c_r": Vector3(0.0, -0.022, 0.0),
		"ring_a_l": Vector3(-0.007, -0.115, -0.007), "ring_a_r": Vector3(0.007, -0.115, -0.007),
		"ring_b_l": Vector3(0.0, -0.05, 0.0), "ring_b_r": Vector3(0.0, -0.05, 0.0),
		"ring_c_l": Vector3(0.0, -0.021, 0.0), "ring_c_r": Vector3(0.0, -0.021, 0.0),
		"little_a_l": Vector3(-0.007, -0.109, -0.0275), "little_a_r": Vector3(0.007, -0.109, -0.0275),
		"little_b_l": Vector3(0.0, -0.042, 0.0), "little_b_r": Vector3(0.0, -0.042, 0.0),
		"little_c_l": Vector3(0.0, -0.017, 0.0), "little_c_r": Vector3(0.0, -0.017, 0.0),
		"thumb_a_l": Vector3(-0.017, -0.0435, 0.058), "thumb_a_r": Vector3(0.017, -0.0435, 0.058),
		"thumb_b_l": Vector3(0.0, -0.0475329, 0.0066803), "thumb_b_r": Vector3(0.0, -0.0475329, 0.0066803),
		"thumb_c_l": Vector3(0.0, -0.0336691, 0.0047319), "thumb_c_r": Vector3(0.0, -0.0336691, 0.0047319),
	}
	for nm in rest:
		var nd := arms_root.find_child(nm, true, false) as Node3D
		if nd:
			nd.position = rest[nm]
	for mi in arms_root.find_children("*", "MeshInstance3D", true, false):
		# 肩甲/上臂装甲在第一人称会变成两块巨板挡屏,只留前臂+手从下边缘伸入
		if "pauldron" in mi.name or "upper_arm" in mi.name:
			# 不能 visible=false:会连带隐藏子节点前臂+手(手模看不见的真因);改全透明
			mi.transparency = 1.0
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.layers = 2
		mi.extra_cull_margin = 16384.0
		mi.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
		# 机器人手模偏暗易与枪身糊在一起:复制材质加轻微自发光+边缘光,轮廓可读
		if mi.mesh and mi.mesh.get_surface_count() > 0:
			var base_mat: Material = mi.mesh.surface_get_material(0)
			if base_mat is StandardMaterial3D:
				var m := (base_mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				m.emission_enabled = true
				m.emission = Color(0.30, 0.34, 0.38)
				m.emission_energy_multiplier = 0.28
				if m.albedo_texture:
					m.emission_texture = m.albedo_texture
				m.rim_enabled = true
				m.rim = 0.45
				m.rim_tint = 0.65
				mi.material_override = m


func _apply_hand_opt() -> void:
	if arms_root:
		arms_root.visible = hand_opt == 1
	if gm_root:
		gm_root.visible = hand_opt == 0

func _build_gasmask_arms() -> void:
	# 防毒面具士兵 © 天幻117(模之屋,作者简介:独创,允许开源使用);截取双臂+手套,骨骼蒙皮
	var scene := load("res://assets/models/gasmask/gasmask_arms.glb") as PackedScene
	if scene == null:
		return
	gm_root = scene.instantiate() as Node3D
	gm_root.rotation_degrees = Vector3(0, 180, 0)
	gm_root.scale = Vector3.ONE * 1.05
	gun_root.add_child(gm_root)
	var skels := gm_root.find_children("*", "Skeleton3D", true, false)
	gm_skel = skels[0] as Skeleton3D if skels.size() > 0 else null
	for mi in gm_root.find_children("*", "MeshInstance3D", true, false):
		mi.layers = 2
		mi.extra_cull_margin = 16384.0
		mi.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
		if mi.mesh and mi.mesh.get_surface_count() > 0:
			var base_mat: Material = mi.mesh.surface_get_material(0)
			if base_mat is StandardMaterial3D:
				var m := (base_mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				m.emission_enabled = true
				m.emission = Color(0.30, 0.34, 0.38)
				m.emission_energy_multiplier = 0.10
				if m.albedo_texture:
					m.emission_texture = m.albedo_texture
				m.rim_enabled = true
				m.rim = 0.4
				m.rim_tint = 0.6
				mi.material_override = m
	if gm_skel:
		for i in gm_skel.get_bone_count():
			gm_bones[gm_skel.get_bone_name(i)] = i
	_apply_hand_opt()

func _pose_gm_arm(side: String, wrist: Vector3, hand_basis: Basis) -> void:
	# 与机器人手同一套两骨解析定位,骨长按防毒面具士兵骨架(上臂0.25/前臂0.235,根缩放1.16后与A2B接近)
	if gm_skel == null:
		return
	var suf := ".L" if side == "l" else ".R"
	var sgn := 1.0 if side == "l" else -1.0
	var shoulder := Vector3(sgn * 0.20, -0.29, -0.33)
	var l1 := 0.25
	var l2 := 0.235
	var to := wrist - shoulder
	var d := clampf(to.length(), 0.05, l1 + l2 - 0.005)
	var dir := to.normalized()
	var target := shoulder + dir * d
	var a := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var h := sqrt(maxf(l1 * l1 - a * a, 0.0))
	var pole := Vector3(sgn * 0.55, -1.0, -0.30).normalized()
	var perp := (pole - dir * dir.dot(pole)).normalized()
	var elbow := shoulder + dir * a + perp * h
	var upper_basis := _bone_basis(elbow - shoulder, pole)
	var fore_basis := _bone_basis(target - elbow, pole)
	_gm_set_bone("Shoulder" + suf, shoulder + Vector3(-sgn * 0.10, 0.05, -0.03), upper_basis)
	_gm_set_bone("UpperArm" + suf, shoulder, upper_basis)
	_gm_set_bone("Forearm" + suf, elbow, fore_basis)
	_gm_set_bone("Hand" + suf, target, hand_basis)

func _gm_set_bone(bname: String, origin: Vector3, basis: Basis) -> void:
	if not gm_bones.has(bname):
		return
	var idx: int = gm_bones[bname]
	# 全局姿态覆盖以静止全局基为参考:目标基 * 静止基逆,保证网格- Y 轴对齐骨骼方向
	var rest_basis := gm_skel.get_bone_global_rest(idx).basis.orthonormalized()
	gm_skel.set_bone_global_pose_override(idx, Transform3D(basis * rest_basis.inverse() * rest_basis, origin), 1.0, true)

func _apply_finger_pose(gun_id: String) -> void:
	# 每枪 game_fingers.txt:手指四元数(x y z w),右手食指 ready 态
	var path := "res://assets/models/a2b/%s_fingers.txt" % gun_id
	if not FileAccess.file_exists(path):
		return
	for line in FileAccess.get_file_as_string(path).split("\n"):
		var parts := line.strip_edges().split(" ", false)
		if parts.size() == 6 and parts[0] == "finger":
			var node := arms_root.find_child(parts[1], true, false) as Node3D
			if node:
				node.transform.basis = Basis(Quaternion(float(parts[2]), float(parts[3]), float(parts[4]), float(parts[5])))

func _load_gun_clips(gun_id: String) -> void:
	gun_clips.clear()
	for c in ["equip", "idle", "fire", "reload", "inspect", "unequip"]:
		var path := "res://assets/models/a2b/clips/%s_%s.json" % [gun_id, c]
		if FileAccess.file_exists(path):
			var d = JSON.parse_string(FileAccess.get_file_as_string(path))
			if d is Dictionary:
				gun_clips[c] = d

func _play_clip(name: String) -> void:
	if gun_clips.has(name):
		clip_name = name
		clip_t = 0.0

func _sample_track(track: Dictionary, key: String, t: float) -> Array:
	var keys: Array = track.get(key, [])
	if keys.is_empty():
		return []
	if t <= float(keys[0][0]):
		return keys[0][1]
	for i in range(keys.size() - 1):
		var t0 := float(keys[i][0])
		var t1 := float(keys[i + 1][0])
		if t <= t1:
			var f := 0.0 if t1 <= t0 else (t - t0) / (t1 - t0)
			var a: Array = keys[i][1]
			var b: Array = keys[i + 1][1]
			if key == "quat":
				var qa := Quaternion(float(a[0]), float(a[1]), float(a[2]), float(a[3]))
				var qb := Quaternion(float(b[0]), float(b[1]), float(b[2]), float(b[3]))
				var q := qa.slerp(qb, f)
				return [q.x, q.y, q.z, q.w]
			return [lerpf(float(a[0]), float(b[0]), f), lerpf(float(a[1]), float(b[1]), f), lerpf(float(a[2]), float(b[2]), f)]
	return keys[keys.size() - 1][1]

func _update_gun_clip(delta: float) -> void:
	if clip_name == "" or not gun_clips.has(clip_name):
		return
	var clip: Dictionary = gun_clips[clip_name]
	clip_t += delta
	var length := float(clip.get("length", 0.0))
	var t := clip_t
	if clip.get("loop", false) and length > 0.0:
		t = fmod(clip_t, length)
	elif clip_t >= length:
		t = length
	var tracks: Dictionary = clip.get("tracks", {})
	for part_name in tracks:
		var node: Node3D = gun_parts.get(part_name)
		if node == null:
			continue
		var track: Dictionary = tracks[part_name]
		var pos := _sample_track(track, "pos", t)
		if pos.size() == 3:
			node.position = gun_rest[part_name] + Vector3(float(pos[0]), float(pos[1]), float(pos[2]))
		var quat := _sample_track(track, "quat", t)
		if quat.size() == 4:
			node.transform.basis = Basis(Quaternion(float(quat[0]), float(quat[1]), float(quat[2]), float(quat[3])))
	if not clip.get("loop", false) and clip_t >= length and reloading <= 0.0:
		# 动画结束所有部件回静止位,持续开火位移不累积、瞄具不飘
		for part_name in gun_parts:
			var nd: Node3D = gun_parts[part_name]
			if nd and gun_rest.has(part_name):
				nd.position = gun_rest[part_name]
				if not nd.has_meta("keep_basis"):
					nd.transform.basis = Basis.IDENTITY
		_play_clip("idle")

func _bone_basis(dir: Vector3, ref: Vector3) -> Basis:
	# 骨骼静止朝 -Y(手臂下垂);求把 -Y 转到 dir 的基,ref 决定扭转方向(肘部朝向)
	var y := -dir.normalized()
	var x := ref.cross(y)
	if x.length() < 0.01:
		x = Vector3.RIGHT.cross(y)
	x = x.normalized()
	var z := x.cross(y).normalized()
	return Basis(x, y, z)

func _pose_arm(side: String, wrist: Vector3, hand_basis: Basis) -> void:
	# 两骨解析定位:肩固定在画面下方外侧(前臂从下边缘伸入),肘朝下外后,不拧手腕
	var upper: Node3D = arm_nodes.get("upper_arm_" + side)
	var fore: Node3D = arm_nodes.get("forearm_" + side)
	var hand: Node3D = arm_nodes.get("hand_" + side)
	if upper == null or fore == null or hand == null:
		return
	var sgn := 1.0 if side == "l" else -1.0  # A2B 空间左手 +X
	var shoulder := Vector3(sgn * 0.20, -0.29, -0.33)
	var l1 := 0.29
	var l2 := 0.27
	var to := wrist - shoulder
	var d := clampf(to.length(), 0.05, l1 + l2 - 0.005)
	var dir := to.normalized()
	var target := shoulder + dir * d
	var a := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var h := sqrt(maxf(l1 * l1 - a * a, 0.0))
	var pole := Vector3(sgn * 0.55, -1.0, -0.30).normalized()
	var perp := (pole - dir * dir.dot(pole)).normalized()
	var elbow := shoulder + dir * a + perp * h
	upper.position = shoulder
	var upper_basis := _bone_basis(elbow - shoulder, pole)
	upper.transform.basis = upper_basis
	var fore_basis := _bone_basis(target - elbow, pole)
	fore.transform.basis = upper_basis.inverse() * fore_basis
	hand.transform.basis = fore_basis.inverse() * hand_basis

func _grip_basis(finger: Vector3, palm: Vector3) -> Basis:
	# 手网格手指朝 -Y:hand Y 轴 = -手指方向,Z 轴 = 掌心法线,保证行列式为正(负行列式会镜像翻面被剔除)
	var y := -finger.normalized()
	var x := y.cross(palm.normalized()).normalized()
	var z := x.cross(y).normalized()
	return Basis(x, y, z)

func _update_arms_pose() -> void:
	if arms_root == null:
		return
	var is_knife: bool = GUNS[gun_idx].get("knife", false)
	arms_root.visible = hand_opt == 1
	if gm_root:
		gm_root.visible = hand_opt == 0
	if is_knife:
		# 右手握刀柄区,左手垂在左下(arms 本地 A2B 空间:+Z 前 +X 左)
		_pose_arm("r", Vector3(-0.07, -0.12, 0.30), _grip_basis(Vector3(-0.55, -0.55, 0.45), Vector3(1, 0, 0)))
		_pose_arm("l", Vector3(0.23, -0.30, 0.14), _grip_basis(Vector3(-0.4, -0.8, 0.2), Vector3(0, 0.4, 1)))
		_pose_gm_arm("r", Vector3(-0.07, -0.12, 0.30), _grip_basis(Vector3(-0.55, -0.55, 0.45), Vector3(1, 0, 0)))
		_pose_gm_arm("l", Vector3(0.23, -0.30, 0.14), _grip_basis(Vector3(-0.4, -0.8, 0.2), Vector3(0, 0.4, 1)))
		return
	if grip_socket == null or support_socket == null:
		return
	# socket 世界位置 -> arms 本地;腕部在握点后下方一点,掌心贴握把/护木
	var grip_w := arms_root.to_local(grip_socket.global_position) + Vector3(-0.078, -0.032, -0.05)
	var sup_w := arms_root.to_local(support_socket.global_position) + Vector3(0.092, -0.062, 0.0)
	# 右手:手指朝前下扣握把;左手:掌心朝上托护木,手指朝右前
	_pose_arm("r", grip_w, _grip_basis(Vector3(0, -0.75, 0.45), Vector3(1, 0, 0)))
	_pose_arm("l", sup_w, _grip_basis(Vector3(-0.85, -0.2, 0.3), Vector3(0, 1, 0.2)))
	if gm_root:
		var gm_grip := gm_root.to_local(grip_socket.global_position) + Vector3(-0.09, -0.06, -0.12)
		var gm_sup := gm_root.to_local(support_socket.global_position) + Vector3(-0.025, -0.015, 0.01)
		_pose_gm_arm("r", gm_grip, _grip_basis(Vector3(0, -0.75, 0.45), Vector3(1, 0, 0)))
		_pose_gm_arm("l", gm_sup, _grip_basis(Vector3(-0.85, -0.2, 0.3), Vector3(0, 1, 0.2)))

func _smooth01(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)

func _hand_basis(palm: Vector3, finger: Vector3) -> Basis:
	var y := palm.normalized()
	var z := y.cross(finger.normalized()).normalized()
	if z.length() < 0.1:
		z = Vector3.BACK
	var x := y.cross(z).normalized()
	z = x.cross(y).normalized()
	return Basis(x, y, z)

# 程序生成枪口火焰贴图:中心白热->边缘橙红透明,带四向尖角,不是纯色方块
func _make_flash_texture() -> ImageTexture:
	var n := 128
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var p := Vector2(float(x) / n - 0.5, float(y) / n - 0.5) * 2.0
			var r := p.length()
			var ang := atan2(p.y, p.x)
			var spike := pow(absf(cos(ang * 2.0)), 6.0)  # 十字尖角
			var reach := lerpf(0.35, 1.0, spike)
			var a := clampf(1.0 - r / reach, 0.0, 1.0)
			a = pow(a, 1.6)
			var col := Color(1.0, lerpf(0.35, 0.95, a), lerpf(0.05, 0.75, a), a)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

# ---- M9 刺刀:程序建模(刀身血槽/锯齿背/护手/握柄纹/刀鞘环),枪模不动 ----
func _knife_part(parent: Node3D, mesh: Mesh, pos: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation_degrees = rot
	mi.layers = 2
	parent.add_child(mi)
	return mi

func _build_m9_knife() -> Node3D:
	knife_root = Node3D.new()
	# 对标暗区持刀:刀在画面中下,柄靠右、刃向左前斜出,右手握柄区
	knife_root.position = Vector3(0.08, -0.14, -0.28)
	knife_root.scale = Vector3.ONE * 1.55
	knife_root.rotation_degrees = Vector3(8, -105, 12)
	# CC0 刺刀模型优先;有模型就不再叠程序零件,避免双刀糊在一起
	var bscene := load("res://assets/models/cc0/bayonet.glb") as PackedScene
	if bscene:
		var bayo := bscene.instantiate() as Node3D
		bayo.scale = Vector3.ONE * 0.42
		bayo.rotation_degrees = Vector3(0, 90, 0)  # 长轴转向持刀朝向
		bayo.position = Vector3(0, 0.0, 0.0)
		knife_root.add_child(bayo)
		for mi in bayo.find_children("*", "MeshInstance3D", true, false):
			mi.layers = 2
		return knife_root
	var steel := _mat(Color(0.62, 0.66, 0.70), 0.28, 0.92)
	var steel_dark := _mat(Color(0.30, 0.33, 0.36), 0.38, 0.88)
	var edge_mat := _mat(Color(0.88, 0.92, 0.96), 0.16, 0.95)
	var black := _mat(Color(0.08, 0.085, 0.09), 0.72, 0.25)
	var grip_mat := _mat(Color(0.13, 0.14, 0.12), 0.92, 0.05)
	# 刀身:自定义棱柱网格,刀尖收分,主刃在下、锯齿背在上
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	# 截面:z 从护手 -0.055 到刀尖 -0.335;每站 [z, 半宽y上, y下, 半厚x]
	var stations := [
		[-0.055, 0.021, -0.024, 0.0045], [-0.16, 0.020, -0.023, 0.0042],
		[-0.25, 0.018, -0.021, 0.0036], [-0.305, 0.011, -0.014, 0.0024],
		[-0.335, 0.0, 0.0, 0.0004]]
	for i in stations.size() - 1:
		var a: Array = stations[i]
		var b: Array = stations[i + 1]
		# 两侧面 + 背面 + 刃面,四边形拆三角
		var quads := [
			[Vector3(a[3], a[1], a[0]), Vector3(a[3], a[2], a[0]), Vector3(b[3], b[2], b[0]), Vector3(b[3], b[1], b[0]), Vector3.RIGHT],
			[Vector3(-a[3], a[2], a[0]), Vector3(-a[3], a[1], a[0]), Vector3(-b[3], b[1], b[0]), Vector3(-b[3], b[2], b[0]), Vector3.LEFT],
			[Vector3(-a[3], a[1], a[0]), Vector3(a[3], a[1], a[0]), Vector3(b[3], b[1], b[0]), Vector3(-b[3], b[1], b[0]), Vector3.UP],
			[Vector3(a[3], a[2], a[0]), Vector3(-a[3], a[2], a[0]), Vector3(-b[3], b[2], b[0]), Vector3(b[3], b[2], b[0]), Vector3.DOWN]]
		for q in quads:
			for vi in [0, 1, 2, 0, 2, 3]:
				verts.append(q[vi])
				norms.append(q[4])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	var blade_mesh := ArrayMesh.new()
	blade_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	blade_mesh.surface_set_material(0, steel)
	_knife_part(knife_root, blade_mesh, Vector3.ZERO)
	# 血槽:两侧深色凹槽细长条 + 高光刃线
	for sx in [-1.0, 1.0]:
		var fuller := BoxMesh.new()
		fuller.size = Vector3(0.0016, 0.007, 0.185)
		fuller.material = steel_dark
		_knife_part(knife_root, fuller, Vector3(sx * 0.0044, 0.004, -0.165))
		var edge := BoxMesh.new()
		edge.size = Vector3(0.0012, 0.0035, 0.21)
		edge.material = edge_mat
		_knife_part(knife_root, edge, Vector3(sx * 0.0038, -0.0215, -0.17), Vector3(2.5, 0, 0))
	# 锯齿背:刀背前段一排斜齿
	for i in 9:
		var tooth := BoxMesh.new()
		tooth.size = Vector3(0.0075, 0.007, 0.009)
		tooth.material = steel_dark
		_knife_part(knife_root, tooth, Vector3(0, 0.0215, -0.185 - i * 0.0115), Vector3(-28, 0, 0))
	# 护手:横杆两端下弯 + 上端枪口环(刺刀环)
	var guard := BoxMesh.new()
	guard.size = Vector3(0.016, 0.105, 0.014)
	guard.material = black
	_knife_part(knife_root, guard, Vector3(0, -0.002, -0.048))
	for sy in [-1.0, 1.0]:
		var tip := SphereMesh.new()
		tip.radius = 0.011
		tip.height = 0.022
		tip.material = black
		_knife_part(knife_root, tip, Vector3(0, sy * 0.052, -0.048))
	var ring := TorusMesh.new()
	ring.inner_radius = 0.013
	ring.outer_radius = 0.019
	ring.material = steel_dark
	_knife_part(knife_root, ring, Vector3(0, 0.066, -0.048))
	# 握柄:圆柱 + 防滑环纹 + 尾盖/卡榫
	var grip := CylinderMesh.new()
	grip.top_radius = 0.014
	grip.bottom_radius = 0.015
	grip.height = 0.125
	grip.radial_segments = 20
	grip.material = grip_mat
	_knife_part(knife_root, grip, Vector3(0, 0, 0.018), Vector3(90, 0, 0))
	for i in 6:
		var groove := TorusMesh.new()
		groove.inner_radius = 0.0165
		groove.outer_radius = 0.0195
		groove.material = black
		_knife_part(knife_root, groove, Vector3(0, 0, -0.028 + i * 0.019))
	var pommel := CylinderMesh.new()
	pommel.top_radius = 0.020
	pommel.bottom_radius = 0.020
	pommel.height = 0.020
	pommel.radial_segments = 20
	pommel.material = steel_dark
	_knife_part(knife_root, pommel, Vector3(0, 0, 0.088), Vector3(90, 0, 0))
	var latch := BoxMesh.new()
	latch.size = Vector3(0.010, 0.012, 0.030)
	latch.material = steel
	_knife_part(knife_root, latch, Vector3(0, -0.020, 0.080))
	return knife_root

func _swing_knife() -> void:
	if swing_t > 0.0:
		return
	swing_t = swing_total
	shots_fired += 1
	_play_sfx("knife", -7.0, randf_range(0.96, 1.05))
	if vibrate_on and OS.has_feature("android"):
		Input.vibrate_handheld(18)
	# 近距离命中靶子:挥砍弧线中段判定
	var from := camera.global_position
	var dir := -camera.global_transform.basis.z
	var query := PhysicsRayQueryParameters3D.create(from, from + dir * 2.4)
	query.exclude = [player]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider: Object = hit.collider
		if collider.has_meta("target_pivot"):
			hits += 1
			collider.get_meta("target_pivot").down_t = 2.2
		_spawn_impact(hit.position)



func _optic_materials(att: Node3D) -> void:
	# 红点/分划点:unshaded 自发光,任何朝向/光照下都鲜红,不再变黑
	var dot_mat := StandardMaterial3D.new()
	dot_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dot_mat.albedo_color = Color(1.0, 0.05, 0.02)
	dot_mat.emission_enabled = true
	dot_mat.emission = Color(1.0, 0.03, 0.01)
	dot_mat.emission_energy_multiplier = 2.5
	# 镜片玻璃:菲涅尔边缘高光 + 斜向镀膜反光带,中心近乎透明不糊视野
	var lens_shader := Shader.new()
	lens_shader.code = "shader_type spatial;\nrender_mode blend_mix, depth_prepass_alpha, cull_disabled;\nvoid fragment() {\n\tfloat fres = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.2);\n\tfloat streak = smoothstep(0.42, 0.0, abs(UV.x + UV.y * 0.65 - 0.78));\n\tfloat streak2 = smoothstep(0.30, 0.0, abs(UV.x + UV.y * 0.65 - 1.12));\n\tvec3 tint = mix(vec3(0.35, 0.75, 0.80), vec3(0.75, 0.82, 0.88), streak);\n\tALBEDO = tint;\n\tALPHA = clamp(0.05 + fres * 0.42 + streak * 0.20 + streak2 * 0.10, 0.0, 0.62);\n\tROUGHNESS = 0.06;\n\tMETALLIC = 0.85;\n\tSPECULAR = 1.0;\n\tEMISSION = tint * (fres * 0.35 + streak * 0.22);\n}\n"
	var lens_mat := ShaderMaterial.new()
	lens_mat.shader = lens_shader
	# HK416 原红点镜内黑环变薄(LK:不要完全去掉,保留一点点):内壁面(r<14.8mm)丢弃扩大通光孔,
	# 镜筒深度缩到 62% 减少内壁透视黑环;外形保留,镜片放大贴合,不露破面
	var body_shader := Shader.new()
	body_shader.code = "shader_type spatial;\nrender_mode cull_disabled;\nvarying vec3 local_pos;\nvoid vertex() { local_pos = VERTEX; VERTEX.z *= 0.62; }\nvoid fragment() { if (length(local_pos.xy) < 0.0148) { discard; } ALBEDO = vec3(0.16, 0.17, 0.19); ROUGHNESS = 0.58; METALLIC = 0.25; SPECULAR = 0.6; }\n"
	var body_mat := ShaderMaterial.new()
	body_mat.shader = body_shader
	# SCAR-H 全息窗框太细(LK 0.1.23 反馈):沿窗沿加一圈圆润厚框(胶囊条),
	# 对照暗区全息参考(框有明显厚度不挡视野);窗内通光面不变,红点居中
	if att.find_child("holo_sight_hood", true, false):
		var frame_mat := StandardMaterial3D.new()
		frame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		frame_mat.albedo_color = Color(0.07, 0.075, 0.085)
		for sx in [-1.0, 1.0]:
			var side := MeshInstance3D.new()
			side.name = "holo_frame_side_l" if sx < 0.0 else "holo_frame_side_r"
			var sc := CapsuleMesh.new()
			sc.radius = 0.0028
			sc.height = 0.038
			sc.radial_segments = 16
			sc.rings = 8
			sc.material = frame_mat
			side.mesh = sc
			side.position = Vector3(sx * 0.0212, 0.0233, 0.0063)
			side.layers = 2
			att.add_child(side)
		var top := MeshInstance3D.new()
		top.name = "holo_frame_top"
		top.set_meta("keep_basis", true)
		var tc := CapsuleMesh.new()
		tc.radius = 0.0028
		tc.height = 0.044
		tc.radial_segments = 16
		tc.rings = 8
		tc.material = frame_mat
		top.mesh = tc
		top.rotation_degrees.z = 90.0
		top.position = Vector3(0.0, 0.0412, 0.0063)
		top.layers = 2
		att.add_child(top)
	for mi in att.find_children("*", "MeshInstance3D", true, false):
		if mi.name.begins_with("holo_frame"):
			continue
		elif mi.name == "red_dot_dot":
			mi.material_override = dot_mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif mi.name == "red_dot_emitter":
			mi.material_override = _mat(Color(0.10, 0.11, 0.12), 0.55, 0.3)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif mi.name == "red_dot_body":
			mi.material_override = body_mat
			mi.scale = Vector3(1.07, 1.07, 1.0)  # 镜框再厚一圈,内黑环仍只留一点
		elif mi.name == "holo_sight_reticle":
			mi.visible = false  # 参考图只有居中小红点,不要环+十字分划
		elif mi.name.ends_with("_dot") and mi.name != "diamond_sight_dot" and mi.name != "trident_sight_dot":
			mi.material_override = dot_mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif mi.name == "holo_sight_dot":
			mi.material_override = dot_mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.scale = Vector3(1.7, 1.7, 1.0)
		elif mi.name.ends_with("_lens") or mi.name.ends_with("_objective") or mi.name.ends_with("_eyepiece"):
			mi.material_override = lens_mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if mi.name == "red_dot_lens":
				mi.scale = Vector3(1.14, 1.14, 1.0)
		elif mi.mesh and mi.mesh.get_surface_count() > 0:
			# 瞄具体金属反射过强会泛金黄:压暗+降金属度,保持黑色镜身
			var bm: Material = mi.mesh.surface_get_material(0)
			if bm is StandardMaterial3D:
				var dm := (bm as StandardMaterial3D).duplicate() as StandardMaterial3D
				dm.albedo_color = Color(0.42, 0.44, 0.47)
				dm.metallic = 0.25
				dm.roughness = 0.58
				mi.material_override = dm

func _gun_space_pos(node: Node3D) -> Vector3:
	# 节点静止位置在枪体空间的坐标(沿父链累加到 gun_model 为止,静止时无旋转)
	var pos := Vector3.ZERO
	var n: Node = node
	while n != null and n != gun_model:
		if n is Node3D:
			pos += (n as Node3D).position
		n = n.get_parent()
	return pos

func _mount_hk_part(path: String, parent_name: String, desired: Vector3) -> void:
	# A2B 配件挂到对应部件节点上随动画动:枪管类挂 barrel、弹匣挂 magazine(换弹跟随)、前握把挂 handguard
	var parent := gun_model.find_child(parent_name, true, false) as Node3D
	var scene := load(path) as PackedScene
	if parent == null or scene == null:
		return
	var att := scene.instantiate() as Node3D
	att.name = "hk416_part_" + parent_name
	# 配件自带 socket:support 等节点会与枪身 socket 同名,改名防 find_child 串位(左手定位)
	for nd in att.find_children("*", "Node3D", true, false):
		if nd.name.begins_with("socket"):
			nd.name = "hk_" + nd.name
	att.position = desired - _gun_space_pos(parent)
	parent.add_child(att)

func _equip_gun(idx: int) -> void:
	reload_gen += 1  # 切枪取消未播完的换弹音效段
	gun_idx = wrapi(idx, 0, GUNS.size())
	if gun_model:
		gun_model.queue_free()
		gun_model = null
	knife_root = null
	swing_t = 0.0
	gun_parts.clear()
	gun_rest.clear()
	grip_socket = null
	support_socket = null
	var cfg: Dictionary = GUNS[gun_idx]
	if cfg.get("knife", false):
		gun_model = _build_m9_knife()  # CC0 刺刀模型 + 程序细节(血槽/锯齿/环)
		gun_root.add_child(gun_model)
		clip_name = ""
	else:
		var scene := load(cfg.path) as PackedScene
		gun_model = scene.instantiate() as Node3D
		a2b_root.add_child(gun_model)
		# 瞄具挂到 receiver(动画根节点)上:换弹/开火/检视/切枪时随枪身一起动,不再悬空不动
		var optic_id := _current_optic_id()
		if optic_id != "none":
			var ascene := load("res://assets/models/a2b/%s.glb" % optic_id) as PackedScene
			if ascene:
				var att := ascene.instantiate() as Node3D
				att.name = "optic_attach"
				var recv := gun_model.find_child("receiver", true, false) as Node3D
				if recv:
					# attach_pos 是枪体空间坐标;receiver 静止偏移需扣除,静止时位置与原来一致
					att.position = cfg.attach_pos - recv.position
					recv.add_child(att)
				else:
					att.position = cfg.attach_pos
					gun_model.add_child(att)
				_optic_materials(att)
		if cfg.get("hk416_parts", false):
			# 原创 HK416:Vanguard 机匣 + A2B 原厂配件(marksman 长枪管/quad 四联匣/vertical 前握把)
			# attachment.json hides:原 barrel/gas_block/gas_tube/front_sight_base/front_sight/magazine 隐藏
			# 用 transparency 不用 visible=false:配件是这些节点的子节点,visible=false 会连带隐藏配件
			for nm in ["barrel", "gas_block", "gas_tube", "front_sight_base", "front_sight", "magazine"]:
				var part := gun_model.find_child(nm, true, false) as MeshInstance3D
				if part:
					part.transparency = 1.0
					part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_mount_hk_part("res://assets/models/a2b/hk416_barrel.glb", "barrel", Vector3.ZERO)
			_mount_hk_part("res://assets/models/a2b/hk416_mag.glb", "magazine", Vector3.ZERO)
			# 前握把:护木底 y=-0.0425,z=0.20 在左手(support z=0.10)前方,不穿手
			_mount_hk_part("res://assets/models/a2b/hk416_foregrip.glb", "handguard", Vector3(0, -0.0425, 0.20))
		# 前准星柱:LK 反馈 AK/HK416 机瞄太细太长 -> 短粗圆头柱,顶端仍与红点/机瞄线对齐
		# AK 按和平精英参考构图(照门粗壮下部中央/导轨收窄/准星短粗居中,只学构图);HK416 缩短加粗不与红点打架
		var fs := gun_model.find_child("front_sight", true, false) as MeshInstance3D
		if str(cfg.id) == "hk416":
			# HK416 前准星在 marksman 枪管上(mb_front_post,z=0.44),原 front_sight 已隐藏
			fs = gun_model.find_child("mb_front_post", true, false) as MeshInstance3D
		if fs:
			if str(cfg.id) == "hk416":
				fs.transparency = 1.0  # visible=false 会连带隐藏下面加的准星柱子节点
				fs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			else:
				fs.visible = false
			var post := MeshInstance3D.new()
			var cap := CapsuleMesh.new()
			var gid := str(cfg.id)
			cap.radius = (0.0065 if gid in ["hk416", "vanguard"] else (0.0075 if gid == "ak47" else 0.0060)) if gid in ["hk416", "vanguard", "ak47", "reaver"] else 0.0029
			cap.height = 0.002 if gid in ["hk416", "vanguard", "ak47"] else (0.004 if gid == "reaver" else 0.022)
			cap.radial_segments = 16
			cap.rings = 8
			var post_mat := StandardMaterial3D.new()
			post_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			post_mat.albedo_color = Color(0.06, 0.065, 0.07)
			cap.material = post_mat
			post.mesh = cap
			# 缩短后抬高柱心,保持柱顶与原瞄准线齐平
			post.position = Vector3(0, -0.0025 if gid in ["hk416", "vanguard"] else (-0.0015 if gid == "ak47" else -0.001), 0)
			post.layers = 2
			fs.add_child(post)
			# 准星座护耳同样太细太长:横向加粗 + shader 切掉耳尖,耳高降到准星柱顶附近
			var fsb := gun_model.find_child("front_sight_base", true, false) as MeshInstance3D
			if fsb and gid in ["vanguard", "ak47"]:
				fsb.set_meta("keep_basis", true)
				fsb.scale.x = 1.9 if gid == "vanguard" else 2.6
				fsb.scale.z = 1.3
				var ear_shader := Shader.new()
				var ear_top := 0.004 if gid == "vanguard" else 0.018
				ear_shader.code = "shader_type spatial;\nvarying vec3 local_pos;\nvoid vertex() { local_pos = VERTEX; }\nvoid fragment() { if (local_pos.y > %f) { discard; } ALBEDO = vec3(0.07, 0.075, 0.08); ROUGHNESS = 0.5; METALLIC = 0.6; }\n" % ear_top
				var ear_mat := ShaderMaterial.new()
				ear_mat.shader = ear_shader
				fsb.material_override = ear_mat
		for node in gun_model.find_children("*", "Node3D", true, false):
			gun_parts[node.name] = node
			gun_rest[node.name] = node.position
		# 弹壳/弹头零件静止时不该露在枪外,隐藏(开火动画不含它们)
		for nm in ["case_1", "bullet_1"]:
			if gun_parts.has(nm):
				(gun_parts[nm] as Node3D).visible = false
		grip_socket = gun_model.find_child("socket_grip", true, false)
		support_socket = gun_model.find_child("socket_support", true, false)
		_load_gun_clips(str(cfg.id))
		_apply_finger_pose(str(cfg.id))
		_play_clip("equip")
	for mi in gun_model.find_children("*", "MeshInstance3D", true, false):
		mi.layers = 2
		mi.extra_cull_margin = 16384.0
		mi.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
	# 枪口(A2B +Z -> gun_root -Z)
	var mz: Vector3 = cfg.get("muzzle", Vector3(0, 0, 0.4))
	muzzle.position = Vector3(-mz.x, mz.y, -mz.z)
	ammo = int(cfg.mag)
	reloading = 0.0
	reload_total = float(cfg.get("reload", 2.2))
	switch_t = 0.42 if cfg.get("knife", false) else 0.36
	if time_alive > 0.2:
		_play_sfx("knife" if cfg.get("knife", false) else "mag_out", -12.0, 1.15)
	_update_ammo_label()

# ================= HUD(图标按钮,全屏层不吞触摸) =================
# 按钮定义:id, 相对位置(右下锚点偏移), 半径, 图标类型
const BTNS := [
	["fire", Vector2(-120, -150), 52.0, "fire"],
	["ads", Vector2(-245, -120), 40.0, "ads"],
	["jump", Vector2(-110, -285), 38.0, "jump"],
	["crouch", Vector2(-230, -245), 36.0, "crouch"],
	["prone", Vector2(-330, -190), 36.0, "prone"],
	["sprint", Vector2(120, -300), 38.0, "sprint"],   # 左侧,锚点左下
	["reload", Vector2(-345, -95), 34.0, "reload"],
	["next_weapon", Vector2(-120, -45), 34.0, "swap"],
	["knife", Vector2(-225, -45), 34.0, "knife"],
	["lean_left", Vector2(235, -150), 34.0, "lean_l"],
	["lean_right", Vector2(335, -150), 34.0, "lean_r"],
	["backpack", Vector2(-250, -420), 36.0, "backpack"],  # 右上区背包图标,纳入触摸布局编辑
	["gunsmith", Vector2(-340, -420), 36.0, "gunsmith"],  # 改枪图标,纳入触摸布局编辑
]
# 摇杆底座同样纳入布局自定义(位置/大小/透明度),默认左下
const JOY_BTN := ["joystick", Vector2(150, -150), 68.0, "joystick"]

func _sprint_point(joy_c: Vector2) -> Vector2:
	return joy_c + Vector2(0, -sprint_dist)  # 与轮盘中心同竖线正上方

func _btn_center(b: Array, vp: Vector2) -> Vector2:
	if layout.has(b[0]):
		var l: Dictionary = layout[b[0]]
		return Vector2(float(l.fx) * vp.x, float(l.fy) * vp.y)
	var off: Vector2 = b[1]
	if off.x < 0:
		return Vector2(vp.x + off.x, vp.y + off.y)
	return Vector2(off.x, vp.y + off.y)

func _btn_radius(b: Array) -> float:
	if layout.has(b[0]):
		return float(b[2]) * float(layout[b[0]].scale)
	return float(b[2])

func _btn_alpha(b: Array) -> float:
	if layout.has(b[0]):
		return float(layout[b[0]].alpha) * global_btn_alpha
	return global_btn_alpha

func _ensure_layout_entry(b: Array, vp: Vector2) -> Dictionary:
	if not layout.has(b[0]):
		var c := _btn_center(b, vp)
		layout[b[0]] = {"fx": c.x / vp.x, "fy": c.y / vp.y, "scale": 1.0, "alpha": 1.0}
	return layout[b[0]]

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	scope_rect = TextureRect.new()
	scope_rect.texture = scope_vp.get_texture()
	scope_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scope_rect.stretch_mode = TextureRect.STRETCH_SCALE
	scope_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scope_rect.visible = false
	var sh := Shader.new()
	sh.code = "shader_type canvas_item; void fragment(){ vec2 p = UV - vec2(0.5); float r = length(p) * 2.0; float a = smoothstep(1.0, 0.985, r); float vig = smoothstep(1.0, 0.62, r) * 0.34 + 0.66; vec3 col = texture(TEXTURE, UV).rgb * vig; col = mix(col, col * vec3(0.82, 1.04, 1.10), smoothstep(0.55, 1.0, r) * 0.55); float sheen = smoothstep(0.34, 0.0, abs((UV.x + UV.y * 0.65) - 0.62)) * 0.10; float glint = smoothstep(0.42, 0.0, length(UV - vec2(0.30, 0.24))) * 0.13; COLOR = vec4(col + vec3(sheen + glint), a); }"
	var sm := ShaderMaterial.new()
	sm.shader = sh
	scope_rect.material = sm
	layer.add_child(scope_rect)
	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE  # 关键:空白区触摸穿透到视角/摇杆
	hud.draw.connect(_draw_hud)
	layer.add_child(hud)
	ammo_label = Label.new()
	ammo_label.add_theme_font_override("font", font)
	ammo_label.add_theme_font_size_override("font_size", 30)
	ammo_label.add_theme_color_override("font_color", Color(0.92, 0.93, 0.9))
	ammo_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	ammo_label.position = Vector2(-300, -118)
	ammo_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ammo_label)
	var gear := Button.new()
	# 设置图标:用户图标包白色齿轮(透明底),不用黑底图
	gear.icon = load("res://assets/icons/settings.png")
	gear.expand_icon = true
	gear.text = "设置"
	gear.add_theme_font_override("font", font)
	gear.add_theme_font_size_override("font_size", 22)
	gear.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	gear.position = Vector2(-150, 14)
	gear.size = Vector2(136, 48)
	gear.pressed.connect(func() -> void: _open_menu(true))
	layer.add_child(gear)
	# 键位调整入口只放设置里面(用户要求),主界面不放布局按钮
	var hint := Label.new()
	hint.text = "键鼠:WASD+鼠标 | B 背包 | Esc 设置(内含触摸按键布局)"
	hint.add_theme_font_override("font", font)
	hint.add_theme_font_size_override("font_size", 18)
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.65))
	hint.position = Vector2(16, 12)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hint)
	_build_layout_panel(layer)
	_update_ammo_label()

func _build_layout_panel(layer: CanvasLayer) -> void:
	# 顶部细条面板(不再是底部大模板):不遮挡底部键位;面板背景鼠标穿透,
	# 即使某个键被拖到面板下面,也能点中拖出来;还可收起只剩标题行。
	layout_panel = PanelContainer.new()
	layout_panel.anchor_left = 0.5
	layout_panel.anchor_right = 0.5
	layout_panel.anchor_top = 0.0
	layout_panel.anchor_bottom = 0.0
	layout_panel.offset_left = -490
	layout_panel.offset_right = 490
	layout_panel.offset_top = 8
	layout_panel.offset_bottom = 126
	layout_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.11, 0.12, 0.82)
	sb.corner_radius_top_left = 14
	sb.corner_radius_top_right = 14
	sb.corner_radius_bottom_left = 14
	sb.corner_radius_bottom_right = 14
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	layout_panel.add_theme_stylebox_override("panel", sb)
	layer.add_child(layout_panel)
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 4)
	layout_panel.add_child(vb)
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_theme_constant_override("separation", 8)
	vb.add_child(head)
	layout_title = Label.new()
	layout_title.text = "触摸按键布局:拖动按钮/摇杆移动"
	layout_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout_title.add_theme_font_override("font", font)
	layout_title.add_theme_font_size_override("font_size", 20)
	layout_title.add_theme_color_override("font_color", Color(0.55, 1.0, 0.65))
	head.add_child(layout_title)
	layout_collapse_btn = Button.new()
	layout_collapse_btn.text = "收起"
	layout_collapse_btn.custom_minimum_size = Vector2(96, 44)
	layout_collapse_btn.add_theme_font_override("font", font)
	layout_collapse_btn.add_theme_font_size_override("font_size", 19)
	layout_collapse_btn.pressed.connect(func() -> void:
		layout_collapsed = not layout_collapsed
		layout_body.visible = not layout_collapsed
		layout_collapse_btn.text = "展开" if layout_collapsed else "收起"
		_fit_layout_panel())
	head.add_child(layout_collapse_btn)
	layout_controls.append(layout_collapse_btn)
	var reset := Button.new()
	reset.text = "恢复默认"
	reset.custom_minimum_size = Vector2(128, 44)
	reset.add_theme_font_override("font", font)
	reset.add_theme_font_size_override("font_size", 19)
	reset.pressed.connect(func() -> void:
		layout.clear()
		_save_config()
		_sync_layout_sliders()
		hud.queue_redraw())
	head.add_child(reset)
	layout_controls.append(reset)
	var done := Button.new()
	done.text = "✓ 保存并退出"
	done.custom_minimum_size = Vector2(176, 44)
	done.add_theme_font_override("font", font)
	done.add_theme_font_size_override("font_size", 19)
	done.pressed.connect(func() -> void: _set_layout_edit(false))
	head.add_child(done)
	layout_controls.append(done)
	layout_body = HBoxContainer.new()
	layout_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout_body.add_theme_constant_override("separation", 18)
	vb.add_child(layout_body)
	layout_size_slider = _layout_slider(layout_body, "大小", 60, 160, func(v: float) -> void:
		var vp := get_viewport().get_visible_rect().size
		for b in BTNS + [JOY_BTN]:
			if b[0] == layout_sel:
				_ensure_layout_entry(b, vp).scale = v / 100.0
		hud.queue_redraw())
	layout_alpha_slider = _layout_slider(layout_body, "透明度", 20, 100, func(v: float) -> void:
		var vp := get_viewport().get_visible_rect().size
		for b in BTNS + [JOY_BTN]:
			if b[0] == layout_sel:
				_ensure_layout_entry(b, vp).alpha = v / 100.0
		hud.queue_redraw())
	layout_panel.visible = false

func _layout_slider(parent: Container, label_text: String, mn: float, mx: float, cb: Callable) -> HSlider:
	var hb := HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lb := Label.new()
	lb.text = label_text
	lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lb.custom_minimum_size = Vector2(76, 0)
	lb.add_theme_font_override("font", font)
	lb.add_theme_font_size_override("font_size", 19)
	hb.add_child(lb)
	var sl := HSlider.new()
	sl.min_value = mn
	sl.max_value = mx
	sl.value = mx
	sl.custom_minimum_size = Vector2(220, 40)
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.value_changed.connect(cb)
	hb.add_child(sl)
	parent.add_child(hb)
	layout_controls.append(sl)
	return sl

const BTN_NAMES := {"fire": "开火", "ads": "开镜", "jump": "跳跃", "crouch": "蹲下", "prone": "趴下",
	"sprint": "疾跑", "reload": "换弹", "next_weapon": "切枪", "knife": "M9刺刀", "lean_left": "左探头", "lean_right": "右探头",
	"backpack": "背包", "joystick": "摇杆"}

func _sync_layout_sliders() -> void:
	if layout_title:
		layout_title.text = "触摸按键布局:拖动按钮/摇杆移动(选中:%s)" % BTN_NAMES.get(layout_sel, layout_sel)
	var sc := 1.0
	var al := 1.0
	if layout.has(layout_sel):
		sc = float(layout[layout_sel].scale)
		al = float(layout[layout_sel].alpha)
	layout_size_slider.set_value_no_signal(sc * 100.0)
	layout_alpha_slider.set_value_no_signal(al * 100.0)

func _fit_layout_panel() -> void:
	var vp := get_viewport().get_visible_rect().size
	var w := minf(980.0, vp.x * 0.96)
	layout_panel.offset_left = -w * 0.5
	layout_panel.offset_right = w * 0.5
	layout_panel.offset_top = 8
	layout_panel.offset_bottom = 8 + (62.0 if layout_collapsed else 118.0)

func _set_layout_edit(on: bool) -> void:
	layout_edit = on
	if on:
		_fit_layout_panel()
		if menu_dim:
			menu_dim.visible = false
	layout_drag = false
	layout_panel.visible = on
	keys_down.clear()
	mouse_down.clear()
	touch_held.clear()
	if on:
		menu_open = false
		menu_panel.visible = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_sync_layout_sliders()
	else:
		_save_config()
		_apply_mouse_mode()
	hud.queue_redraw()

func _update_ammo_label() -> void:
	if ammo_label:
		ammo_label.text = "M9刺刀  ∞" if GUNS[gun_idx].get("knife", false) else "%s  %d / ∞" % [GUNS[gun_idx].name, ammo]

func _update_scope(optic_now: bool) -> void:
	if scope_vp == null:
		return
	var on := optic_now and ads_t > 0.4
	scope_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	if scope_rect:
		scope_rect.visible = optic_now and ads_t > 0.55
		if scope_rect.visible:
			var vp := get_viewport().get_visible_rect().size
			var d := minf(vp.x, vp.y) * 0.82
			scope_rect.position = (vp - Vector2(d, d)) * 0.5
			scope_rect.size = Vector2(d, d)
			scope_rect.modulate.a = clampf((ads_t - 0.55) / 0.45, 0.0, 1.0)
	if on and scope_cam and camera:
		scope_cam.global_transform = camera.global_transform
		scope_cam.fov = lerpf(fov_base, maxf(9.0, 52.0 / _current_mag()), ads_t)

func _draw_scope_detail(c: Vector2, r: float, a: float, vp: Vector2) -> void:
	# 镜外保留正常视野,仅轻微变暗(和平精英3倍镜式),不再全黑
	hud.draw_arc(c, r + vp.y * 0.55, 0, TAU, 64, Color(0, 0, 0, 0.26 * a), vp.y * 1.1)
	# 调节旋钮:顶部高低旋钮 + 右侧风偏旋钮,带滚花竖纹与刻度
	for turret in [[c + Vector2(0, -r - 30), Vector2(74, 42)], [c + Vector2(r + 30, 0), Vector2(42, 74)]]:
		var tc: Vector2 = turret[0]
		var ts: Vector2 = turret[1]
		hud.draw_rect(Rect2(tc - ts * 0.5, ts), Color(0.05, 0.055, 0.06, 0.98 * a))
		hud.draw_rect(Rect2(tc - ts * 0.5, Vector2(ts.x, 5)), Color(0.45, 0.48, 0.52, 0.8 * a))
		var horiz: bool = ts.x > ts.y
		for i in range(-3, 4):
			var off := i * 9.0
			if horiz:
				hud.draw_line(tc + Vector2(off, -ts.y * 0.42), tc + Vector2(off, ts.y * 0.42), Color(0.28, 0.30, 0.33, 0.9 * a), 3.0)
			else:
				hud.draw_line(tc + Vector2(-ts.x * 0.42, off), tc + Vector2(ts.x * 0.42, off), Color(0.28, 0.30, 0.33, 0.9 * a), 3.0)
		hud.draw_circle(tc, 5.0, Color(0.55, 0.58, 0.62, 0.95 * a))
	# 厚镜框多层倒角:外圈深黑/中层金属灰渐变分段/内圈高光
	hud.draw_arc(c, r + 4.0, 0, TAU, 96, Color(0.015, 0.015, 0.018, 0.99 * a), 24.0)
	for i in 48:
		var a0 := TAU * i / 48.0
		var shade := 0.10 + 0.16 * maxf(cos(a0 + 2.35), 0.0)  # 左上受光
		hud.draw_arc(c, r - 4.0, a0, a0 + TAU / 48.0 + 0.01, 4, Color(shade, shade * 1.04, shade * 1.12, 0.98 * a), 15.0)
	hud.draw_arc(c, r - 12.0, 0, TAU, 96, Color(0.42, 0.46, 0.50, 0.85 * a), 3.0)
	hud.draw_arc(c, r - 15.0, 0, TAU, 96, Color(0.02, 0.03, 0.035, 0.9 * a), 4.0)
	hud.draw_arc(c, r + 24.0, PI * 0.95, PI * 1.55, 32, Color(0.65, 0.70, 0.76, 0.55 * a), 4.0)
	# 镜框螺丝与倍率刻字
	for ang in [0.65, 2.45, 3.75, 5.55]:
		var sp := c + Vector2(cos(ang), sin(ang)) * (r + 2.0)
		hud.draw_circle(sp, 6.0, Color(0.30, 0.32, 0.35, 0.95 * a))
		hud.draw_line(sp + Vector2(-4, 0), sp + Vector2(4, 0), Color(0.06, 0.06, 0.07, a), 2.0)
	hud.draw_string(font, c + Vector2(-24, r - 34), "%sx" % str(_current_mag()).replace(".0", ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.75, 0.78, 0.80, 0.9 * a))
	# 镜片玻璃感:淡青镀膜底色 + 斜向反光带 + 边缘高光,中心保持清晰
	hud.draw_circle(c, r - 14.0, Color(0.45, 0.72, 0.78, 0.07 * a))
	hud.draw_arc(c, r - 30.0, PI * 0.92, PI * 1.42, 40, Color(0.85, 0.95, 1.0, 0.30 * a), 20.0)
	hud.draw_arc(c, r - 46.0, PI * 0.05, PI * 0.38, 32, Color(0.95, 0.72, 0.42, 0.14 * a), 26.0)
	hud.draw_arc(c, r - 18.0, PI * 1.05, PI * 1.45, 32, Color(0.9, 0.98, 1.0, 0.45 * a), 4.0)
	# 精细分划:中心圈/密位横线刻度/下竖线密位点与数字
	var rc := Color(0.05, 0.05, 0.05, 0.96 * a)
	hud.draw_arc(c, 15.0, 0, TAU, 40, rc, 2.5)
	hud.draw_circle(c, 4.5, Color(1, 0.12, 0.08, 0.98 * a))
	hud.draw_line(c + Vector2(0, -r * 0.82), c + Vector2(0, -15), rc, 2.0)
	hud.draw_line(c + Vector2(0, 15), c + Vector2(0, 150), rc, 2.5)
	hud.draw_line(c + Vector2(-150, 0), c + Vector2(-22, 0), rc, 2.0)
	hud.draw_line(c + Vector2(22, 0), c + Vector2(150, 0), rc, 2.0)
	for i in range(1, 6):
		var dx := 26.0 * i
		var th := 9.0 if i % 2 == 0 else 6.0
		hud.draw_line(c + Vector2(-dx, -th), c + Vector2(-dx, th), rc, 1.8)
		hud.draw_line(c + Vector2(dx, -th), c + Vector2(dx, th), rc, 1.8)
		hud.draw_circle(c + Vector2(0, 28.0 * i), 2.4, rc)
		if i <= 4:
			hud.draw_string(font, c + Vector2(10, 28.0 * i + 5), str(i), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, rc)

func _draw_hud() -> void:
	var vp := hud.size
	var c := vp * 0.5
	# AUG 光学瞄具(0.1.7 精致化):厚实金属镜框/倒角高光/调节旋钮/镜片反光/精细分划,镜外周围可见
	var optic: bool = _current_mag() >= 2.0
	if optic and ads_t > 0.55:
		_draw_scope_detail(c, vp.y * 0.41, clampf((ads_t - 0.55) / 0.45, 0.0, 1.0), vp)
	# 红点/机瞄用 A2B 模型瞄具本身,不再叠 2D 绘制
	# 准星(光学瞄具完全开镜时隐藏,用分划)
	if not (optic and ads_t > 0.9) and ads_t < 0.55:
		var spread := (5.0 + _current_spread() * 620.0) * crosshair_size
		var col: Color = CROSSHAIR_COLORS[crosshair_color_idx]
		col.a = 0.95
		for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			hud.draw_line(c + d * spread, c + d * (spread + 11.0 * crosshair_size), col, 2.5)
		hud.draw_circle(c, 1.8, col)
	# 摇杆底座位置/大小/透明度来自布局自定义,游戏中固定在该位置生效
	var joy_c := joy_origin if (joy_follow and joy_touch >= 0) else _btn_center(JOY_BTN, vp)
	var joy_r := _btn_radius(JOY_BTN)
	var joy_a := _btn_alpha(JOY_BTN)
	hud.draw_circle(joy_c, joy_r, Color(1, 1, 1, 0.10 * joy_a))
	var joy_ring := Color(1, 1, 1, 0.35 * joy_a)
	if layout_edit and layout_sel == "joystick":
		joy_ring = Color(0.4, 1.0, 0.55, 0.95)
	hud.draw_arc(joy_c, joy_r, 0, TAU, 48, joy_ring, 3.0 if layout_edit and layout_sel == "joystick" else 2.0)
	hud.draw_circle(joy_c + joy_vec * joy_r * 0.65, joy_r * 0.44, Color(1, 1, 1, 0.28 * joy_a))
	# 疾跑触发点:手指碰到轮盘时才出现,离开消失;图标朝上(双上箭头)
	if joy_touch >= 0:
		var sc := _sprint_point(joy_c)
		var sc_col := Color(0.98, 0.78, 0.15, 0.95) if joy_sprinting else Color(1, 1, 1, 0.75)
		hud.draw_line(joy_c + Vector2(0, -joy_r), sc + Vector2(0, 30), Color(sc_col, 0.35), 2.0)
		hud.draw_circle(sc, 28, Color(0.12, 0.12, 0.12, 0.65))
		hud.draw_arc(sc, 28, 0, TAU, 40, sc_col, 2.5)
		for dy in [-2.0, 11.0]:
			hud.draw_line(sc + Vector2(-13, dy), sc + Vector2(0, dy - 13), sc_col, 5.0)
			hud.draw_line(sc + Vector2(0, dy - 13), sc + Vector2(13, dy), sc_col, 5.0)
		for dy in [38.0, 51.0]:
			hud.draw_line(sc + Vector2(-12, dy), sc + Vector2(0, dy - 10), sc_col, 4.0)
			hud.draw_line(sc + Vector2(0, dy - 10), sc + Vector2(12, dy), sc_col, 4.0)
	if bp_toast_t > 0.0 and bp_toast != "" and not bp_open:
		var tw2 := font.get_string_size(bp_toast, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		var tp2 := Vector2(vp.x * 0.5 - tw2 * 0.5 - 16, vp.y * 0.16)
		hud.draw_rect(Rect2(tp2, Vector2(tw2 + 32, 40)), Color(0.05, 0.06, 0.07, 0.88))
		hud.draw_string(font, tp2 + Vector2(16, 28), bp_toast, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.95, 0.95, 0.9))
	# 掉落物靠近:拾取 + 查看全部两个图标按钮(离开范围消失)
	if not bp_near.is_empty() and not bp_open and is_instance_valid(bp_near.item):
		var centers := _bp_pickup_centers(vp)
		var iname := _bp_item_name(bp_near.item)
		var nw := font.get_string_size(iname, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		hud.draw_rect(Rect2(centers[0] + Vector2(-nw * 0.5 - 12, -92), Vector2(nw + 24, 34)), Color(0.05, 0.06, 0.07, 0.85))
		hud.draw_string(font, centers[0] + Vector2(-nw * 0.5, -68), iname, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.98, 0.88, 0.45))
		for bi in 2:
			var bc: Vector2 = centers[bi]
			hud.draw_circle(bc, 46, Color(0.08, 0.09, 0.10, 0.72))
			hud.draw_arc(bc, 46, 0, TAU, 48, Color(0.98, 0.78, 0.15, 0.9), 2.5)
			if bi == 0:
				hud.draw_line(bc + Vector2(0, 14), bc + Vector2(0, -16), Color(0.95, 0.95, 0.92), 6.0)
				hud.draw_line(bc + Vector2(-13, -4), bc + Vector2(0, -18), Color(0.95, 0.95, 0.92), 6.0)
				hud.draw_line(bc + Vector2(13, -4), bc + Vector2(0, -18), Color(0.95, 0.95, 0.92), 6.0)
				hud.draw_line(bc + Vector2(-18, 20), bc + Vector2(18, 20), Color(0.95, 0.95, 0.92), 5.0)
			else:
				for gx in [-1, 0, 1]:
					for gy in [-1, 0, 1]:
						hud.draw_rect(Rect2(bc + Vector2(gx * 17 - 6, gy * 17 - 6), Vector2(12, 12)), Color(0.95, 0.95, 0.92))
			var bl := "拾取 F" if bi == 0 else "查看全部"
			var bw := font.get_string_size(bl, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
			hud.draw_string(font, bc + Vector2(-bw * 0.5, 68), bl, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(0.95, 0.95, 0.92))
	# 图标按钮
	for b in BTNS:
		var center := _btn_center(b, vp)
		var r := _btn_radius(b)
		var a := _btn_alpha(b)
		var held: bool = touch_held.get(b[0], false) or (b[0] == "ads" and touch_ads_toggle)
		hud.draw_circle(center, r, Color(1, 1, 1, (0.30 if held else 0.13) * a))
		var ring := Color(1, 1, 1, 0.45 * a)
		if layout_edit and b[0] == layout_sel:
			ring = Color(0.4, 1.0, 0.55, 0.95)
		hud.draw_arc(center, r, 0, TAU, 48, ring, 3.0 if layout_edit and b[0] == layout_sel else 2.0)
		_draw_icon(b[3], center, r * 0.55, a)


# 用户图标包(570图标,个人/商业可用无需署名)中对得上的按键图标,白色透明底;
# 蹲下/趴下/探头包里没有对应图标,保持下方手绘剪影不动。
const ICON_TEX := {
	"fire": preload("res://assets/icons/fire.png"),      # 子弹
	"ads": preload("res://assets/icons/ads.png"),        # 搜索(放大镜)
	"jump": preload("res://assets/icons/jump.png"),      # 上箭头
	"sprint": preload("res://assets/icons/sprint.png"),  # 快进
	"reload": preload("res://assets/icons/reload.png"),  # 刷新
	"swap": preload("res://assets/icons/swap.png"),      # 步枪
}

func _draw_icon(kind: String, c: Vector2, s: float, alpha := 1.0) -> void:
	if ICON_TEX.has(kind):
		var sz := s * 2.0
		hud.draw_texture_rect(ICON_TEX[kind], Rect2(c - Vector2(sz, sz) * 0.5, Vector2(sz, sz)),
			false, Color(1, 1, 1, 0.92 * alpha))
		return
	var col := Color(1, 1, 1, 0.9 * alpha)
	match kind:
		"fire":  # 子弹
			hud.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-s * 0.28, s * 0.7), c + Vector2(-s * 0.28, -s * 0.1),
				c + Vector2(0, -s * 0.85), c + Vector2(s * 0.28, -s * 0.1),
				c + Vector2(s * 0.28, s * 0.7)]), col)
		"ads":  # 瞄准镜
			hud.draw_arc(c, s * 0.75, 0, TAU, 40, col, 3.0)
			hud.draw_line(c + Vector2(-s, 0), c + Vector2(s, 0), col, 2.0)
			hud.draw_line(c + Vector2(0, -s), c + Vector2(0, s), col, 2.0)
		"jump":
			hud.draw_line(c + Vector2(0, s * 0.8), c + Vector2(0, -s * 0.6), col, 4.0)
			hud.draw_line(c + Vector2(-s * 0.5, -s * 0.1), c + Vector2(0, -s * 0.7), col, 4.0)
			hud.draw_line(c + Vector2(s * 0.5, -s * 0.1), c + Vector2(0, -s * 0.7), col, 4.0)
		"crouch":  # 蹲姿剪影:头低、背弓、膝弯
			hud.draw_circle(c + Vector2(-s * 0.45, -s * 0.5), s * 0.27, col)
			hud.draw_line(c + Vector2(-s * 0.38, -s * 0.25), c + Vector2(s * 0.05, s * 0.05), col, 6.0)
			hud.draw_line(c + Vector2(s * 0.05, s * 0.05), c + Vector2(-s * 0.25, s * 0.55), col, 6.0)
			hud.draw_line(c + Vector2(-s * 0.25, s * 0.55), c + Vector2(s * 0.35, s * 0.72), col, 6.0)
			hud.draw_line(c + Vector2(-s * 0.3, -s * 0.15), c + Vector2(s * 0.3, s * 0.35), col, 5.0)
			hud.draw_line(c + Vector2(-s * 0.75, s * 0.78), c + Vector2(s * 0.75, s * 0.78), col, 3.0)
		"prone":  # 趴姿剪影:身体贴地横卧
			hud.draw_circle(c + Vector2(-s * 0.62, s * 0.28), s * 0.27, col)
			hud.draw_line(c + Vector2(-s * 0.42, s * 0.45), c + Vector2(s * 0.35, s * 0.55), col, 7.0)
			hud.draw_line(c + Vector2(s * 0.35, s * 0.55), c + Vector2(s * 0.78, s * 0.38), col, 6.0)
			hud.draw_line(c + Vector2(-s * 0.35, s * 0.55), c + Vector2(-s * 0.55, s * 0.78), col, 5.0)
			hud.draw_line(c + Vector2(-s * 0.85, s * 0.82), c + Vector2(s * 0.85, s * 0.82), col, 3.0)
		"sprint":  # 双箭头
			for dx in [-s * 0.35, s * 0.25]:
				hud.draw_line(c + Vector2(dx - s * 0.3, -s * 0.6), c + Vector2(dx + s * 0.3, 0), col, 4.0)
				hud.draw_line(c + Vector2(dx + s * 0.3, 0), c + Vector2(dx - s * 0.3, s * 0.6), col, 4.0)
		"reload":  # 环形箭头
			hud.draw_arc(c, s * 0.7, -0.4, TAU - 1.1, 36, col, 4.0)
			hud.draw_colored_polygon(PackedVector2Array([
				c + Vector2(s * 0.75, -s * 0.55), c + Vector2(s * 0.25, -s * 0.75),
				c + Vector2(s * 0.55, -s * 0.05)]), col)
		"swap":
			hud.draw_line(c + Vector2(-s * 0.7, -s * 0.3), c + Vector2(s * 0.55, -s * 0.3), col, 4.0)
			hud.draw_line(c + Vector2(s * 0.2, -s * 0.65), c + Vector2(s * 0.6, -s * 0.3), col, 4.0)
			hud.draw_line(c + Vector2(s * 0.7, s * 0.3), c + Vector2(-s * 0.55, s * 0.3), col, 4.0)
			hud.draw_line(c + Vector2(-s * 0.2, s * 0.65), c + Vector2(-s * 0.6, s * 0.3), col, 4.0)
		"knife":  # M9刺刀剪影:斜刀身+护手+柄
			hud.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-s * 0.15, s * 0.25), c + Vector2(s * 0.75, -s * 0.85),
				c + Vector2(s * 0.88, -s * 0.62), c + Vector2(s * 0.08, s * 0.42)]), col)
			hud.draw_line(c + Vector2(-s * 0.32, s * 0.08), c + Vector2(s * 0.18, s * 0.58), col, 5.0)
			hud.draw_line(c + Vector2(-s * 0.08, s * 0.34), c + Vector2(-s * 0.62, s * 0.88), col, 7.0)
		"backpack":  # 背包剪影:包身+提手+前袋
			hud.draw_arc(c + Vector2(0, -s * 0.62), s * 0.3, PI, TAU, 20, col, 5.0)
			hud.draw_rect(Rect2(c + Vector2(-s * 0.58, -s * 0.55), Vector2(s * 1.16, s * 1.4)), col)
			hud.draw_rect(Rect2(c + Vector2(-s * 0.36, s * 0.05), Vector2(s * 0.72, s * 0.58)), Color(0.12, 0.13, 0.15, 0.85 * alpha))
			hud.draw_line(c + Vector2(-s * 0.58, -s * 0.12), c + Vector2(s * 0.58, -s * 0.12), Color(0.12, 0.13, 0.15, 0.85 * alpha), 4.0)
		"gunsmith":  # 改枪:瞄具圆环+十字+底座
			hud.draw_arc(c + Vector2(0, -s * 0.18), s * 0.52, 0, TAU, 36, col, 6.0)
			hud.draw_circle(c + Vector2(0, -s * 0.18), 4.0, Color(1, 0.15, 0.1, 0.95 * alpha))
			hud.draw_line(c + Vector2(0, s * 0.34), c + Vector2(0, s * 0.62), col, 7.0)
			hud.draw_line(c + Vector2(-s * 0.55, s * 0.78), c + Vector2(s * 0.55, s * 0.78), col, 7.0)
		"lean_l", "lean_r":  # 墙边探头:竖墙 + 头探出 + 箭头
			var dir := -1.0 if kind == "lean_l" else 1.0
			hud.draw_rect(Rect2(c + Vector2(-dir * s * 0.55 - s * 0.14, -s * 0.85), Vector2(s * 0.28, s * 1.7)), col)
			hud.draw_circle(c + Vector2(dir * s * 0.28, -s * 0.45), s * 0.3, col)
			hud.draw_line(c + Vector2(dir * s * 0.2, -s * 0.15), c + Vector2(-dir * s * 0.3, s * 0.75), col, 6.0)
			hud.draw_line(c + Vector2(dir * s * 0.35, s * 0.45), c + Vector2(dir * s * 0.85, s * 0.45), col, 4.0)
			hud.draw_line(c + Vector2(dir * s * 0.6, s * 0.2), c + Vector2(dir * s * 0.88, s * 0.45), col, 4.0)
			hud.draw_line(c + Vector2(dir * s * 0.6, s * 0.7), c + Vector2(dir * s * 0.88, s * 0.45), col, 4.0)

# ================= 设置界面(全屏页,右侧分类标签,右上✕退出;布局参考和平精英,资产原创) =================
var menu_pages := {}
var menu_tabs := {}
var menu_page_name := "基础"

func _fit_menu() -> void:
	# 全屏设置页:面板撑满视口,关闭键在标题行右上角固定,不被内容顶出屏
	if menu_panel:
		menu_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
		menu_panel.offset_left = 0
		menu_panel.offset_right = 0
		menu_panel.offset_top = 0
		menu_panel.offset_bottom = 0

func _mk_label(text: String, size := 20, col := Color(0.92, 0.93, 0.9)) -> Label:
	var lb := Label.new()
	lb.text = text
	lb.add_theme_font_override("font", font)
	lb.add_theme_font_size_override("font_size", size)
	lb.add_theme_color_override("font_color", col)
	return lb

func _style_btn(btn: Button, active: bool) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.98, 0.78, 0.15, 0.95) if active else Color(0.22, 0.24, 0.26, 0.9)
	sb.corner_radius_top_left = 8
	sb.corner_radius_top_right = 8
	sb.corner_radius_bottom_left = 8
	sb.corner_radius_bottom_right = 8
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_color_override("font_color", Color(0.08, 0.08, 0.08) if active else Color(0.9, 0.9, 0.88))
	btn.add_theme_font_override("font", font)
	btn.add_theme_font_size_override("font_size", 20)

# 两列开关项:左标签,右 关/开 切换(和平精英式)
func _switch_row(label_text: String, value: bool, cb: Callable) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	var lb := _mk_label(label_text)
	lb.custom_minimum_size = Vector2(340, 0)
	lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(lb)
	var off := Button.new()
	off.text = "关"
	off.custom_minimum_size = Vector2(92, 46)
	var on := Button.new()
	on.text = "开"
	on.custom_minimum_size = Vector2(92, 46)
	_style_btn(off, not value)
	_style_btn(on, value)
	off.pressed.connect(func() -> void:
		_style_btn(off, true)
		_style_btn(on, false)
		cb.call(false)
		_save_config())
	on.pressed.connect(func() -> void:
		_style_btn(off, false)
		_style_btn(on, true)
		cb.call(true)
		_save_config())
	hb.add_child(off)
	hb.add_child(on)
	return hb

# 多选一:选项按钮排成一行,选中高亮
func _choice_row(label_text: String, options: Array, idx: int, cb: Callable) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	var lb := _mk_label(label_text)
	lb.custom_minimum_size = Vector2(340, 0)
	lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(lb)
	var btns: Array = []
	for i in options.size():
		var b := Button.new()
		b.text = str(options[i])
		b.custom_minimum_size = Vector2(118, 46)
		_style_btn(b, i == idx)
		var ii := i
		b.pressed.connect(func() -> void:
			for j in btns.size():
				_style_btn(btns[j], j == ii)
			cb.call(ii)
			_save_config())
		btns.append(b)
		hb.add_child(b)
	return hb

# 滑杆项带百分比/数值显示
func _slider_row(label_text: String, val: float, mn: float, mx: float, cb: Callable, suffix := "%") -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	var lb := _mk_label(label_text)
	lb.custom_minimum_size = Vector2(340, 0)
	lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(lb)
	var sl := HSlider.new()
	sl.min_value = mn
	sl.max_value = mx
	sl.value = val
	sl.custom_minimum_size = Vector2(300, 46)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var vl := _mk_label("%d%s" % [int(round(val)), suffix])
	vl.custom_minimum_size = Vector2(84, 0)
	sl.value_changed.connect(func(v: float) -> void:
		vl.text = "%d%s" % [int(round(v)), suffix]
		cb.call(v))
	hb.add_child(sl)
	hb.add_child(vl)
	return hb

func _show_menu_page(name: String) -> void:
	menu_page_name = name
	for k in menu_pages:
		(menu_pages[k] as Control).visible = k == name
	for k in menu_tabs:
		_style_btn(menu_tabs[k], k == name)

func _build_menu() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	menu_dim = ColorRect.new()
	menu_dim.color = Color(0.05, 0.06, 0.07, 1.0)
	menu_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(menu_dim)
	menu_panel = PanelContainer.new()
	menu_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.09, 0.10, 1.0)
	sb.content_margin_left = 28
	sb.content_margin_right = 28
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	menu_panel.add_theme_stylebox_override("panel", sb)
	layer.add_child(menu_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	menu_panel.add_child(vb)
	# 标题行:设置 + 右上角固定 ✕ 退出(始终可见可点)
	var head := HBoxContainer.new()
	var title := _mk_label("设置  (移动模拟器 v%s)" % VERSION, 30)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	status_label = _mk_label("", 17, Color(0.75, 0.85, 0.75))
	head.add_child(status_label)
	menu_close_btn = Button.new()
	menu_close_btn.text = "✕"
	menu_close_btn.custom_minimum_size = Vector2(64, 56)
	menu_close_btn.add_theme_font_override("font", font)
	menu_close_btn.add_theme_font_size_override("font_size", 34)
	_style_btn(menu_close_btn, false)
	menu_close_btn.pressed.connect(func() -> void: _open_menu(false))
	head.add_child(menu_close_btn)
	vb.add_child(head)
	# 主体:左侧内容区(两列开关项,两列排布) + 右侧竖排分类标签
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 18)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(body)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(content)
	var tabs := VBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	tabs.custom_minimum_size = Vector2(150, 0)
	body.add_child(tabs)

	var page_names := ["基础", "画面", "操作", "灵敏度", "键鼠绑定", "关于"]
	for pn in page_names:
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var rows := VBoxContainer.new()
		rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rows.add_theme_constant_override("separation", 12)
		scroll.add_child(rows)
		content.add_child(scroll)
		menu_pages[pn] = scroll
		var tab := Button.new()
		tab.text = pn
		tab.custom_minimum_size = Vector2(150, 62)
		tab.pressed.connect(_show_menu_page.bind(pn))
		tabs.add_child(tab)
		menu_tabs[pn] = tab
	menu_scroll = menu_pages["基础"]

	# ---- 基础 ----
	var base: VBoxContainer = menu_pages["基础"].get_child(0)
	var layout_btn := Button.new()
	layout_btn.text = "✋ 触摸按键布局 — 拖动按钮和摇杆到任意位置 / 调大小透明度"
	layout_btn.custom_minimum_size = Vector2(0, 62)
	_style_btn(layout_btn, true)
	layout_btn.add_theme_font_size_override("font_size", 24)
	layout_btn.pressed.connect(func() -> void: _set_layout_edit(true))
	base.add_child(layout_btn)
	base.add_child(_choice_row("开镜方式", ["长按开镜", "点击开镜", "混合开镜"], ads_mode,
		func(i: int) -> void:
			ads_mode = i
			touch_ads_toggle = false
			touch_held["ads"] = false))
	base.add_child(_switch_row("开镜可滑动屏幕", ads_slide,
		func(v: bool) -> void: ads_slide = v))
	base.add_child(_switch_row("探头可滑动屏幕", lean_slide,
		func(v: bool) -> void: lean_slide = v))
	base.add_child(_choice_row("开火模式", ["自动", "三连点射"], fire_mode,
		func(i: int) -> void: fire_mode = i))
	base.add_child(_switch_row("开火震动", vibrate_on,
		func(v: bool) -> void: vibrate_on = v))
	base.add_child(_choice_row("手模", ["防毒面具士兵", "机器人手"], hand_opt,
		func(i: int) -> void:
			hand_opt = i
			_apply_hand_opt()
			_save_config()))
	base.add_child(_slider_row("总音量", master_volume * 100.0, 0, 100,
		func(v: float) -> void:
			master_volume = v / 100.0
			_apply_volume()
			_save_config()))
	base.add_child(_choice_row("鼠标模式(捕获需点画面生效)", ["指针捕获", "隐藏+边缘回中"], mouse_mode_opt,
		func(i: int) -> void: mouse_mode_opt = i))

	# ---- 画面 ----
	var gfx: VBoxContainer = menu_pages["画面"].get_child(0)
	gfx.add_child(_slider_row("视野 FOV", fov_base, 60, 100,
		func(v: float) -> void:
			fov_base = v
			_save_config(), "°"))
	gfx.add_child(_choice_row("帧率上限", ["60", "90", "120"], [60, 90, 120].find(fps_opt),
		func(i: int) -> void:
			fps_opt = [60, 90, 120][i]
			Engine.max_fps = fps_opt))
	gfx.add_child(_slider_row("准星大小", crosshair_size * 100.0, 50, 200,
		func(v: float) -> void:
			crosshair_size = v / 100.0
			_save_config()))
	gfx.add_child(_choice_row("准星颜色", ["绿", "白", "红", "黄"], crosshair_color_idx,
		func(i: int) -> void: crosshair_color_idx = i))
	gfx.add_child(_slider_row("按钮透明度", global_btn_alpha * 100.0, 20, 100,
		func(v: float) -> void:
			global_btn_alpha = v / 100.0
			_save_config()))
	gfx.add_child(_slider_row("视角摇晃强度", sway_amount * 100.0, 0, 100,
		func(v: float) -> void:
			sway_amount = v / 100.0
			_save_config()))

	# ---- 操作 ----
	var ctrl: VBoxContainer = menu_pages["操作"].get_child(0)
	ctrl.add_child(_choice_row("摇杆模式", ["固定摇杆", "跟随摇杆"], 1 if joy_follow else 0,
		func(i: int) -> void: joy_follow = i == 1))
	ctrl.add_child(_slider_row("疾跑点距离(离轮盘中心)", sprint_dist, 60, 220,
		func(v: float) -> void: sprint_dist = v))
	ctrl.add_child(_switch_row("陀螺仪", gyro_on,
		func(v: bool) -> void: gyro_on = v))
	ctrl.add_child(_slider_row("陀螺仪灵敏度", gyro_sens * 100.0, 20, 300,
		func(v: float) -> void:
			gyro_sens = v / 100.0
			_save_config()))

	# ---- 灵敏度 ----
	var sens: VBoxContainer = menu_pages["灵敏度"].get_child(0)
	sens.add_child(_slider_row("腰射灵敏度(触摸)", touch_sens_mul * 100.0, 30, 250,
		func(v: float) -> void:
			touch_sens_mul = v / 100.0
			_save_config()))
	sens.add_child(_slider_row("开镜灵敏度", ads_sens_mul * 100.0, 10, 150,
		func(v: float) -> void:
			ads_sens_mul = v / 100.0
			_save_config()))
	sens.add_child(_slider_row("鼠标灵敏度", mouse_sens * 10000.0, 5, 80,
		func(v: float) -> void:
			mouse_sens = v / 10000.0
			_save_config(), ""))

	# ---- 键鼠绑定 ----
	var bind: VBoxContainer = menu_pages["键鼠绑定"].get_child(0)
	bind.add_child(_mk_label("点右侧按钮后,按任意键盘键或鼠标键完成绑定", 17, Color(0.75, 0.85, 0.75)))
	for row in ACTIONS:
		var act: String = row[0]
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)
		var lb := _mk_label(row[1])
		lb.custom_minimum_size = Vector2(340, 0)
		lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(lb)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(280, 46)
		_style_btn(btn, false)
		btn.pressed.connect(_start_listen.bind(act))
		hb.add_child(btn)
		bind.add_child(hb)
		bind_rows[act] = btn
	var reset := Button.new()
	reset.text = "恢复默认绑定"
	reset.custom_minimum_size = Vector2(0, 54)
	_style_btn(reset, false)
	reset.pressed.connect(func() -> void:
		bindings = _default_bindings()
		_save_config()
		_refresh_bind_rows()
		status_label.text = "已恢复默认绑定")
	bind.add_child(reset)

	# ---- 关于 ----
	var about: VBoxContainer = menu_pages["关于"].get_child(0)
	about.add_child(_mk_label("黑域·先行2 v%s(独立版,不覆盖旧版先行)" % VERSION, 24))
	var credits := _mk_label("枪械/手模/动画: Project A2B 免费 Core Pack(可商用,不可转售资产本身)\n按键图标: 用户提供的 570 图标包(个人/商业可用,无需署名)\n刺刀: Quaternius CC0 模型,经 Touhid-HZ/shooter-asset-library(CC0,无需署名)\nAK 枪声/换弹/脚步: 用户提供的录音\n背包系统: GLoot v2.4.13 © Peter Kish,MIT 许可证(全文见 addons/gloot/LICENSE)\n人物手模: 防毒面具士兵 © 天幻117,模之屋,允许开源使用", 17, Color(0.65, 0.68, 0.65))
	about.add_child(credits)

	menu_panel.visible = false
	menu_dim.visible = false
	_show_menu_page("基础")
	_refresh_bind_rows()

func _refresh_bind_rows() -> void:
	for act in bind_rows:
		(bind_rows[act] as Button).text = _bind_name(act)

func _start_listen(act: String) -> void:
	listening_action = act
	(bind_rows[act] as Button).text = "请按键…(Esc取消)"
	status_label.text = "正在绑定「%s」:按键盘键或鼠标键" % _action_label(act)

func _action_label(act: String) -> String:
	for row in ACTIONS:
		if row[0] == act:
			return row[1]
	return act

func _apply_binding(act: String, kind: String, code: int) -> void:
	# 冲突:与占用该键的动作交换
	var conflicted := false
	for other in bindings:
		if other != act and bindings[other].kind == kind and int(bindings[other].code) == code:
			bindings[other] = bindings[act].duplicate()
			status_label.text = "与「%s」冲突,已交换绑定" % _action_label(other)
			conflicted = true
			break
	if not conflicted:
		status_label.text = "「%s」已绑定" % _action_label(act)
	bindings[act] = {"kind": kind, "code": code}
	_save_config()
	_refresh_bind_rows()

func _open_menu(open: bool) -> void:
	if open and bp_open:
		_bp_open(false)
	menu_open = open
	menu_panel.visible = open
	if menu_dim:
		menu_dim.visible = open
	if open:
		_fit_menu()
	listening_action = ""
	if open:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_refresh_bind_rows()
	else:
		# 关闭设置先显示光标,点一下画面在鼠标事件里重新请求指针捕获(安卓需点击事件里请求)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# ================= 输入 =================
const TOUCH_MOUSE_DEVICE := -1  # DEVICE_ID_TOUCH_MOUSE=-1(官方文档),-2 是 INTERNAL;旧值写错导致摸屏仍被当真实鼠标

func _layout_pick(pos: Vector2, vp: Vector2) -> void:
	# 只避开面板里真正的滑杆/按钮;面板背景区域穿透,被面板盖住的键也能点中拖出
	for c in layout_controls:
		var ctl := c as Control
		if ctl and ctl.is_visible_in_tree() and ctl.get_global_rect().has_point(pos):
			return
	# 取离手指最近的键(含摇杆),重叠时也不会选错
	var best: Array = []
	var best_d := INF
	for b in BTNS + [JOY_BTN]:
		var d := pos.distance_to(_btn_center(b, vp))
		if d <= _btn_radius(b) + 18.0 and d < best_d:
			best = b
			best_d = d
	if not best.is_empty():
		layout_sel = best[0]
		layout_drag = true
		layout_grab_off = _btn_center(best, vp) - pos  # 抓取偏移,按钮不跳到手指中心
		_ensure_layout_entry(best, vp)
		_sync_layout_sliders()
		hud.queue_redraw()

func _layout_move(pos: Vector2, vp: Vector2) -> void:
	if not layout.has(layout_sel):
		return
	var c := pos + layout_grab_off
	layout[layout_sel].fx = clampf(c.x / vp.x, 0.03, 0.97)
	layout[layout_sel].fy = clampf(c.y / vp.y, 0.05, 0.95)
	hud.queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		keys_down.clear()
		mouse_down.clear()

func _input(event: InputEvent) -> void:
	# 布局编辑模式:只拖按钮,不开火/不移动/不转视角
	if layout_edit:
		if event is InputEventKey and event.pressed and not event.echo:
			var lk := (event as InputEventKey).physical_keycode
			if lk == 0:
				lk = (event as InputEventKey).keycode
			if lk == KEY_ESCAPE:
				_set_layout_edit(false)
				return
		var vp := get_viewport().get_visible_rect().size
		if event is InputEventScreenTouch:
			var e := event as InputEventScreenTouch
			if e.pressed:
				_layout_pick(e.position, vp)
			else:
				if layout_drag:
					_save_config()
				layout_drag = false
		elif event is InputEventScreenDrag and layout_drag:
			_layout_move((event as InputEventScreenDrag).position, vp)
		elif event is InputEventMouseButton and event.device != TOUCH_MOUSE_DEVICE:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					_layout_pick(mb.position, vp)
				else:
					if layout_drag:
						_save_config()
					layout_drag = false
		elif event is InputEventMouseMotion and layout_drag and event.device != TOUCH_MOUSE_DEVICE:
			_layout_move((event as InputEventMouseMotion).position, vp)
		return
	# 背包打开:接管全部输入(触摸+真实键鼠同一套拖拽),不移动/不开火/不转视角
	if bp_open:
		if event is InputEventKey and event.pressed and not event.echo:
			var bk := int((event as InputEventKey).physical_keycode)
			if bk == 0:
				bk = int((event as InputEventKey).keycode)
			if bk == KEY_ESCAPE or _event_matches(event, "backpack"):
				_bp_open(false)
			elif bk == KEY_R:
				_bp_rotate_action()  # 背包内 R=旋转(换弹被背包锁住,不冲突)
		elif event is InputEventScreenTouch:
			var te := event as InputEventScreenTouch
			if te.pressed:
				_bp_pointer_down(te.position)
			else:
				_bp_pointer_up(te.position)
		elif event is InputEventScreenDrag:
			_bp_pointer_move((event as InputEventScreenDrag).position)
		elif event is InputEventMouseButton and event.device != TOUCH_MOUSE_DEVICE:
			var mb2 := event as InputEventMouseButton
			if mb2.button_index == MOUSE_BUTTON_LEFT:
				if mb2.pressed:
					_bp_pointer_down(mb2.position)
				else:
					_bp_pointer_up(mb2.position)
			elif mb2.button_index == MOUSE_BUTTON_RIGHT and mb2.pressed:
				_bp_pointer_down(mb2.position, true)
		elif event is InputEventMouseMotion and event.device != TOUCH_MOUSE_DEVICE:
			_bp_pointer_move((event as InputEventMouseMotion).position)
		return
	# 触摸模拟出的鼠标事件一律不进键鼠逻辑(只让 GUI 按钮用),防摸屏=按住鼠标左键开火
	var is_touch_mouse := event.device == TOUCH_MOUSE_DEVICE and (
		event is InputEventMouseButton or event is InputEventMouseMotion)
	# 绑定监听优先(只认真实键盘/鼠标,手指点绑定行不会误绑鼠标左键)
	if menu_open and listening_action != "":
		if event is InputEventKey and event.pressed and not event.echo:
			var k := (event as InputEventKey).physical_keycode
			if k == 0:
				k = (event as InputEventKey).keycode
			if k == KEY_ESCAPE or k == 0:
				listening_action = ""
				_refresh_bind_rows()
				status_label.text = "已取消绑定"
			else:
				var act := listening_action
				listening_action = ""
				_apply_binding(act, "key", int(k))
			get_viewport().set_input_as_handled()
			return
		if event is InputEventMouseButton and event.pressed and not is_touch_mouse:
			var act2 := listening_action
			listening_action = ""
			_apply_binding(act2, "mouse", int((event as InputEventMouseButton).button_index))
			get_viewport().set_input_as_handled()
			return
		if is_touch_mouse:
			return
	# 真实键盘状态跟踪(释放也要记,菜单开关时清空防粘键)
	if event is InputEventKey:
		var ek := event as InputEventKey
		var code := int(ek.physical_keycode)
		if code == 0:
			code = int(ek.keycode)
		if code > 0 and not ek.echo:
			if ek.pressed:
				if code == KEY_ESCAPE or _event_matches(event, "menu"):
					keys_down.clear()
					mouse_down.clear()
					_open_menu(not menu_open)
					return
				if not menu_open and _event_matches(event, "backpack"):
					_bp_open(true)
					return
				if not menu_open:
					keys_down[code] = true
			else:
				keys_down.erase(code)
		if menu_open:
			return
	# 真实鼠标状态跟踪
	if event is InputEventMouseButton and not is_touch_mouse:
		var mb := event as InputEventMouseButton
		var bi := int(mb.button_index)
		if bi == MOUSE_BUTTON_WHEEL_UP or bi == MOUSE_BUTTON_WHEEL_DOWN:
			if mb.pressed and not menu_open:
				_equip_gun(gun_idx + (1 if bi == MOUSE_BUTTON_WHEEL_UP else -1))
				for row in ACTIONS:
					var b: Dictionary = bindings[row[0]]
					if b.kind == "mouse" and int(b.code) == bi:
						_trigger_action(row[0])
			return
		if mb.pressed:
			if bp_recapture_pending and bi == MOUSE_BUTTON_LEFT and not menu_open:
				bp_recapture_pending = false
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if mouse_mode_opt == 0 else Input.MOUSE_MODE_HIDDEN
				return
			if not menu_open:
				mouse_down[bi] = true
				# 安卓指针捕获必须在真实鼠标点击事件里请求,_ready 里请求可能失败
				if mouse_mode_opt == 0:
					Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
				else:
					Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		else:
			mouse_down.erase(bi)
		return
	if menu_open:
		return
	# 鼠标视角:只认真实鼠标(触摸划视角走 ScreenDrag,不重复)
	if event is InputEventMouseMotion and not is_touch_mouse:
		var mm := event as InputEventMouseMotion
		if warp_ignore:
			warp_ignore = false
			return
		if mm.relative.length() < 400.0:
			_look(mm.relative)
		# 安卓指针捕获失效兜底:光标仍是绝对位置,到边缘就回中,避免碰边框转不动
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			var vp := get_viewport().get_visible_rect().size
			var pos := mm.position
			if pos.x < 6.0 or pos.y < 6.0 or pos.x > vp.x - 6.0 or pos.y > vp.y - 6.0:
				warp_ignore = true
				Input.warp_mouse(vp * 0.5)
		return
	# 触摸
	if event is InputEventScreenTouch:
		_on_touch(event as InputEventScreenTouch)
	elif event is InputEventScreenDrag:
		_on_drag(event as InputEventScreenDrag)

func _event_matches(event: InputEvent, act: String) -> bool:
	var b: Dictionary = bindings[act]
	if b.kind == "key" and event is InputEventKey:
		var k := (event as InputEventKey).physical_keycode
		if k == 0:
			k = (event as InputEventKey).keycode
		return int(k) == int(b.code)
	if b.kind == "mouse" and event is InputEventMouseButton:
		return int((event as InputEventMouseButton).button_index) == int(b.code)
	return false

func _trigger_action(act: String) -> void:
	match act:
		"next_weapon":
			_equip_gun(gun_idx + 1)
		"reload":
			_start_reload()
		"jump":
			touch_held["jump"] = true
			await get_tree().create_timer(0.12).timeout
			touch_held["jump"] = false

func _look(rel: Vector2) -> void:
	var sens := mouse_sens * lerpf(1.0, ads_sens_mul, ads_t)
	yaw -= rel.x * sens
	pitch = clampf(pitch - rel.y * sens, -1.45, 1.45)
	look_vel += rel

func _on_touch(e: InputEventScreenTouch) -> void:
	var vp := get_viewport().get_visible_rect().size
	if e.pressed:
		# 掉落物靠近按钮:拾取/查看全部(不挡开火键,位置在右侧中部)
		if not bp_near.is_empty() and not bp_open:
			var centers := _bp_pickup_centers(vp)
			if e.position.distance_to(centers[0]) <= 56.0:
				_bp_pickup_nearest()
				return
			if e.position.distance_to(centers[1]) <= 56.0:
				_bp_open_ground()
				return
		# 先判图标按钮
		for b in BTNS:
			if e.position.distance_to(_btn_center(b, vp)) <= _btn_radius(b) + 8.0:
				btn_touch[e.index] = b[0]
				if b[0] == "ads":
					# 开镜方式:0长按(按住开松开关) 1点击(点一下开关) 2混合(短点切换/长按按住)
					ads_press_at[e.index] = time_alive
					if ads_mode == 1:
						touch_ads_toggle = not touch_ads_toggle
					else:
						touch_held["ads"] = true
				elif b[0] == "backpack":
					_bp_open(true)
				elif b[0] == "gunsmith":
					_bp_open_gunsmith()
				elif b[0] == "next_weapon":
					_equip_gun(gun_idx + 1)
				elif b[0] == "knife":
					_equip_gun(4 if gun_idx != 4 else 0)
				elif b[0] == "reload":
					_start_reload()
				else:
					touch_held[b[0]] = true
				return
		# 摇杆:固定=按住布局底座附近触发;跟随=左半屏落点为原点
		var joy_c := joy_origin if (joy_follow and joy_touch >= 0) else _btn_center(JOY_BTN, vp)
		if joy_touch < 0 and joy_follow and e.position.x < vp.x * 0.45:
			joy_touch = e.index
			joy_origin = e.position
			joy_touch_pos = e.position
			joy_vec = Vector2.ZERO
		elif joy_touch < 0 and e.position.distance_to(joy_c) <= maxf(_btn_radius(JOY_BTN) * 1.65, 105.0):
			joy_touch = e.index
			joy_origin = joy_c
			joy_touch_pos = e.position
			joy_vec = ((e.position - joy_c) / _btn_radius(JOY_BTN)).limit_length(1.0)
		elif look_touch < 0:
			look_touch = e.index
			look_last = e.position
	else:
		if btn_touch.has(e.index):
			var bid: String = btn_touch[e.index]
			if bid == "ads" and ads_mode == 2:
				# 混合开镜:短点(<0.25s)切换开关,长按松开关闭
				var dur := time_alive - float(ads_press_at.get(e.index, time_alive))
				if dur < 0.25:
					touch_ads_toggle = not touch_ads_toggle
				else:
					touch_ads_toggle = false
			ads_press_at.erase(e.index)
			touch_held[bid] = false
			btn_touch.erase(e.index)
		if e.index == joy_touch:
			joy_touch = -1
			joy_vec = Vector2.ZERO
		if e.index == look_touch:
			look_touch = -1

func _on_drag(e: InputEventScreenDrag) -> void:
	if e.index == joy_touch:
		if not joy_follow:
			var vp := get_viewport().get_visible_rect().size
			joy_origin = _btn_center(JOY_BTN, vp)
		joy_touch_pos = e.position
		joy_vec = ((e.position - joy_origin) / _btn_radius(JOY_BTN)).limit_length(1.0)
	elif btn_touch.has(e.index):
		# 开镜可滑动屏幕 / 探头可滑动屏幕:手指按住按钮不松开,滑动转视角
		var bid: String = btn_touch[e.index]
		if (bid == "ads" and ads_slide) or ((bid == "lean_left" or bid == "lean_right") and lean_slide):
			_look(e.relative * 2.4 * touch_sens_mul)
	elif e.index == look_touch:
		_look(e.relative * 2.4 * touch_sens_mul)
		look_last = e.position

# ================= 移动/摇晃/射击 =================
func _start_reload() -> void:
	if GUNS[gun_idx].get("knife", false):
		return
	if reloading <= 0.0 and ammo < int(GUNS[gun_idx].mag):
		reloading = reload_total
		_play_clip("reload")
		_play_reload_sounds()

func _physics_process(delta: float) -> void:
	time_alive += delta
	if bp_open:
		# 不暂停训练场渲染与掉落物动画;锁移动/开火/视角,光标归背包
		bp_reject_t = maxf(bp_reject_t - delta, 0.0)
		bp_toast_t = maxf(bp_toast_t - delta, 0.0)
		if bp_candidate != null and not bp_dragging and time_alive - bp_press_time > 0.45:
			bp_selected = bp_candidate  # 长按:详情卡已显示该物品
			bp_press_time = time_alive + 999.0
		_bp_update_dropped(delta)
		if bp_canvas:
			bp_canvas.queue_redraw()
		_poll_prev()
		return
	if menu_open or layout_edit:
		_poll_prev()
		return
	_bp_update_dropped(delta)
	_bp_update_nearby()
	if _action_just("pickup"):
		_bp_pickup_nearest()
	if _action_just("ground"):
		_bp_open_ground()
	if _action_just("gunsmith"):
		_bp_open_gunsmith()
	if bp_toast_t > 0.0:
		bp_toast_t = maxf(bp_toast_t - delta, 0.0)
	# 姿态切换
	if _action_just("crouch") or (touch_held.get("crouch", false) and not prev_state.get("_tc", false)):
		stance = 1 if stance != 1 else 0
	if _action_just("prone") or (touch_held.get("prone", false) and not prev_state.get("_tp", false)):
		stance = 2 if stance != 2 else 0
	prev_state["_tc"] = touch_held.get("crouch", false)
	prev_state["_tp"] = touch_held.get("prone", false)
	if _action_just("reload"):
		_start_reload()
	if _action_just("next_weapon"):
		_equip_gun(gun_idx + 1)
	if _action_just("knife"):
		_equip_gun(4 if gun_idx != 4 else 0)
	if _action_just("inspect") and reloading <= 0.0 and not GUNS[gun_idx].get("knife", false):
		_play_clip("inspect")

	var input_vec := Vector2.ZERO
	if _action_down("forward"):
		input_vec.y -= 1.0
	if _action_down("back"):
		input_vec.y += 1.0
	if _action_down("left"):
		input_vec.x -= 1.0
	if _action_down("right"):
		input_vec.x += 1.0
	input_vec += joy_vec
	if input_vec.length() > 1.0:
		input_vec = input_vec.normalized()

	# 疾跑判定看手指触摸位置:越过疾跑点(轮盘中心正上方 sprint_dist)就疾跑,没越过走路
	var joy_center := joy_origin if joy_follow else _btn_center(JOY_BTN, get_viewport().get_visible_rect().size)
	var joy_sprint := joy_touch >= 0 and joy_touch_pos.y <= _sprint_point(joy_center).y
	if not _action_down("fire"):
		sprint_suppress = false
	raise_t = maxf(raise_t - delta, 0.0)
	# 探头与疾跑互斥:探头优先,探头时不能疾跑,疾跑中按探头退出疾跑
	var leaning := _action_down("lean_left") or _action_down("lean_right")
	var want_sprint := (_action_down("sprint") or joy_sprint) and input_vec.y < -0.3 \
		and stance == 0 and not leaning and not _action_down("ads") and not touch_ads_toggle and not sprint_suppress
	# 疾跑中按开火:退出疾跑+抬枪延迟,延迟后才能打;开火按住期间抑制疾跑
	if want_sprint and _action_down("fire"):
		want_sprint = false
		sprint_suppress = true
		if is_sprinting:
			raise_t = 0.28
	is_sprinting = want_sprint
	joy_sprinting = joy_sprint and is_sprinting
	var sprinting := is_sprinting
	ads = (_action_down("ads") or touch_ads_toggle) and not sprinting and not GUNS[gun_idx].get("knife", false)
	ads_t = move_toward(ads_t, 1.0 if ads else 0.0, delta * 7.0)
	# 速度三档:疾跑 > 走路 > 开镜/开火移动
	var speed := 4.2
	if sprinting:
		speed = 7.6
	elif stance == 1:
		speed = 2.1
	elif stance == 2:
		speed = 1.25
	elif ads:
		speed = 2.3
	elif _action_down("fire"):
		speed = 3.0

	var basis_yaw := Basis(Vector3.UP, yaw)
	var dir := (basis_yaw * Vector3(input_vec.x, 0, input_vec.y))
	if dir.length() > 0.01:
		dir = dir.normalized() * minf(input_vec.length(), 1.0)
	var target_vel := dir * speed
	# 空中转向:空中控制接近地面(0.1.6 再加强),摇杆空中拉反向能明显反转,
	# 只保留极轻微惯性,不锁死起跳方向
	var accel := 14.0 if player.is_on_floor() else 1.5  # 空中真实惯性:可小幅修正,不能完全反向跳回
	player.velocity.x = move_toward(player.velocity.x, target_vel.x, accel * delta * speed)
	player.velocity.z = move_toward(player.velocity.z, target_vel.z, accel * delta * speed)

	if _action_just("jump"):
		jump_buffer = 0.18
	jump_buffer = maxf(jump_buffer - delta, 0.0)
	if player.is_on_floor():
		coyote = 0.12
		if not was_on_floor and fall_speed < -2.5:
			land_vel = clampf(fall_speed * 0.045, -0.55, 0.0)
			# 落地声:按地面材质用对应脚步样本加重播放,落速越大越响,蹲趴更轻
			var lmat := "iron" if player.global_position.x >= 0.0 else "cement"
			var lvol := clampf(-16.0 + (-fall_speed - 2.5) * 2.2, -16.0, -5.0)
			if stance != 0:
				lvol -= 6.0
			_play_recorded("step_%s_run1" % lmat, lvol, randf_range(0.82, 0.9))
		vel_y = -0.5
	else:
		coyote = maxf(coyote - delta, 0.0)
		vel_y -= 13.5 * delta
		fall_speed = vel_y
	if jump_buffer > 0.0 and coyote > 0.0:
		stance = 0  # 蹲/趴按跳:站起并起跳,不锁死
		vel_y = 4.9
		jump_buffer = 0.0
		coyote = 0.0
	was_on_floor = player.is_on_floor()
	player.velocity.y = vel_y
	player.move_and_slide()

	# 探头
	var lean_target := 0.0
	if _action_down("lean_left"):
		lean_target -= 1.0
	if _action_down("lean_right"):
		lean_target += 1.0
	lean = move_toward(lean, lean_target, delta * 6.0)
	# 陀螺仪(真机轴向待验证):横滚/偏航转视角
	if gyro_on:
		var g := Input.get_gyroscope()
		yaw -= g.y * gyro_sens * delta
		pitch = clampf(pitch - g.x * gyro_sens * delta, -1.45, 1.45)

	# 眼高
	var target_eye := 1.62 if stance == 0 else (1.05 if stance == 1 else 0.55)
	eye_h = lerpf(eye_h, target_eye, delta * 9.0)

	# ---- 真实视角摇晃 ----
	var h_speed := Vector2(player.velocity.x, player.velocity.z).length()
	var moving := h_speed > 0.4 and player.is_on_floor()
	bob_amt = lerpf(bob_amt, clampf(h_speed / 7.2, 0.0, 1.0) if moving else 0.0, delta * 6.0)
	if moving:
		bob_phase += delta * (5.2 + h_speed * 0.85)  # 步频随速度
	_update_footsteps(delta, moving, sprinting)
	var sw := sway_amount * lerpf(1.0, 0.25, ads_t)  # 开镜时摇晃收敛
	# 0.1.1:步伐起伏/左右摆更明显可感(疾跑 bob_amt 满格自然更强,开镜 sw 收敛)
	var bob_y := sin(bob_phase * 2.0) * 0.046 * bob_amt * sw
	var bob_x := cos(bob_phase) * 0.034 * bob_amt * sw
	var breathe := sin(time_alive * 1.6) * 0.0035 * sw
	# 落地沉降弹簧
	land_vel += (-land_dip * 90.0 - land_vel * 11.0) * delta
	land_dip += land_vel * delta
	var dip := clampf(land_dip, -0.16, 0.05) * sway_amount

	# 探头横移必须沿视角右方向:head 是 player 子节点且 player 不旋转,
	# 直接写 x 是世界轴,转身后探头会钻进墙里导致视野更少(0.1.6 修)
	var view_right := Vector3(cos(yaw), 0, -sin(yaw))
	# 往外探头:相机向探头一侧外移探出掩体(0.56m 超出身体半径),不是向内收
	head.position = view_right * (bob_x + lean * 0.56) + Vector3(0,
		eye_h - absf(lean) * 0.06 + bob_y + breathe + dip, 0)
	# 贴墙探头防相机钻进墙内(间歇性视野变少的另一条件):横移射线钳制在墙面外
	if absf(lean) > 0.05:
		var eye_from := player.global_position + Vector3(0, head.position.y, 0)
		var eye_to := player.global_position + head.position
		var q := PhysicsRayQueryParameters3D.create(eye_from, eye_to)
		q.exclude = [player.get_rid()]
		var hit := get_world_3d().direct_space_state.intersect_ray(q)
		if not hit.is_empty():
			var allowed := maxf(eye_from.distance_to(hit.position) - 0.06, 0.0)
			var horiz := Vector3(head.position.x, 0, head.position.z)
			if horiz.length() > allowed and horiz.length() > 0.001:
				horiz = horiz.normalized() * allowed
				head.position.x = horiz.x
				head.position.z = horiz.z
	recoil_cam = lerpf(recoil_cam, 0.0, delta * 4.5)
	recoil_cam_y = lerpf(recoil_cam_y, 0.0, delta * 4.5)
	head.rotation = Vector3(pitch + recoil_cam + sin(bob_phase * 2.0) * 0.008 * bob_amt * sw, yaw + recoil_cam_y,
		lean * -0.235 + cos(bob_phase) * 0.016 * bob_amt * sw)
	var mag_now := _current_mag()
	var optic_now: bool = mag_now >= 2.0
	var ads_fov_now := maxf(9.0, 52.0 / mag_now) if optic_now else float(GUNS[gun_idx].ads_fov)
	camera.fov = lerpf(fov_base, ads_fov_now, ads_t)
	# 腰射略大、开镜收到 ads_scale;避免缩到 0.6 导致手模成坨
	var hip_sc := 0.92 if GUNS[gun_idx].get("knife", false) else float(GUNS[gun_idx].get("hip_scale", 1.1))
	var ads_sc := float(GUNS[gun_idx].get("ads_scale", 0.88))
	gun_root.scale = Vector3.ONE * lerpf(hip_sc, ads_sc, ads_t)
	# 光学瞄具开镜藏枪身只留镜片,但双手/前臂保留在镜框下方可见
	gun_root.visible = true
	if gun_model:
		gun_model.visible = not (optic_now and ads_t > 0.55)
	if arms_root:
		arms_root.visible = true
	_update_scope(optic_now)

	# ---- 枪身惯性滞后 sway ----
	var sway_target := Vector2(
		clampf(-look_vel.x * 0.00035, -0.05, 0.05),
		clampf(look_vel.y * 0.00035, -0.04, 0.04)) * sway_amount * lerpf(1.0, 0.3, ads_t)
	sway_pos = sway_pos.lerp(sway_target, delta * 9.0)
	var rot_target := Vector2(
		clampf(look_vel.y * 0.0016, -0.09, 0.09),
		clampf(look_vel.x * 0.0016, -0.11, 0.11)) * sway_amount * lerpf(1.0, 0.3, ads_t)
	sway_rot = sway_rot.lerp(rot_target, delta * 8.0)
	look_vel = look_vel.lerp(Vector2.ZERO, delta * 10.0)
	recoil = lerpf(recoil, 0.0, delta * 6.0)
	bloom = maxf(bloom - delta * 0.035, 0.0)

	var cfg: Dictionary = GUNS[gun_idx]
	# 腰射:枪托分界往后全部裁出画面外,只露主枪身向前+手,前臂从下边缘伸入
	# 持刀单独 hip:整组靠下、略右,给刀身留出左前空间(对标暗区)
	var hip_pos: Vector3 = Vector3(0.10, -0.22, -0.42) if cfg.get("knife", false) else cfg.get("hip_pos", Vector3(0.18, -0.14, -0.70))
	var ads_pos: Vector3 = cfg.ads
	# 换瞄具后按 eye socket 高度差微调开镜枪位,分划保持居中
	var base_eye := 0.024 if str(cfg.id) in ["hk416", "vanguard"] else (0.026 if str(cfg.id) == "reaver" else 0.024)
	ads_pos.y -= float(_optic_row(_current_optic_id())[3]) - base_eye
	var gpos := hip_pos.lerp(ads_pos, ads_t)
	# 疾跑:标准 FPS 持枪——适度下沉、略收,枪口朝左前下方;不横置右半屏、也不整枪出屏
	sprint_t = move_toward(sprint_t, 1.0 if sprinting else 0.0, delta * 5.5)
	var st := sprint_t * sprint_t * (3.0 - 2.0 * sprint_t)
	var sprint_pos := Vector3(0.14, -0.38, -0.40) if cfg.get("knife", false) else Vector3(0.20, -0.33, -0.48)
	gpos = gpos.lerp(sprint_pos, st)
	gpos += Vector3(sway_pos.x + bob_x * 1.1, sway_pos.y + bob_y * 1.15 + breathe * 1.6 + recoil * 0.008, recoil * 0.032)
	gpos.y += sin(bob_phase * 2.0) * 0.028 * st * bob_amt
	gpos.x += cos(bob_phase) * 0.022 * st * bob_amt
	gun_root.position = gpos
	gun_root.rotation = Vector3(
		sway_rot.x + recoil * 0.07 - st * 0.42 + sin(bob_phase * 2.0) * 0.025 * bob_amt * sw,
		sway_rot.y + st * 0.55 + cos(bob_phase) * 0.025 * bob_amt * sw,
		sway_rot.y * 0.45 + st * 0.28 + cos(bob_phase) * 0.035 * bob_amt * sw)
	if switch_t > 0.0:
		switch_t = maxf(switch_t - delta, 0.0)
		var total := 0.42 if GUNS[gun_idx].get("knife", false) else 0.36
		var sp2 := clampf(1.0 - switch_t / total, 0.0, 1.0)
		var ease := 1.0 - pow(1.0 - sp2, 3.0)
		gun_root.position.y -= 0.34 * (1.0 - ease)
		gun_root.rotation.x -= 0.55 * (1.0 - ease)
		gun_root.rotation.z += 0.28 * (1.0 - ease)
		if GUNS[gun_idx].get("knife", false):
			gun_root.rotation.y += sin(sp2 * PI) * 1.4  # 甩刀花式
			gun_root.rotation.z += sin(sp2 * TAU) * 0.5
	if swing_t > 0.0:
		swing_t = maxf(swing_t - delta, 0.0)
		var sp := 1.0 - swing_t / swing_total
		var arc := sin(sp * PI)
		# 横斩为主:从右下扫向左前,再回中
		gun_root.position += Vector3(-0.22 * arc, 0.06 * arc - 0.08 * sp * sp, -0.12 * arc)
		gun_root.rotation += Vector3(-0.25 * arc, -0.95 * arc, 0.35 * arc)
	if reloading > 0.0:
		reloading -= delta
		if reloading <= 0.0:
			ammo = int(cfg.mag)
			_update_ammo_label()

	# ---- 开火 ----
	fire_cd -= delta
	if _action_just("fire"):
		burst_left = 3
	var fire_allowed := fire_mode == 0 or burst_left > 0
	if _action_down("fire") and fire_allowed and fire_cd <= 0.0 and reloading <= 0.0 and not sprinting and raise_t <= 0.0 and switch_t <= 0.12:
		if GUNS[gun_idx].get("knife", false):
			_swing_knife()
			burst_left = maxi(burst_left - 1, 0)
			fire_cd = swing_total
		elif ammo > 0:
			_shoot()
			burst_left = maxi(burst_left - 1, 0)
			if vibrate_on and OS.has_feature("android"):
				Input.vibrate_handheld(12)
			fire_cd = 60.0 / float(cfg.rpm)
		else:
			_play_sfx("dry", -10.0)
			_start_reload()
			fire_cd = 0.3
	flash_light.light_energy = lerpf(flash_light.light_energy, 0.0, delta * 45.0)
	if flash_t > 0.0:
		flash_t -= delta
		if flash_t <= 0.0:
			flash_quad.visible = false

	# 靶子倒下/立起
	for t in targets:
		if t.down_t > 0.0:
			t.down_t -= delta
			(t.pivot as Node3D).rotation.x = lerpf((t.pivot as Node3D).rotation.x, -1.35, delta * 10.0)
		else:
			(t.pivot as Node3D).rotation.x = lerpf((t.pivot as Node3D).rotation.x, 0.0, delta * 5.0)
	# A2B 枪动画 + 双臂定位(左手跟 support socket,换弹时随动画走)
	_update_gun_clip(delta)
	_update_arms_pose()
	hud.queue_redraw()
	_poll_prev()

func _spread_for(h_speed: float, on_floor: bool, ads_amount: float, bloom_amount: float) -> float:
	# 腰射散布(弧度):站立小/走路中/跳跃大;开镜收敛近乎精准;连发 bloom 叠加
	var base := 0.006
	if not on_floor:
		base = 0.055
	elif h_speed > 3.2:
		base = 0.030
	elif h_speed > 0.4:
		base = 0.020
	elif stance == 2:
		base = 0.003
	elif stance == 1:
		base = 0.0045
	base += bloom_amount
	return lerpf(base, 0.0012, ads_amount)

func _current_spread() -> float:
	var hs := Vector2(player.velocity.x, player.velocity.z).length() if player else 0.0
	return _spread_for(hs, player.is_on_floor() if player else true, ads_t, bloom)

func _shoot() -> void:
	ammo -= 1
	shots_fired += 1
	_update_ammo_label()
	var cfg: Dictionary = GUNS[gun_idx]
	recoil = minf(recoil + float(cfg.kick), 1.2)
	bloom = minf(bloom + 0.0045, 0.030)
	# 后坐力:上跳 + 随机横跳,开镜时减小
	var rk := float(cfg.kick) * lerpf(1.0, 0.6, ads_t)
	recoil_cam = minf(recoil_cam + 0.026 * rk, 0.16)
	recoil_cam_y = clampf(recoil_cam_y + randf_range(-1.0, 1.0) * 0.006 * rk, -0.05, 0.05)
	pitch = clampf(pitch + 0.004 * rk, -1.45, 1.45)  # 少量永久上抬,主要靠 recoil_cam 回正
	_play_clip("fire")
	flash_light.light_energy = 1.7
	flash_quad.visible = true
	flash_t = 0.045
	flash_quad.rotation.z = randf() * TAU
	var fs := randf_range(0.8, 1.25)
	flash_quad.scale = Vector3(fs, fs, 1.0)
	_play_shot_sound()
	var from := camera.global_position
	var spread := _current_spread()
	var ang := randf() * TAU
	var rad := spread * sqrt(randf())
	var dir := -camera.global_transform.basis.z
	dir = (dir + camera.global_transform.basis.x * cos(ang) * rad
		+ camera.global_transform.basis.y * sin(ang) * rad).normalized()
	var query := PhysicsRayQueryParameters3D.create(from, from + dir * 120.0)
	query.exclude = [player]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var end := from + dir * 60.0
	if not hit.is_empty():
		end = hit.position
		var collider: Object = hit.collider
		if collider.has_meta("target_pivot"):
			hits += 1
			for t in targets:
				if t.pivot == collider.get_meta("target_pivot"):
					t.down_t = 2.2
		_spawn_impact(end)
	_spawn_tracer(muzzle.global_position, end)

func _spawn_tracer(a: Vector3, b: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	var len := a.distance_to(b)
	bm.size = Vector3(0.008, 0.008, len)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1.0, 0.85, 0.45, 0.75)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.material = m
	mi.mesh = bm
	add_child(mi)
	mi.global_position = (a + b) * 0.5
	mi.look_at(b, Vector3.UP)
	var tw := create_tween()
	tw.tween_property(m, "albedo_color:a", 0.0, 0.09)
	tw.tween_callback(mi.queue_free)

func _spawn_impact(p: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.035
	sm.height = 0.07
	sm.material = _mat(Color(0.85, 0.8, 0.6))
	mi.mesh = sm
	mi.position = p
	add_child(mi)
	var tw := create_tween()
	tw.tween_property(mi, "scale", Vector3.ONE * 2.4, 0.14)
	tw.parallel().tween_property(mi, "transparency", 1.0, 0.14)
	tw.tween_callback(mi.queue_free)

# 音效:CC0 包直链下载失败(SFXMint 返回 JSON 错误,GameSFX 无直链),
# 改程序合成三档差异化枪声+换弹三段机械声+空仓+弹壳,无第三方素材。
var _audio_cache := {}
func _synth_stream(key: String) -> AudioStreamWAV:
	if _audio_cache.has(key):
		return _audio_cache[key]
	var rate := 22050
	var dur := 0.35
	match key:
		"scar": dur = 0.34
		"aug": dur = 0.24
		"ak": dur = 0.40
		"mag_out", "mag_in", "bolt", "dry", "casing": dur = 0.22
		"knife": dur = 0.38
	var frames := int(rate * dur)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var lp := 0.0
	for i in frames:
		var t := float(i) / rate
		var v := 0.0
		match key:
			"scar":  # 厚重:低频轰鸣+慢衰减
				var env := exp(-t * 16.0)
				lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.22)
				v = (lp * 0.95 + sin(t * 82.0 * TAU) * exp(-t * 22.0) * 0.8
					+ sin(t * 165.0 * TAU) * exp(-t * 30.0) * 0.35) * env
			"aug":  # 清脆:高频爆裂+快衰减
				var env2 := exp(-t * 34.0)
				lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.75)
				v = (lp * 0.8 + sin(t * 340.0 * TAU) * exp(-t * 55.0) * 0.3) * env2
			"ak":  # 粗哑:中频撕裂+机械撞击尾巴
				var env3 := exp(-t * 20.0)
				lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.45)
				var clack := sin(t * 1250.0 * TAU) * exp(-absf(t - 0.07) * 180.0) * 0.35
				v = (lp * 0.9 + sin(t * 118.0 * TAU) * exp(-t * 26.0) * 0.55) * env3 + clack
			"mag_out":
				v = (sin(t * 620.0 * TAU) * exp(-t * 70.0) * 0.5
					+ rng.randf_range(-1.0, 1.0) * exp(-absf(t - 0.05) * 120.0) * 0.35)
			"mag_in":
				v = (sin(t * 210.0 * TAU) * exp(-t * 45.0) * 0.7
					+ rng.randf_range(-1.0, 1.0) * exp(-t * 90.0) * 0.4)
			"bolt":
				var e1 := exp(-absf(t - 0.02) * 160.0)
				var e2 := exp(-absf(t - 0.13) * 160.0)
				v = (sin(t * 980.0 * TAU) * (e1 + e2) * 0.45
					+ rng.randf_range(-1.0, 1.0) * (e1 + e2) * 0.3)
			"dry":
				v = sin(t * 1500.0 * TAU) * exp(-t * 120.0) * 0.4
			"knife":  # 挥刀风声:带通噪声扫频,中段最响
				var kenv := sin(clampf(t / 0.38, 0.0, 1.0) * PI)
				lp = lerpf(lp, rng.randf_range(-1.0, 1.0), lerpf(0.08, 0.55, t / 0.38))
				v = lp * kenv * kenv * 0.9
			"casing":
				v = sin(t * 3400.0 * TAU) * exp(-t * 55.0) * 0.22 \
					+ sin(t * 5100.0 * TAU) * exp(-t * 80.0) * 0.12
		var smp := int(clampf(v, -1.0, 1.0) * 32767.0 * 0.85)
		data.encode_s16(i * 2, smp)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = data
	_audio_cache[key] = stream
	return stream

func _play_sfx(key: String, vol_db := -6.0, pitch := 1.0) -> void:
	var p := AudioStreamPlayer.new()
	p.max_polyphony = 8
	p.stream = _synth_stream(key)
	p.volume_db = vol_db + linear_to_db(maxf(master_volume, 0.001))
	p.pitch_scale = pitch * randf_range(0.97, 1.03)
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

# 0.1.5:用户提供的录制音效(原文件实为带画面的录屏,已抽音频剪辑归一化)。
# AK录音枪声/换弹三段(74U 使用) + 水泥地走路/跑步 + 铁板走路/跑步 + 环境;SCAR/AUG 无录制音,保留合成音。
const RECORDED := {
	"ak_shot": "res://assets/audio/ak_shot.ogg",
	"ak_reload_out": "res://assets/audio/ak_reload_out.ogg",
	"ak_reload_in": "res://assets/audio/ak_reload_in.ogg",
	"ak_reload_bolt": "res://assets/audio/ak_reload_bolt.ogg",
	"step_iron_run1": "res://assets/audio/step_iron_run1.ogg",
	"step_iron_run2": "res://assets/audio/step_iron_run2.ogg",
	"step_iron_run3": "res://assets/audio/step_iron_run3.ogg",
	"step_iron_run4": "res://assets/audio/step_iron_run4.ogg",
	"step_iron_run5": "res://assets/audio/step_iron_run5.ogg",
	"step_iron_run6": "res://assets/audio/step_iron_run6.ogg",
	"step_iron_run7": "res://assets/audio/step_iron_run7.ogg",
	"step_iron_run8": "res://assets/audio/step_iron_run8.ogg",
	"step_cement_run1": "res://assets/audio/step_cement_run1.ogg",
	"step_cement_run2": "res://assets/audio/step_cement_run2.ogg",
	"step_cement_run3": "res://assets/audio/step_cement_run3.ogg",
	"step_cement_run4": "res://assets/audio/step_cement_run4.ogg",
	"step_cement_run5": "res://assets/audio/step_cement_run5.ogg",
	"step_cement_run6": "res://assets/audio/step_cement_run6.ogg",
	"step_cement_run7": "res://assets/audio/step_cement_run7.ogg",
	"step_cement_run8": "res://assets/audio/step_cement_run8.ogg",
	"step_iron_walk1": "res://assets/audio/step_iron_walk1.ogg",
	"step_iron_walk2": "res://assets/audio/step_iron_walk2.ogg",
	"step_iron_walk3": "res://assets/audio/step_iron_walk3.ogg",
	"step_iron_walk4": "res://assets/audio/step_iron_walk4.ogg",
	"step_iron_walk5": "res://assets/audio/step_iron_walk5.ogg",
	"step_iron_walk6": "res://assets/audio/step_iron_walk6.ogg",
	"step_iron_walk7": "res://assets/audio/step_iron_walk7.ogg",
	"step_cement_walk1": "res://assets/audio/step_cement_walk1.ogg",
	"step_cement_walk2": "res://assets/audio/step_cement_walk2.ogg",
	"step_cement_walk3": "res://assets/audio/step_cement_walk3.ogg",
	"step_cement_walk4": "res://assets/audio/step_cement_walk4.ogg",
	"step_cement_walk5": "res://assets/audio/step_cement_walk5.ogg",
	"step_cement_walk6": "res://assets/audio/step_cement_walk6.ogg",
	"step_cement_walk7": "res://assets/audio/step_cement_walk7.ogg",
	"ambient": "res://assets/audio/ambient.ogg",
}
var _recorded_cache := {}
func _recorded_stream(key: String) -> AudioStream:
	if not _recorded_cache.has(key):
		_recorded_cache[key] = load(RECORDED[key])
	return _recorded_cache[key]

func _play_recorded(key: String, vol_db := -6.0, pitch := 1.0) -> void:
	var p := AudioStreamPlayer.new()
	p.max_polyphony = 8
	p.stream = _recorded_stream(key)
	p.volume_db = vol_db + linear_to_db(maxf(master_volume, 0.001))
	p.pitch_scale = pitch
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func _apply_volume() -> void:
	if ambient_player:
		ambient_player.volume_db = -30.0 + linear_to_db(maxf(master_volume, 0.001))

func _start_ambient() -> void:
	# 环境底噪循环:低音量垫底,不抢枪声
	ambient_player = AudioStreamPlayer.new()
	var st: AudioStreamOggVorbis = _recorded_stream("ambient").duplicate()
	st.loop = true
	ambient_player.stream = st
	_apply_volume()
	add_child(ambient_player)
	ambient_player.play()

func _play_shot_sound() -> void:
	# 一枪一声:专用播放器,新一发先停上一发尾巴,连发按射速逐发清晰不糊
	# HK416/SCAR-H 用 A2B 自带枪声(每把3种变化随机),AK-47 用 LK 的 AK 录音
	if shot_player == null:
		shot_player = AudioStreamPlayer.new()
		shot_player.max_polyphony = 4
		add_child(shot_player)
	shot_player.stop()
	if gun_idx == 3:
		shot_player.stream = _recorded_stream("ak_shot")
		shot_player.volume_db = -4.0 + linear_to_db(maxf(master_volume, 0.001))
		shot_player.pitch_scale = randf_range(0.98, 1.02)
	else:
		var gid: String = GUNS[gun_idx].id
		shot_player.stream = load("res://assets/audio/a2b/shot_%s_%d.ogg" % [gid, randi() % 3 + 1])
		shot_player.volume_db = -5.0 + linear_to_db(maxf(master_volume, 0.001))
		shot_player.pitch_scale = randf_range(0.97, 1.03)
	shot_player.play()
	var tw := create_tween()
	tw.tween_interval(0.28)
	tw.tween_callback(func() -> void: _play_sfx("casing", -16.0))

func _play_reload_sounds() -> void:
	# 换弹声对齐 A2B reload 动画事件:MagOut/MagIn/BoltLock
	# AK-47 用 LK 录制三段,其余合成三段
	reload_gen += 1
	var gen := reload_gen
	var is_ak := gun_idx == 3
	var times: Array = [[0.74, 1.52, 1.9], [0.74, 1.52, 1.9], [0.46, 1.28, 1.88], [0.5, 1.36, 1.96]][gun_idx]
	var stages := [
		[times[0], "ak_reload_out", "mag_out"],
		[times[1], "ak_reload_in", "mag_in"],
		[times[2], "ak_reload_bolt", "bolt"],
	]
	for stg in stages:
		var delay: float = stg[0]
		var rec_key: String = stg[1]
		var synth_key: String = stg[2]
		var tw := create_tween()
		tw.tween_interval(delay)
		tw.tween_callback(func() -> void:
			if gen != reload_gen:
				return
			if is_ak:
				_play_recorded(rec_key, -5.0)
			else:
				_play_sfx(synth_key, -8.0))

func _update_footsteps(delta: float, moving: bool, sprinting: bool) -> void:
	# 脚步声按地面材质:x<0 水泥地、x>=0 铁板;走路/疾跑对应走/跑声,停下即停
	if not moving:
		step_acc = 0.0
		return
	var interval := 0.30 if sprinting else (0.46 if stance == 0 else 0.58)
	step_acc += delta
	if step_acc >= interval:
		step_acc = 0.0
		var vol := -13.0 if sprinting else (-17.0 if stance == 0 else -23.0)
		var mat := "iron" if player.global_position.x >= 0.0 else "cement"
		var kind := "run" if sprinting else "walk"
		var cnt := 8 if kind == "run" else 7
		var pick := randi() % cnt + 1
		if pick == step_idx:
			pick = pick % cnt + 1
		step_idx = pick
		_play_recorded("step_%s_%s%d" % [mat, kind, pick], vol,
			randf_range(0.92, 1.08))

# ================= 截图 / 模拟三指测试(桌面验证用) =================

# ================= 背包(GLoot v2.4.13 MIT, Peter Kish;addons/gloot 原样集成) =================
# 占格/旋转/堆叠/转移/序列化全部走 GLoot InventoryGridStacked,本层只做图标 UI 与输入。
# 搜索/改枪未做(LK 2026-12-29 暂缓搜索);配件先收藏,slot_type 元数据预留给改枪阶段。
const BPInvScript := preload("res://addons/gloot/core/inventory_grid_stacked.gd")
const BPProtosetScript := preload("res://addons/gloot/core/item_protoset.gd")
const BP_COLS := 6
const BP_ROWS := 7
const BP_QUALITY_NAMES := ["白", "绿", "蓝", "紫", "金", "红"]
const BP_QUALITY_COLORS := [Color(0.82, 0.84, 0.86), Color(0.35, 0.9, 0.45), Color(0.3, 0.6, 1.0),
	Color(0.72, 0.42, 1.0), Color(1.0, 0.78, 0.18), Color(1.0, 0.3, 0.28)]
const BP_SLOT_NAMES := {"ammo": "弹药", "magazine": "弹匣", "medical": "医疗", "optic": "瞄具",
	"grip": "握把", "muzzle": "枪口", "armor": "护甲", "loot": "变卖物"}

var bp_inv = null                 # InventoryGridStacked(GLoot)
var bp_open := false
var bp_canvas: Control
var bp_selected = null            # InventoryItem
var bp_candidate = null           # 按下待拖的物品
var bp_dragging := false
var bp_drag_pos := Vector2.ZERO
var bp_press_pos := Vector2.ZERO
var bp_press_time := 0.0
var bp_grab_off := Vector2.ZERO
var bp_drag_rotated := false
var bp_reject_rect := Rect2i()
var bp_reject_t := 0.0
var bp_toast := ""
var bp_toast_t := 0.0
var bp_saved_raw := ""            # user://movesim.cfg [backpack] data(GLoot serialize JSON)
var bp_dropped_raw := ""
var bp_loading := false
var bp_dropped: Array = []        # {item, node, arm_at}
var bp_drop_holder: Node3D
var bp_recapture_pending := false # 关背包后第一次真实鼠标点击只重新捕获,不开火
var bp_pickup_warn_t := 0.0

func _bp_prototypes() -> Array:
	# width/height/stack_size/max_stack_size 是 GLoot 原型字段;quality/slot_type/value/icon/desc 为本游戏元数据
	return [
		{"id": "ammo_556", "name": "5.56弹药", "width": 1, "height": 1, "max_stack_size": 120, "quality": 1, "slot_type": "ammo", "value": 12, "icon": "ammo", "desc": "5.56×45mm 步枪弹\n可堆叠"},
		{"id": "ammo_762", "name": "7.62弹药", "width": 1, "height": 1, "max_stack_size": 120, "quality": 1, "slot_type": "ammo", "value": 15, "icon": "ammo", "desc": "7.62×39mm 步枪弹\n可堆叠"},
		{"id": "mag_556", "name": "5.56弹匣", "width": 1, "height": 2, "max_stack_size": 1, "quality": 2, "slot_type": "magazine", "value": 850, "icon": "mag", "desc": "30发快速弹匣"},
		{"id": "bandage", "name": "绷带", "width": 1, "height": 1, "max_stack_size": 5, "quality": 0, "slot_type": "medical", "value": 120, "icon": "bandage", "desc": "处理轻伤\n可堆叠"},
		{"id": "medkit", "name": "急救包", "width": 2, "height": 2, "max_stack_size": 1, "quality": 3, "slot_type": "medical", "value": 4200, "icon": "medkit", "desc": "野战急救包\n回复大量生命"},
		{"id": "painkiller", "name": "止痛药", "width": 1, "height": 1, "max_stack_size": 4, "quality": 1, "slot_type": "medical", "value": 360, "icon": "pills", "desc": "暂时压制疼痛\n可堆叠"},
		{"id": "att_reddot", "name": "红点瞄具", "width": 1, "height": 1, "max_stack_size": 1, "quality": 2, "slot_type": "optic", "value": 2600, "icon": "reddot", "desc": "配件:先收藏\n改枪阶段可装"},
		{"id": "att_scope4x", "name": "四倍镜", "width": 2, "height": 1, "max_stack_size": 1, "quality": 3, "slot_type": "optic", "value": 6800, "icon": "scope", "desc": "配件:先收藏\n改枪阶段可装"},
		{"id": "att_grip", "name": "垂直握把", "width": 1, "height": 1, "max_stack_size": 1, "quality": 1, "slot_type": "grip", "value": 900, "icon": "grip", "desc": "配件:先收藏\n改枪阶段可装"},
		{"id": "att_suppressor", "name": "消音器", "width": 1, "height": 2, "max_stack_size": 1, "quality": 3, "slot_type": "muzzle", "value": 5400, "icon": "suppressor", "desc": "配件:先收藏\n改枪阶段可装"},
		{"id": "vest", "name": "战术背心", "width": 2, "height": 3, "max_stack_size": 1, "quality": 3, "slot_type": "armor", "value": 7600, "icon": "vest", "desc": "带插板的战术背心"},
		{"id": "gold_watch", "name": "金表", "width": 1, "height": 1, "max_stack_size": 1, "quality": 4, "slot_type": "loot", "value": 18000, "icon": "watch", "desc": "变卖物\n金光闪闪"},
		{"id": "secret_file", "name": "机密文件", "width": 1, "height": 2, "max_stack_size": 1, "quality": 5, "slot_type": "loot", "value": 65000, "icon": "file", "desc": "变卖物\n绝密,勿拆封"},
		{"id": "gpu", "name": "显卡", "width": 2, "height": 2, "max_stack_size": 1, "quality": 4, "slot_type": "loot", "value": 42000, "icon": "gpu", "desc": "变卖物\n高端显卡"},
		{"id": "ruby", "name": "红宝石", "width": 1, "height": 1, "max_stack_size": 1, "quality": 4, "slot_type": "loot", "value": 24000, "icon": "ruby", "desc": "变卖物\n成色极佳"},
	]

func _bp_init() -> void:
	bp_loading = true
	bp_inv = BPInvScript.new()
	bp_inv.name = "Backpack"
	add_child(bp_inv)
	var ps = BPProtosetScript.new()
	ps.json_data = JSON.stringify(_bp_prototypes())
	bp_inv.item_protoset = ps
	bp_inv.size = Vector2i(BP_COLS, BP_ROWS)
	var restored := false
	if bp_saved_raw != "":
		var parsed = JSON.parse_string(bp_saved_raw)
		if parsed is Dictionary and bp_inv.deserialize(parsed):
			restored = bp_inv.size == Vector2i(BP_COLS, BP_ROWS)
	if not restored:
		_bp_reset_initial()
	bp_drop_holder = Node3D.new()
	bp_drop_holder.name = "DroppedItems"
	add_child(bp_drop_holder)
	_bp_load_dropped()
	bp_loading = false
	bp_inv.contents_changed.connect(_bp_on_contents_changed)
	# UI 层:全屏 Control 永远 MOUSE_FILTER_IGNORE,关闭时 visible=false,绝不吞触摸(老坑审计)
	var layer := CanvasLayer.new()
	layer.layer = 4
	add_child(layer)
	bp_canvas = Control.new()
	bp_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	bp_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bp_canvas.visible = false
	bp_canvas.draw.connect(_bp_draw)
	layer.add_child(bp_canvas)
	if not restored:
		_save_config()

func _bp_reset_initial() -> void:
	# 初始物品一批(显式坐标,底部留空方便拖拽整理);两堆 5.56 可拖到一起合并
	var was_loading := bp_loading
	bp_loading = true
	bp_inv.clear()
	bp_selected = null
	var seed_items := [
		["vest", Vector2i(0, 0), 1], ["medkit", Vector2i(2, 0), 1], ["gpu", Vector2i(4, 0), 1],
		["att_scope4x", Vector2i(2, 2), 1], ["att_suppressor", Vector2i(4, 2), 1], ["secret_file", Vector2i(5, 2), 1],
		["mag_556", Vector2i(0, 3), 1], ["att_reddot", Vector2i(1, 3), 1], ["att_grip", Vector2i(2, 3), 1],
		["gold_watch", Vector2i(3, 3), 1],
		["ruby", Vector2i(1, 4), 1], ["bandage", Vector2i(2, 4), 3], ["painkiller", Vector2i(3, 4), 2],
		["ammo_762", Vector2i(4, 4), 45], ["ammo_556", Vector2i(5, 4), 40],
		["ammo_556", Vector2i(0, 5), 25], ["mag_556", Vector2i(1, 5), 1],
	]
	for row in seed_items:
		var item = bp_inv.create_and_add_item_at(row[0], row[1])
		if item != null and int(row[2]) > 1:
			BPInvScript.set_item_stack_size(item, int(row[2]))
	bp_loading = was_loading

func _bp_on_contents_changed() -> void:
	if bp_canvas and is_instance_valid(bp_canvas):
		bp_canvas.queue_redraw()
	if not bp_loading:
		_save_config()

func _bp_item_name(item) -> String:
	return str(item.get_property("name", item.prototype_id))

func _bp_quality(item) -> int:
	return clampi(int(item.get_property("quality", 0)), 0, 5)

func _bp_stack(item) -> int:
	return BPInvScript.get_item_stack_size(item)

func _bp_preview_size(item, rotated: bool) -> Vector2i:
	var w := int(item.get_property("width", 1))
	var h := int(item.get_property("height", 1))
	return Vector2i(h, w) if rotated else Vector2i(w, h)

func _bp_open(open: bool) -> void:
	if open and menu_open:
		return
	if not open:
		bp_ground_open = false
		bp_gunsmith_open = false
	bp_open = open
	if bp_canvas:
		bp_canvas.visible = open
		bp_canvas.queue_redraw()
	bp_candidate = null
	bp_dragging = false
	keys_down.clear()
	mouse_down.clear()
	touch_held.clear()
	btn_touch.clear()
	joy_touch = -1
	look_touch = -1
	joy_vec = Vector2.ZERO
	if open:
		bp_recapture_pending = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE  # 打开释放捕获,光标可用
	else:
		# 关闭后先显示光标,点一下画面重新捕获(该次点击只捕获不开火,见 _input)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		bp_recapture_pending = true
		_save_config()
	if hud:
		hud.queue_redraw()

func _bp_geom(vp: Vector2) -> Dictionary:
	var cell := clampf(minf((vp.y - 140.0) / float(BP_ROWS), (vp.x - 380.0) / float(BP_COLS)), 42.0, 76.0)
	var grid := Vector2(cell * BP_COLS, cell * BP_ROWS)
	var panel := Rect2(Vector2.ZERO, Vector2(grid.x + 256.0, grid.y + 96.0))
	panel.position = (vp - panel.size) * 0.5
	var origin := panel.position + Vector2(24, 64)
	var side_x := origin.x + grid.x + 20.0
	var side_w := panel.size.x - grid.x - 68.0
	return {"cell": cell, "grid": grid, "panel": panel, "origin": origin,
		"close": Rect2(panel.position + Vector2(panel.size.x - 58, 10), Vector2(46, 46)),
		"rotate": Rect2(Vector2(side_x, origin.y), Vector2(side_w, 54)),
		"sort": Rect2(Vector2(side_x, origin.y + 64), Vector2(side_w, 54)),
		"drop": Rect2(Vector2(side_x, origin.y + 128), Vector2(side_w, 54)),
		"detail": Rect2(Vector2(side_x, origin.y + 196), Vector2(side_w, grid.y - 196.0))}

func _bp_cell_at(pos: Vector2, g: Dictionary) -> Vector2i:
	var rel: Vector2 = pos - g.origin
	return Vector2i(floori(rel.x / g.cell), floori(rel.y / g.cell))

func _bp_item_px_rect(item, g: Dictionary) -> Rect2:
	var r: Rect2i = bp_inv.get_item_rect(item)
	return Rect2(g.origin + Vector2(r.position) * g.cell, Vector2(r.size) * g.cell)

func _bp_drag_target_cell(g: Dictionary) -> Vector2i:
	var sz := _bp_preview_size(bp_candidate, bp_drag_rotated)
	var off := Vector2(minf(bp_grab_off.x, sz.x * g.cell - 6.0), minf(bp_grab_off.y, sz.y * g.cell - 6.0))
	var rel: Vector2 = bp_drag_pos - off - g.origin + Vector2(0.6, 0.6)  # 微小 epsilon 防整格边界浮点落到上一格
	return Vector2i(floori(rel.x / g.cell), floori(rel.y / g.cell))

func _bp_mergable_under(item, rect: Rect2i):
	for other in bp_inv.get_items_under(rect):
		if other != item and other.prototype_id == item.prototype_id \
				and BPInvScript.get_item_max_stack_size(other) > 1 \
				and _bp_stack(other) < BPInvScript.get_item_max_stack_size(other):
			return other
	return null

func _bp_drop_valid(item, target: Vector2i, rotated: bool) -> bool:
	var rect := Rect2i(target, _bp_preview_size(item, rotated))
	if _bp_mergable_under(item, rect) != null:
		return true
	return bp_inv.rect_free(rect, item)

func _bp_try_move(item, target: Vector2i, rotated: bool) -> bool:
	# 放置判定全走 GLoot:堆叠合并 join_autosplit / rect_free / move_item_to
	if item == null or not is_instance_valid(item) or not bp_inv.has_item(item):
		return false
	var rect := Rect2i(target, _bp_preview_size(item, rotated))
	var dst = _bp_mergable_under(item, rect)
	if dst != null:
		bp_selected = dst
		var ok: bool = BPInvScript.join_autosplit(dst, item)
		if ok:
			_save_config()
			bp_canvas.queue_redraw()
		return ok
	if not bp_inv.rect_free(rect, item):
		return false
	var was_rotated: bool = bp_inv.is_item_rotated(item)
	if rotated != was_rotated:
		# 先翻旋转标记再由 GLoot move_item_to 校验落点;失败回滚标记
		if rotated:
			item.set_property("rotated", true)
		else:
			item.clear_property("rotated")
	if not bp_inv.move_item_to(item, target):
		if rotated != was_rotated:
			if was_rotated:
				item.set_property("rotated", true)
			else:
				item.clear_property("rotated")
		return false
	bp_selected = item
	_save_config()
	bp_canvas.queue_redraw()
	return true

func _bp_rotate_action() -> void:
	if bp_dragging and bp_candidate != null:
		bp_drag_rotated = not bp_drag_rotated
		bp_canvas.queue_redraw()
		return
	if bp_selected != null and is_instance_valid(bp_selected) and bp_inv.has_item(bp_selected):
		if bp_inv.rotate_item(bp_selected):  # GLoot 原生旋转判定
			_save_config()
		else:
			bp_reject_rect = bp_inv.get_item_rect(bp_selected)
			bp_reject_t = 0.45
			_bp_show_toast("这里转不开")
		bp_canvas.queue_redraw()

func _bp_show_toast(text: String) -> void:
	bp_toast = text
	bp_toast_t = 2.2
	if bp_canvas:
		bp_canvas.queue_redraw()

func _bp_pointer_down(pos: Vector2, right := false) -> void:
	if bp_ground_open:
		_bp_ground_pointer(pos)
		return
	if bp_gunsmith_open:
		_bp_gunsmith_pointer(pos)
		return
	var vp := get_viewport().get_visible_rect().size
	var g := _bp_geom(vp)
	if (g.close as Rect2).has_point(pos):
		_bp_open(false)
		return
	if (g.rotate as Rect2).has_point(pos):
		_bp_rotate_action()
		return
	if (g.sort as Rect2).has_point(pos):
		if bp_inv.sort():
			_save_config()
			_bp_show_toast("已整理")
		else:
			_bp_show_toast("整理失败")
		bp_canvas.queue_redraw()
		return
	if (g.drop as Rect2).has_point(pos):
		if bp_selected != null and is_instance_valid(bp_selected) and bp_inv.has_item(bp_selected):
			_bp_drop_item(bp_selected)
		return
	var cell := _bp_cell_at(pos, g)
	if cell.x >= 0 and cell.y >= 0 and cell.x < BP_COLS and cell.y < BP_ROWS:
		var item = bp_inv.get_item_at(cell)
		if item != null:
			bp_selected = item
			if not right:
				bp_candidate = item
				bp_press_pos = pos
				bp_drag_pos = pos
				bp_press_time = time_alive
				bp_dragging = false
				bp_drag_rotated = bp_inv.is_item_rotated(item)
				bp_grab_off = pos - _bp_item_px_rect(item, g).position
		else:
			bp_selected = null
		bp_canvas.queue_redraw()
		return
	if not (g.panel as Rect2).has_point(pos):
		_bp_open(false)  # 点面板外关闭

func _bp_pointer_move(pos: Vector2) -> void:
	if shot_mode != "":
		return  # 截图模式不被桌面鼠标移动干扰拖拽摆拍
	if bp_candidate == null:
		return
	bp_drag_pos = pos
	if not bp_dragging and pos.distance_to(bp_press_pos) > 12.0:
		bp_dragging = true
	if bp_dragging:
		bp_canvas.queue_redraw()

func _bp_pointer_up(pos: Vector2) -> void:
	if bp_candidate == null:
		return
	var item = bp_candidate
	var was_dragging := bp_dragging
	bp_candidate = null
	bp_dragging = false
	if was_dragging and is_instance_valid(item) and bp_inv.has_item(item):
		var vp := get_viewport().get_visible_rect().size
		var g := _bp_geom(vp)
		bp_drag_pos = pos
		if (g.drop as Rect2).has_point(pos) or not (g.panel as Rect2).has_point(pos):
			_bp_drop_item(item)
		else:
			# 用候选物品算落点(临时恢复引用供 _bp_drag_target_cell 使用)
			bp_candidate = item
			var target := _bp_drag_target_cell(g)
			bp_candidate = null
			if not _bp_try_move(item, target, bp_drag_rotated):
				bp_reject_rect = Rect2i(target, _bp_preview_size(item, bp_drag_rotated))
				bp_reject_t = 0.5
				_bp_show_toast("放不下")
	bp_canvas.queue_redraw()

# ---- 丢弃到脚边 / 地面可见 / 再拾取 ----
func _bp_drop_item(item) -> void:
	if item == null or not is_instance_valid(item) or not bp_inv.has_item(item):
		return
	var item_name := _bp_item_name(item)
	bp_inv.remove_item(item)
	if bp_selected == item:
		bp_selected = null
	var fwd := Vector3(-sin(yaw), 0, -cos(yaw))
	var pos := player.global_position + fwd * 1.35
	pos.y = 0.0
	_bp_spawn_dropped(item, pos)
	_bp_show_toast("已丢弃 %s(靠近按拾取)" % item_name)
	_save_config()
	bp_canvas.queue_redraw()

func _bp_spawn_dropped(item, pos: Vector3) -> void:
	if item.get_parent():
		item.get_parent().remove_child(item)
	bp_drop_holder.add_child(item)  # 挂在 holder 下保活,inventory 引用由 GLoot 清除
	var node := Node3D.new()
	node.position = pos + Vector3(0, 0.22, 0)
	var sz := _bp_preview_size(item, bp_inv.is_item_rotated(item))
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.16 + 0.13 * sz.x, 0.2, 0.16 + 0.13 * sz.y)
	var qc: Color = BP_QUALITY_COLORS[_bp_quality(item)]
	bm.material = _mat(qc.darkened(0.35), 0.55, 0.1)
	mi.mesh = bm
	node.add_child(mi)
	var lb := Label3D.new()
	lb.text = _bp_item_name(item) + (" ×%d" % _bp_stack(item) if _bp_stack(item) > 1 else "")
	lb.font = font
	lb.font_size = 64
	lb.pixel_size = 0.0035
	lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lb.modulate = Color(1, 1, 1, 0.95)
	lb.outline_size = 10
	lb.outline_modulate = Color(0, 0, 0, 0.8)
	lb.position = Vector3(0, 0.42, 0)
	node.add_child(lb)
	bp_drop_holder.add_child(node)
	bp_dropped.append({"item": item, "node": node, "arm_at": time_alive + 0.8})

func _bp_nearby_entries(max_d := 3.0) -> Array:
	var out: Array = []
	for entry in bp_dropped:
		if not is_instance_valid(entry.item) or not is_instance_valid(entry.node):
			continue
		var d := Vector2(player.global_position.x - entry.node.global_position.x,
			player.global_position.z - entry.node.global_position.z).length()
		if d <= max_d:
			out.append({"entry": entry, "d": d})
	out.sort_custom(func(a, b): return a.d < b.d)
	var res: Array = []
	for o in out:
		res.append(o.entry)
	return res

func _bp_update_nearby() -> void:
	var near := _bp_nearby_entries(2.4)
	var first: Dictionary = near[0] if not near.is_empty() else {}
	if first != bp_near:
		bp_near = first
		if hud:
			hud.queue_redraw()

func _bp_pickup_centers(vp: Vector2) -> Array:
	return [Vector2(vp.x - 375, vp.y * 0.46), Vector2(vp.x - 255, vp.y * 0.46)]

func _bp_pickup_nearest() -> void:
	var near := _bp_nearby_entries(2.4)
	if near.is_empty():
		return
	_bp_pickup_entry(near[0])
	_bp_update_nearby()
	if hud:
		hud.queue_redraw()

func _bp_pickup_entry(entry: Dictionary) -> bool:
	var item = entry.item
	var node: Node3D = entry.node
	if not is_instance_valid(item) or not is_instance_valid(node):
		bp_dropped.erase(entry)
		return false
	var picked := false
	var dst = null
	for other in bp_inv.get_items():
		if other.prototype_id == item.prototype_id \
				and BPInvScript.get_item_max_stack_size(other) > 1 \
				and _bp_stack(other) < BPInvScript.get_item_max_stack_size(other):
			dst = other
			break
	if dst != null and BPInvScript.join_autosplit(dst, item):
		picked = not is_instance_valid(item) or _bp_stack(item) <= 0
		if not picked and is_instance_valid(item):
			var free_place: Dictionary = bp_inv.find_free_place(item)
			if free_place.success:
				picked = bp_inv.add_item_at(item, free_place.position)
	else:
		var free_place2: Dictionary = bp_inv.find_free_place(item)
		if free_place2.success:
			picked = bp_inv.add_item_at(item, free_place2.position)
	if picked:
		bp_dropped.erase(entry)
		node.queue_free()
		_bp_show_toast("拾取 %s" % _bp_item_name(dst if dst != null else item))
		_save_config()
	else:
		_bp_show_toast("背包放不下:%s" % _bp_item_name(item))
	return picked

func _bp_open_ground() -> void:
	if _bp_nearby_entries(3.0).is_empty():
		return
	bp_ground_open = true
	bp_gunsmith_open = false
	_bp_open(true)

func _bp_open_gunsmith() -> void:
	if GUNS[gun_idx].get("knife", false):
		_bp_show_toast("刀不能改枪,先切到枪")
		return
	bp_gunsmith_open = true
	bp_ground_open = false
	_bp_open(true)

func _bp_ground_geom(vp: Vector2) -> Dictionary:
	var panel := Rect2(Vector2.ZERO, Vector2(minf(vp.x - 80.0, 760.0), minf(vp.y - 60.0, 470.0)))
	panel.position = (vp - panel.size) * 0.5
	return {"panel": panel,
		"close": Rect2(panel.position + Vector2(panel.size.x - 58, 10), Vector2(46, 46)),
		"all": Rect2(panel.position + Vector2(panel.size.x - 220, panel.size.y - 66), Vector2(196, 50))}

func _bp_draw_ground(vp: Vector2) -> void:
	var g := _bp_ground_geom(vp)
	var panel: Rect2 = g.panel
	bp_canvas.draw_rect(Rect2(Vector2.ZERO, vp), Color(0.02, 0.03, 0.04, 0.72))
	bp_canvas.draw_rect(panel, Color(0.09, 0.10, 0.12, 0.97))
	bp_canvas.draw_rect(panel, Color(0.98, 0.78, 0.15, 0.85), false, 2.5)
	bp_canvas.draw_string(font, panel.position + Vector2(24, 42), "地面物品", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(0.95, 0.95, 0.92))
	var entries := _bp_nearby_entries(3.0)
	bp_canvas.draw_string(font, panel.position + Vector2(150, 42), "%d 件 · 点图标拾取" % entries.size(), HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(0.65, 0.7, 0.68))
	var cell := 92.0
	var cols := maxi(1, int((panel.size.x - 48.0) / cell))
	for i in entries.size():
		var r := Rect2(panel.position + Vector2(24 + (i % cols) * cell, 64 + (i / cols) * cell), Vector2(cell - 8, cell - 8))
		_bp_draw_item(entries[i].item, r, false, 1.0)
	var ar: Rect2 = g.all
	bp_canvas.draw_rect(ar, Color(0.20, 0.22, 0.25, 0.96))
	bp_canvas.draw_rect(ar, Color(0.98, 0.78, 0.15, 0.8), false, 1.5)
	bp_canvas.draw_string(font, ar.position + Vector2(38, 34), "全部拾取", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.95, 0.95, 0.92))
	var cr: Rect2 = g.close
	bp_canvas.draw_rect(cr, Color(0.22, 0.24, 0.26, 0.95))
	bp_canvas.draw_line(cr.position + Vector2(13, 13), cr.position + Vector2(33, 33), Color(0.95, 0.95, 0.92), 4.0)
	bp_canvas.draw_line(cr.position + Vector2(33, 13), cr.position + Vector2(13, 33), Color(0.95, 0.95, 0.92), 4.0)
	if bp_toast_t > 0.0 and bp_toast != "":
		bp_canvas.draw_string(font, panel.position + Vector2(24, panel.size.y - 24), bp_toast, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1.0, 0.88, 0.4))

func _bp_ground_pointer(pos: Vector2) -> void:
	var vp := get_viewport().get_visible_rect().size
	var g := _bp_ground_geom(vp)
	if (g.close as Rect2).has_point(pos) or not (g.panel as Rect2).has_point(pos):
		_bp_open(false)
		return
	if (g.all as Rect2).has_point(pos):
		for entry in _bp_nearby_entries(3.0):
			_bp_pickup_entry(entry)
		bp_canvas.queue_redraw()
		return
	var panel: Rect2 = g.panel
	var cell := 92.0
	var cols := maxi(1, int((panel.size.x - 48.0) / cell))
	var entries := _bp_nearby_entries(3.0)
	for i in entries.size():
		var r := Rect2(panel.position + Vector2(24 + (i % cols) * cell, 64 + (i / cols) * cell), Vector2(cell - 8, cell - 8))
		if r.has_point(pos):
			_bp_pickup_entry(entries[i])
			bp_canvas.queue_redraw()
			return

func _bp_gunsmith_geom(vp: Vector2) -> Dictionary:
	var panel := Rect2(Vector2.ZERO, Vector2(minf(vp.x - 60.0, 980.0), minf(vp.y - 40.0, 540.0)))
	panel.position = (vp - panel.size) * 0.5
	return {"panel": panel, "close": Rect2(panel.position + Vector2(panel.size.x - 58, 10), Vector2(46, 46))}

var _optic_tex_cache := {}
func _optic_texture(oid: String) -> Texture2D:
	if oid == "none":
		return null
	if not _optic_tex_cache.has(oid):
		_optic_tex_cache[oid] = load("res://assets/icons/optics/%s.png" % oid)
	return _optic_tex_cache[oid]

func _bp_draw_gunsmith(vp: Vector2) -> void:
	var g := _bp_gunsmith_geom(vp)
	var panel: Rect2 = g.panel
	bp_canvas.draw_rect(Rect2(Vector2.ZERO, vp), Color(0.02, 0.03, 0.04, 0.72))
	bp_canvas.draw_rect(panel, Color(0.09, 0.10, 0.12, 0.97))
	bp_canvas.draw_rect(panel, Color(0.98, 0.78, 0.15, 0.85), false, 2.5)
	bp_canvas.draw_string(font, panel.position + Vector2(24, 42), "改枪 · %s" % GUNS[gun_idx].name, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(0.95, 0.95, 0.92))
	bp_canvas.draw_string(font, panel.position + Vector2(230, 42), "点瞄具即装 · 每把枪独立保存", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(0.65, 0.7, 0.68))
	var cell_w := 118.0
	var cell_h := 104.0
	var cols := maxi(1, int((panel.size.x - 48.0) / cell_w))
	var cur := _current_optic_id()
	for i in OPTICS.size():
		var row: Array = OPTICS[i]
		var r := Rect2(panel.position + Vector2(24 + (i % cols) * cell_w, 64 + (i / cols) * cell_h), Vector2(cell_w - 10, cell_h - 10))
		var sel: bool = row[0] == cur
		bp_canvas.draw_rect(r, Color(0.16, 0.18, 0.20, 0.95))
		bp_canvas.draw_rect(r, Color(0.98, 0.78, 0.15, 0.95) if sel else Color(1, 1, 1, 0.18), false, 3.0 if sel else 1.5)
		var tex := _optic_texture(str(row[0]))
		if tex:
			bp_canvas.draw_texture_rect(tex, Rect2(r.position + Vector2(9, 4), Vector2(r.size.x - 18, r.size.y - 34)), false)
		else:
			var c := r.get_center() + Vector2(0, -12)
			bp_canvas.draw_line(c + Vector2(0, 16), c + Vector2(0, -18), Color(0.95, 0.95, 0.92), 6.0)
			bp_canvas.draw_line(c + Vector2(-22, 16), c + Vector2(22, 16), Color(0.95, 0.95, 0.92), 5.0)
		var label := str(row[1])
		var tw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		bp_canvas.draw_string(font, Vector2(r.position.x + (r.size.x - tw) * 0.5, r.position.y + r.size.y - 8), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.98, 0.85, 0.35) if sel else Color(0.92, 0.93, 0.9))
	var cr: Rect2 = g.close
	bp_canvas.draw_rect(cr, Color(0.22, 0.24, 0.26, 0.95))
	bp_canvas.draw_line(cr.position + Vector2(13, 13), cr.position + Vector2(33, 33), Color(0.95, 0.95, 0.92), 4.0)
	bp_canvas.draw_line(cr.position + Vector2(33, 13), cr.position + Vector2(13, 33), Color(0.95, 0.95, 0.92), 4.0)

func _bp_gunsmith_pointer(pos: Vector2) -> void:
	var vp := get_viewport().get_visible_rect().size
	var g := _bp_gunsmith_geom(vp)
	if (g.close as Rect2).has_point(pos) or not (g.panel as Rect2).has_point(pos):
		_bp_open(false)
		return
	var panel: Rect2 = g.panel
	var cell_w := 118.0
	var cell_h := 104.0
	var cols := maxi(1, int((panel.size.x - 48.0) / cell_w))
	for i in OPTICS.size():
		var r := Rect2(panel.position + Vector2(24 + (i % cols) * cell_w, 64 + (i / cols) * cell_h), Vector2(cell_w - 10, cell_h - 10))
		if r.has_point(pos):
			gun_optics[str(GUNS[gun_idx].id)] = str(OPTICS[i][0])
			_save_config()
			_equip_gun(gun_idx)
			_bp_show_toast("%s 装上 %s" % [GUNS[gun_idx].name, OPTICS[i][1]])
			bp_canvas.queue_redraw()
			return

func _bp_update_dropped(delta: float) -> void:
	for entry in bp_dropped:
		var node: Node3D = entry.node
		if is_instance_valid(node):
			node.rotation.y += delta * 1.6
			node.position.y = 0.22 + sin(time_alive * 2.4 + node.position.x) * 0.045

func _bp_serialize_dropped() -> String:
	var arr: Array = []
	for entry in bp_dropped:
		if is_instance_valid(entry.item) and is_instance_valid(entry.node):
			var d: Dictionary = entry.item.serialize()
			d["_pos"] = [entry.node.global_position.x, entry.node.global_position.z]
			arr.append(d)
	return JSON.stringify(arr)

func _bp_load_dropped() -> void:
	if bp_dropped_raw == "":
		return
	var parsed = JSON.parse_string(bp_dropped_raw)
	if not (parsed is Array):
		return
	var item_script := preload("res://addons/gloot/core/inventory_item.gd")
	for d in parsed:
		if not (d is Dictionary):
			continue
		var pos_arr: Array = d.get("_pos", [0.0, 2.0])
		var item = item_script.new()
		var clean: Dictionary = d.duplicate()
		clean.erase("_pos")
		if item.deserialize(clean):
			_bp_spawn_dropped(item, Vector3(float(pos_arr[0]), 0, float(pos_arr[1])))
		else:
			item.free()

# ---- 背包绘制(图标化+品质色边框,文字只作小字辅助) ----
func _bp_draw() -> void:
	var vp := bp_canvas.size
	if vp.x < 10.0:
		vp = get_viewport().get_visible_rect().size
	if bp_ground_open:
		_bp_draw_ground(vp)
		return
	if bp_gunsmith_open:
		_bp_draw_gunsmith(vp)
		return
	var g := _bp_geom(vp)
	var cell: float = g.cell
	var panel: Rect2 = g.panel
	var origin: Vector2 = g.origin
	bp_canvas.draw_rect(Rect2(Vector2.ZERO, vp), Color(0.02, 0.03, 0.04, 0.72))
	bp_canvas.draw_rect(panel, Color(0.09, 0.10, 0.12, 0.97))
	bp_canvas.draw_rect(panel, Color(0.98, 0.78, 0.15, 0.85), false, 2.5)
	bp_canvas.draw_string(font, panel.position + Vector2(24, 42), "背包", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(0.95, 0.95, 0.92))
	bp_canvas.draw_string(font, panel.position + Vector2(96, 42), "6×7 · %d 件" % bp_inv.get_item_count(),
		HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(0.65, 0.7, 0.68))
	# 网格底
	for y in BP_ROWS:
		for x in BP_COLS:
			var r := Rect2(origin + Vector2(x, y) * cell, Vector2(cell, cell))
			bp_canvas.draw_rect(r.grow(-1.5), Color(0.14, 0.15, 0.17, 0.95) if (x + y) % 2 == 0 else Color(0.12, 0.13, 0.15, 0.95))
			bp_canvas.draw_rect(r.grow(-1.5), Color(1, 1, 1, 0.10), false, 1.0)
	# 拖拽落点预览(绿=可放 红=放不下)
	if bp_dragging and bp_candidate != null and is_instance_valid(bp_candidate):
		var target := _bp_drag_target_cell(g)
		var pr := Rect2(origin + Vector2(target) * cell, Vector2(_bp_preview_size(bp_candidate, bp_drag_rotated)) * cell)
		var ok := _bp_drop_valid(bp_candidate, target, bp_drag_rotated)
		bp_canvas.draw_rect(pr.grow(-2), Color(0.35, 0.95, 0.45, 0.28) if ok else Color(1, 0.25, 0.22, 0.32))
		bp_canvas.draw_rect(pr.grow(-2), Color(0.35, 0.95, 0.45, 0.95) if ok else Color(1, 0.25, 0.22, 0.95), false, 3.0)
	if bp_reject_t > 0.0:
		var rr := Rect2(origin + Vector2(bp_reject_rect.position) * cell, Vector2(bp_reject_rect.size) * cell)
		bp_canvas.draw_rect(rr.grow(-2), Color(1, 0.2, 0.18, 0.30))
		bp_canvas.draw_rect(rr.grow(-2), Color(1, 0.2, 0.18, 0.95), false, 3.5)
	# 物品
	for item in bp_inv.get_items():
		if bp_dragging and item == bp_candidate:
			continue
		_bp_draw_item(item, _bp_item_px_rect(item, g), item == bp_selected, 1.0)
	if bp_dragging and bp_candidate != null and is_instance_valid(bp_candidate):
		var sz := Vector2(_bp_preview_size(bp_candidate, bp_drag_rotated)) * cell
		var off := Vector2(minf(bp_grab_off.x, sz.x - 6.0), minf(bp_grab_off.y, sz.y - 6.0))
		_bp_draw_item(bp_candidate, Rect2(bp_drag_pos - off, sz), true, 0.92)
	# 右侧按钮(图标+小字)
	_bp_draw_side_btn(g.rotate, "rotate", "旋转 R")
	_bp_draw_side_btn(g.sort, "sort", "整理")
	_bp_draw_side_btn(g.drop, "drop", "丢弃")
	# 关闭 ✕
	var cr: Rect2 = g.close
	bp_canvas.draw_rect(cr, Color(0.22, 0.24, 0.26, 0.95))
	bp_canvas.draw_rect(cr, Color(1, 1, 1, 0.35), false, 1.5)
	bp_canvas.draw_line(cr.position + Vector2(13, 13), cr.position + Vector2(33, 33), Color(0.95, 0.95, 0.92), 4.0)
	bp_canvas.draw_line(cr.position + Vector2(33, 13), cr.position + Vector2(13, 33), Color(0.95, 0.95, 0.92), 4.0)
	_bp_draw_detail(g.detail)
	bp_canvas.draw_string(font, panel.position + Vector2(24, panel.size.y - 12),
		"拖动整理 · R 旋转 · 长按看详情 · 拖出面板丢弃 · B/Esc 关闭",
		HORIZONTAL_ALIGNMENT_LEFT, panel.size.x - 48, 16, Color(0.62, 0.66, 0.64))
	if bp_toast_t > 0.0 and bp_toast != "":
		var tw := font.get_string_size(bp_toast, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
		var tp := Vector2(vp.x * 0.5 - tw * 0.5 - 16, panel.position.y - 46)
		bp_canvas.draw_rect(Rect2(tp, Vector2(tw + 32, 38)), Color(0.05, 0.06, 0.07, 0.92))
		bp_canvas.draw_rect(Rect2(tp, Vector2(tw + 32, 38)), Color(0.98, 0.78, 0.15, 0.8), false, 1.5)
		bp_canvas.draw_string(font, tp + Vector2(16, 27), bp_toast, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(0.95, 0.95, 0.9))

func _bp_draw_item(item, rect: Rect2, selected: bool, alpha: float) -> void:
	var qc: Color = BP_QUALITY_COLORS[_bp_quality(item)]
	var r := rect.grow(-3.0)
	bp_canvas.draw_rect(r, Color(qc.r * 0.22, qc.g * 0.22, qc.b * 0.22, 0.92 * alpha))
	bp_canvas.draw_rect(r, Color(qc, alpha), false, 3.5 if selected else 2.5)
	if selected:
		bp_canvas.draw_rect(r.grow(2.0), Color(1, 1, 1, 0.85 * alpha), false, 1.5)
	# 品质角标
	bp_canvas.draw_colored_polygon(PackedVector2Array([r.position, r.position + Vector2(16, 0), r.position + Vector2(0, 16)]), Color(qc, alpha))
	var icon_rect := Rect2(r.position + Vector2(4, 2), Vector2(r.size.x - 8, r.size.y - 22))
	_bp_draw_icon(str(item.get_property("icon", "")), icon_rect, Color(0.94, 0.95, 0.93, alpha), qc)
	bp_canvas.draw_string(font, r.position + Vector2(4, r.size.y - 5), _bp_item_name(item),
		HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 2, 12, Color(0.92, 0.93, 0.9, alpha))
	if _bp_stack(item) > 1:
		var txt := "×%d" % _bp_stack(item)
		var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		bp_canvas.draw_rect(Rect2(Vector2(r.position.x + r.size.x - tw - 8, r.position.y + 2), Vector2(tw + 6, 20)), Color(0, 0, 0, 0.55 * alpha))
		bp_canvas.draw_string(font, Vector2(r.position.x + r.size.x - tw - 5, r.position.y + 18),
			txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1.0, 0.88, 0.4, alpha))

func _bp_draw_side_btn(rect: Rect2, kind: String, label: String) -> void:
	bp_canvas.draw_rect(rect, Color(0.20, 0.22, 0.25, 0.96))
	bp_canvas.draw_rect(rect, Color(1, 1, 1, 0.28), false, 1.5)
	var c := rect.position + Vector2(30, rect.size.y * 0.5)
	var col := Color(0.95, 0.95, 0.92)
	match kind:
		"rotate":
			bp_canvas.draw_arc(c, 15, -0.6, TAU - 1.2, 28, col, 4.0)
			bp_canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(17, -14), c + Vector2(4, -19), c + Vector2(10, -4)]), col)
		"sort":
			for i in 3:
				var y := c.y - 14 + i * 14
				bp_canvas.draw_rect(Rect2(Vector2(c.x - 16, y - 4), Vector2(10 + i * 7, 8)), col)
		"drop":
			bp_canvas.draw_line(c + Vector2(0, -16), c + Vector2(0, 8), col, 5.0)
			bp_canvas.draw_line(c + Vector2(-10, -2), c + Vector2(0, 10), col, 5.0)
			bp_canvas.draw_line(c + Vector2(10, -2), c + Vector2(0, 10), col, 5.0)
			bp_canvas.draw_line(c + Vector2(-16, 16), c + Vector2(16, 16), col, 4.0)
	bp_canvas.draw_string(font, rect.position + Vector2(58, rect.size.y * 0.5 + 8), label,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 22, col)

func _bp_draw_detail(rect: Rect2) -> void:
	bp_canvas.draw_rect(rect, Color(0.12, 0.13, 0.15, 0.96))
	bp_canvas.draw_rect(rect, Color(1, 1, 1, 0.16), false, 1.5)
	if bp_selected == null or not is_instance_valid(bp_selected) or not bp_inv.has_item(bp_selected):
		bp_canvas.draw_string(font, rect.position + Vector2(14, 36), "点一件物品\n看详情", HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 24, 19, Color(0.65, 0.68, 0.66))
		return
	var item = bp_selected
	var qc: Color = BP_QUALITY_COLORS[_bp_quality(item)]
	var icon_rect := Rect2(rect.position + Vector2(rect.size.x * 0.5 - 42, 4), Vector2(84, 60))
	_bp_draw_icon(str(item.get_property("icon", "")), icon_rect, Color(0.95, 0.96, 0.94), qc)
	var y := rect.position.y + 92.0
	bp_canvas.draw_string(font, Vector2(rect.position.x + 12, y), _bp_item_name(item),
		HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 24, 23, Color(0.96, 0.96, 0.93))
	y += 25.0
	var sz := _bp_preview_size(item, bp_inv.is_item_rotated(item))
	var slot_name: String = BP_SLOT_NAMES.get(str(item.get_property("slot_type", "")), "物品")
	bp_canvas.draw_string(font, Vector2(rect.position.x + 12, y),
		"%s品质 · %s" % [BP_QUALITY_NAMES[_bp_quality(item)], slot_name],
		HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 24, 18, qc)
	y += 26.0
	var stack_txt := " ×%d" % _bp_stack(item) if _bp_stack(item) > 1 else ""
	bp_canvas.draw_string(font, Vector2(rect.position.x + 12, y),
		"占格 %d×%d%s" % [sz.x, sz.y, stack_txt], HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 24, 18, Color(0.85, 0.87, 0.84))
	y += 23.0
	bp_canvas.draw_string(font, Vector2(rect.position.x + 12, y),
		"价值 %d" % int(item.get_property("value", 0)), HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 24, 18, Color(1.0, 0.88, 0.4))
	y += 27.0
	for line in str(item.get_property("desc", "")).split("\n"):
		bp_canvas.draw_string(font, Vector2(rect.position.x + 12, y), line,
			HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 24, 17, Color(0.68, 0.71, 0.69))
		y += 23.0

func _bp_draw_icon(kind: String, rect: Rect2, col: Color, accent: Color) -> void:
	# 原创程序绘制图标(不使用任何游戏原图)
	var c := rect.get_center()
	var s := minf(rect.size.x, rect.size.y * 1.5) * 0.5
	match kind:
		"ammo":
			for dx in [-0.42, 0.0, 0.42]:
				var x: float = c.x + float(dx) * s
				bp_canvas.draw_colored_polygon(PackedVector2Array([
					Vector2(x - s * 0.16, c.y + s * 0.62), Vector2(x - s * 0.16, c.y - s * 0.18),
					Vector2(x, c.y - s * 0.72), Vector2(x + s * 0.16, c.y - s * 0.18),
					Vector2(x + s * 0.16, c.y + s * 0.62)]), Color(0.92, 0.72, 0.3, col.a))
				bp_canvas.draw_rect(Rect2(Vector2(x - s * 0.16, c.y + s * 0.34), Vector2(s * 0.32, s * 0.1)), Color(0.55, 0.38, 0.16, col.a))
		"mag":
			bp_canvas.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-s * 0.34, -s * 0.78), c + Vector2(s * 0.3, -s * 0.78),
				c + Vector2(s * 0.52, s * 0.62), c + Vector2(s * 0.3, s * 0.78),
				c + Vector2(-s * 0.28, s * 0.78), c + Vector2(-s * 0.44, -s * 0.4)]), Color(0.32, 0.34, 0.38, col.a))
			for i in 3:
				var y := c.y - s * 0.34 + i * s * 0.36
				bp_canvas.draw_line(Vector2(c.x - s * 0.3, y), Vector2(c.x + s * 0.36, y + s * 0.06), Color(0.75, 0.78, 0.8, col.a), 3.0)
		"bandage":
			bp_canvas.draw_circle(c, s * 0.62, Color(0.93, 0.9, 0.82, col.a))
			bp_canvas.draw_arc(c, s * 0.42, 0, TAU, 32, Color(0.72, 0.66, 0.55, col.a), 4.0)
			bp_canvas.draw_arc(c, s * 0.2, 0, TAU, 24, Color(0.72, 0.66, 0.55, col.a), 3.0)
			bp_canvas.draw_rect(Rect2(c + Vector2(s * 0.3, s * 0.42), Vector2(s * 0.62, s * 0.3)), Color(0.93, 0.9, 0.82, col.a))
		"medkit":
			var r := Rect2(c - Vector2(s * 0.78, s * 0.58), Vector2(s * 1.56, s * 1.16))
			bp_canvas.draw_rect(r, Color(0.88, 0.9, 0.88, col.a))
			bp_canvas.draw_rect(r, Color(0.4, 0.42, 0.44, col.a), false, 3.0)
			bp_canvas.draw_line(c + Vector2(-s * 0.3, -s * 0.58), c + Vector2(-s * 0.3, -s * 0.82), Color(0.4, 0.42, 0.44, col.a), 5.0)
			bp_canvas.draw_line(c + Vector2(s * 0.3, -s * 0.58), c + Vector2(s * 0.3, -s * 0.82), Color(0.4, 0.42, 0.44, col.a), 5.0)
			bp_canvas.draw_line(c + Vector2(-s * 0.3, -s * 0.82), c + Vector2(s * 0.3, -s * 0.82), Color(0.4, 0.42, 0.44, col.a), 5.0)
			var red := Color(0.92, 0.25, 0.22, col.a)
			bp_canvas.draw_rect(Rect2(c - Vector2(s * 0.14, s * 0.42), Vector2(s * 0.28, s * 0.84)), red)
			bp_canvas.draw_rect(Rect2(c - Vector2(s * 0.42, s * 0.14), Vector2(s * 0.84, s * 0.28)), red)
		"pills":
			bp_canvas.draw_rect(Rect2(c - Vector2(s * 0.42, s * 0.72), Vector2(s * 0.84, s * 1.44)), Color(0.9, 0.55, 0.2, col.a))
			bp_canvas.draw_rect(Rect2(c - Vector2(s * 0.42, s * 0.72), Vector2(s * 0.84, s * 0.3)), Color(0.95, 0.95, 0.92, col.a))
			bp_canvas.draw_circle(c + Vector2(0, s * 0.18), s * 0.26, Color(0.97, 0.97, 0.94, col.a))
			bp_canvas.draw_line(c + Vector2(-s * 0.18, s * 0.36), c + Vector2(s * 0.18, s * 0.0), Color(0.9, 0.55, 0.2, col.a), 4.0)
		"reddot":
			bp_canvas.draw_arc(c + Vector2(0, -s * 0.14), s * 0.52, 0, TAU, 36, Color(0.25, 0.27, 0.3, col.a), 9.0)
			bp_canvas.draw_circle(c + Vector2(0, -s * 0.14), s * 0.13, Color(1, 0.16, 0.14, col.a))
			bp_canvas.draw_rect(Rect2(c + Vector2(-s * 0.12, s * 0.34), Vector2(s * 0.24, s * 0.3)), Color(0.25, 0.27, 0.3, col.a))
			bp_canvas.draw_rect(Rect2(c + Vector2(-s * 0.5, s * 0.6), Vector2(s * 1.0, s * 0.18)), Color(0.25, 0.27, 0.3, col.a))
		"scope":
			var r2 := Rect2(c - Vector2(s * 0.92, s * 0.3), Vector2(s * 1.84, s * 0.6))
			bp_canvas.draw_rect(r2, Color(0.24, 0.26, 0.29, col.a))
			bp_canvas.draw_circle(c + Vector2(s * 0.92, 0), s * 0.34, Color(0.35, 0.65, 0.85, col.a))
			bp_canvas.draw_circle(c + Vector2(s * 0.92, 0), s * 0.16, Color(0.75, 0.92, 1, col.a))
			bp_canvas.draw_rect(Rect2(c + Vector2(-s * 0.16, -s * 0.62), Vector2(s * 0.32, s * 0.34)), Color(0.24, 0.26, 0.29, col.a))
			bp_canvas.draw_rect(Rect2(c + Vector2(-s * 0.3, s * 0.3), Vector2(s * 0.6, s * 0.2)), Color(0.24, 0.26, 0.29, col.a))
			bp_canvas.draw_line(c + Vector2(-s * 0.92, 0), c + Vector2(s * 0.5, 0), Color(0.85, 0.88, 0.9, col.a), 3.0)
		"grip":
			bp_canvas.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-s * 0.3, -s * 0.8), c + Vector2(s * 0.42, -s * 0.8),
				c + Vector2(s * 0.18, s * 0.72), c + Vector2(-s * 0.42, s * 0.72)]), Color(0.3, 0.32, 0.35, col.a))
			for i in 3:
				var y := c.y - s * 0.36 + i * s * 0.38
				bp_canvas.draw_line(Vector2(c.x - s * 0.3, y), Vector2(c.x + s * 0.3, y), Color(0.72, 0.75, 0.78, col.a), 4.0)
		"suppressor":
			var r3 := Rect2(c - Vector2(s * 0.34, s * 0.86), Vector2(s * 0.68, s * 1.72))
			bp_canvas.draw_rect(r3, Color(0.28, 0.3, 0.33, col.a))
			bp_canvas.draw_circle(c + Vector2(0, -s * 0.86), s * 0.2, Color(0.12, 0.13, 0.15, col.a))
			for i in 4:
				var y := c.y - s * 0.5 + i * s * 0.34
				bp_canvas.draw_line(Vector2(c.x - s * 0.34, y), Vector2(c.x + s * 0.34, y), Color(0.68, 0.71, 0.74, col.a), 3.0)
		"vest":
			bp_canvas.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-s * 0.62, -s * 0.82), c + Vector2(-s * 0.24, -s * 0.82),
				c + Vector2(-s * 0.18, -s * 0.44), c + Vector2(s * 0.18, -s * 0.44),
				c + Vector2(s * 0.24, -s * 0.82), c + Vector2(s * 0.62, -s * 0.82),
				c + Vector2(s * 0.72, s * 0.82), c + Vector2(-s * 0.72, s * 0.82)]), Color(0.34, 0.4, 0.3, col.a))
			for i in 2:
				for j in 2:
					var pr := Rect2(c + Vector2(-s * 0.52 + j * s * 0.56, -s * 0.1 + i * s * 0.48), Vector2(s * 0.44, s * 0.36))
					bp_canvas.draw_rect(pr, Color(0.24, 0.29, 0.21, col.a))
					bp_canvas.draw_rect(pr, Color(0.62, 0.68, 0.55, col.a), false, 2.0)
		"watch":
			var gold := Color(0.95, 0.76, 0.28, col.a)
			bp_canvas.draw_rect(Rect2(c - Vector2(s * 0.2, s * 0.92), Vector2(s * 0.4, s * 1.84)), Color(0.55, 0.4, 0.18, col.a))
			bp_canvas.draw_circle(c, s * 0.56, gold)
			bp_canvas.draw_circle(c, s * 0.44, Color(0.97, 0.95, 0.88, col.a))
			bp_canvas.draw_line(c, c + Vector2(0, -s * 0.32), Color(0.25, 0.22, 0.15, col.a), 4.0)
			bp_canvas.draw_line(c, c + Vector2(s * 0.26, s * 0.1), Color(0.25, 0.22, 0.15, col.a), 4.0)
		"file":
			var r4 := Rect2(c - Vector2(s * 0.58, s * 0.84), Vector2(s * 1.16, s * 1.68))
			bp_canvas.draw_rect(r4, Color(0.85, 0.8, 0.62, col.a))
			bp_canvas.draw_rect(Rect2(r4.position, Vector2(r4.size.x, s * 0.34)), Color(0.78, 0.22, 0.2, col.a))
			for i in 4:
				var y := c.y - s * 0.22 + i * s * 0.3
				bp_canvas.draw_line(Vector2(c.x - s * 0.4, y), Vector2(c.x + s * 0.4, y), Color(0.45, 0.42, 0.34, col.a), 3.0)
			bp_canvas.draw_circle(c + Vector2(s * 0.34, s * 0.56), s * 0.2, Color(0.78, 0.22, 0.2, col.a))
		"gpu":
			var r5 := Rect2(c - Vector2(s * 0.88, s * 0.62), Vector2(s * 1.76, s * 1.24))
			bp_canvas.draw_rect(r5, Color(0.2, 0.22, 0.26, col.a))
			bp_canvas.draw_rect(r5, Color(0.62, 0.66, 0.7, col.a), false, 3.0)
			for dx in [-0.44, 0.44]:
				var fc := c + Vector2(float(dx) * s, -s * 0.05)
				bp_canvas.draw_arc(fc, s * 0.36, 0, TAU, 28, Color(0.78, 0.82, 0.86, col.a), 4.0)
				for k in 3:
					var ang := k * TAU / 3.0 + 0.5
					bp_canvas.draw_line(fc, fc + Vector2(cos(ang), sin(ang)) * s * 0.32, Color(0.78, 0.82, 0.86, col.a), 5.0)
				bp_canvas.draw_circle(fc, s * 0.09, Color(0.9, 0.92, 0.94, col.a))
			bp_canvas.draw_rect(Rect2(c + Vector2(-s * 0.7, s * 0.62), Vector2(s * 1.1, s * 0.16)), Color(0.92, 0.72, 0.3, col.a))
		"ruby":
			bp_canvas.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-s * 0.62, -s * 0.3), c + Vector2(-s * 0.3, -s * 0.72),
				c + Vector2(s * 0.3, -s * 0.72), c + Vector2(s * 0.62, -s * 0.3),
				c + Vector2(0, s * 0.82)]), Color(0.88, 0.16, 0.24, col.a))
			bp_canvas.draw_line(c + Vector2(-s * 0.62, -s * 0.3), c + Vector2(s * 0.62, -s * 0.3), Color(1, 0.75, 0.78, col.a), 3.0)
			bp_canvas.draw_line(c + Vector2(-s * 0.3, -s * 0.72), c + Vector2(0, s * 0.82), Color(1, 0.6, 0.64, col.a), 2.5)
			bp_canvas.draw_line(c + Vector2(s * 0.3, -s * 0.72), c + Vector2(0, s * 0.82), Color(1, 0.6, 0.64, col.a), 2.5)
		_:
			bp_canvas.draw_rect(Rect2(c - Vector2(s, s) * 0.7, Vector2(s, s) * 1.4), Color(accent, col.a))

func _run_capture() -> void:
	await get_tree().create_timer(1.2).timeout
	if keytest:
		await _key_test()
		return
	if simtest:
		await _sim_test()
		return
	# 截图前摆个持枪姿势:向前走几步带摇晃
	if shot_mode == "game":
		touch_held["forward"] = true
		await get_tree().create_timer(0.9).timeout
		touch_held["forward"] = false
	if shot_mode == "fire":
		_shoot()
		flash_t = 2.0
		flash_quad.visible = true
		await RenderingServer.frame_post_draw
	if shot_mode.begins_with("reload"):
		var rarg := shot_mode.trim_prefix("reload")
		if rarg != "":
			_equip_gun(int(rarg))
			await get_tree().create_timer(0.6).timeout
		ammo = 5
		_start_reload()
		await get_tree().create_timer(1.0).timeout
	if shot_mode.begins_with("adsreload"):
		_equip_gun(int(shot_mode.trim_prefix("adsreload")))
		touch_ads_toggle = true
		await get_tree().create_timer(0.8).timeout
		ammo = 5
		_start_reload()
		await get_tree().create_timer(1.0).timeout
	if shot_mode.begins_with("sprint") and shot_mode != "sprintpoint":
		var sarg := shot_mode.trim_prefix("sprint")
		if sarg != "":
			_equip_gun(int(sarg))
			await get_tree().create_timer(0.6).timeout
		touch_held["forward"] = true
		touch_held["sprint"] = true
		await get_tree().create_timer(1.1).timeout
	if shot_mode.begins_with("inspect"):
		_equip_gun(int(shot_mode.trim_prefix("inspect")))
		await get_tree().create_timer(0.6).timeout
		_play_clip("inspect")
		await get_tree().create_timer(1.2).timeout
	if shot_mode.begins_with("crouch"):
		_equip_gun(int(shot_mode.trim_prefix("crouch")))
		stance = 1
		await get_tree().create_timer(0.9).timeout
	if shot_mode.begins_with("prone"):
		_equip_gun(int(shot_mode.trim_prefix("prone")))
		stance = 2
		await get_tree().create_timer(0.9).timeout
	if shot_mode.begins_with("hip"):
		_equip_gun(int(shot_mode.trim_prefix("hip")))
		await get_tree().create_timer(0.7).timeout
	if shot_mode == "knife" or shot_mode == "knifeswing":
		_equip_gun(4)
		await get_tree().create_timer(0.5).timeout
		if shot_mode == "knifeswing":
			_swing_knife()
			await get_tree().create_timer(0.20).timeout
	if shot_mode == "gunsmith":
		_bp_open_gunsmith()
		await get_tree().create_timer(0.6).timeout
	if shot_mode == "pickup" or shot_mode == "groundlist":
		for iid in ["ruby", "gold_watch", "medkit"]:
			var it = bp_inv.get_item_by_id(iid)
			if it:
				bp_inv.remove_item(it)
				_bp_spawn_dropped(it, player.global_position + Vector3(-sin(yaw), 0, -cos(yaw)) * 1.6 + Vector3(0.4, 0, 0))
		_bp_update_nearby()
		hud.queue_redraw()
		await get_tree().create_timer(0.7).timeout
		if shot_mode == "groundlist":
			_bp_open_ground()
			await get_tree().create_timer(0.5).timeout
	if shot_mode.begins_with("ads"):
		var ads_arg := shot_mode.trim_prefix("ads")
		_equip_gun(int(ads_arg))
		touch_ads_toggle = true
		await get_tree().create_timer(0.8).timeout
	if shot_mode.begins_with("magdump"):
		_equip_gun(int(shot_mode.trim_prefix("magdump")))
		touch_ads_toggle = true
		await get_tree().create_timer(0.8).timeout
		for i in 30:
			if ammo > 0:
				_shoot()
			await get_tree().create_timer(0.085).timeout
		await get_tree().create_timer(0.6).timeout
	if shot_mode == "sprintpoint":
		var vp_sp := get_viewport().get_visible_rect().size
		var joy_sp := _btn_center(JOY_BTN, vp_sp)
		_touch_event(7, joy_sp + Vector2(0, -40), true)
		_drag_event(7, joy_sp + Vector2(0, -55), Vector2(0, -15))
		await get_tree().create_timer(0.7).timeout
	if shot_mode == "ground":
		player.position = Vector3(0, 0.1, 6)
		player.velocity = Vector3.ZERO
		yaw = 0.0
		pitch = -0.55
		await get_tree().create_timer(0.7).timeout
	if shot_mode.begins_with("lean"):
		# 掩体后探头对比:站在高墙(-10,1.1,-22)正后方,左探/右探/不探
		player.position = Vector3(-10, 0.1, -16.2)
		player.velocity = Vector3.ZERO
		yaw = 0.0
		pitch = 0.0
		if shot_mode == "leanl":
			touch_held["lean_left"] = true
		elif shot_mode == "leanr":
			touch_held["lean_right"] = true
		await get_tree().create_timer(0.9).timeout
	if shot_mode == "backpackdrag":
		# 模拟拖拽中:急救包拖到右下空位,落点绿框预览
		var gshot := _bp_geom(get_viewport().get_visible_rect().size)
		var med = bp_inv.get_item_by_id("medkit")
		bp_selected = med
		bp_candidate = med
		bp_dragging = true
		bp_drag_rotated = false
		bp_grab_off = Vector2(gshot.cell, gshot.cell) * 0.5
		bp_drag_pos = gshot.origin + Vector2(4.6, 5.6) * gshot.cell
		bp_canvas.queue_redraw()
		await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := OS.get_environment("MOVESIM_SHOT")
	if path == "":
		path = "/tmp/movesim_%s.png" % shot_mode
	img.save_png(path)
	print("SHOT_SAVED:", path)
	get_tree().quit()

func _sim_test() -> void:
	# 模拟三指:左摇杆前推 + 右划视角 + 按住开火,验证不吞触摸
	sim_start_pos = player.global_position
	sim_start_yaw = yaw
	var vp := get_viewport().get_visible_rect().size
	var fire_center := _btn_center(BTNS[0], vp)
	_touch_event(0, Vector2(150, vp.y - 150), true)
	_drag_event(0, Vector2(150, vp.y - 215), Vector2(0, -65))
	_touch_event(1, Vector2(vp.x * 0.65, vp.y * 0.45), true)
	_touch_event(2, fire_center, true)
	for i in 30:
		_drag_event(1, Vector2(vp.x * 0.65 + i * 6.0, vp.y * 0.45), Vector2(6, 0))
		await get_tree().create_timer(0.05).timeout
	_touch_event(0, Vector2(150, vp.y - 215), false)
	_touch_event(1, Vector2(vp.x * 0.65 + 180, vp.y * 0.45), false)
	_touch_event(2, fire_center, false)
	await get_tree().create_timer(0.3).timeout
	var moved := player.global_position.distance_to(sim_start_pos)
	var dyaw := absf(yaw - sim_start_yaw)
	print("SIMTEST moved=%.2fm dyaw=%.3f shots=%d ammo=%d" % [moved, dyaw, shots_fired, ammo])
	if moved > 1.5 and dyaw > 0.15 and shots_fired >= 3:
		print("SIMTEST PASS")
	else:
		print("SIMTEST FAIL")
	get_tree().quit()

func _key_event(code: int, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code as Key
	e.keycode = code as Key
	e.pressed = pressed
	Input.parse_input_event(e)

func _mouse_event(btn: int, pressed: bool, device := 0) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = btn as MouseButton
	e.pressed = pressed
	e.device = device
	Input.parse_input_event(e)

func _key_test() -> void:
	# 0.1.1 开火误触回归:键盘/触摸模拟鼠标不得开火,只有绑定开火键能开火
	var fails: Array = []
	ammo = 30
	shots_fired = 0
	# 1) 按 W/A/Space/R/Shift 不开火
	for code in [KEY_W, KEY_A, KEY_SPACE, KEY_R, KEY_SHIFT]:
		_key_event(code, true)
		await get_tree().create_timer(0.7).timeout
		_key_event(code, false)
		await get_tree().create_timer(0.1).timeout
	if shots_fired != 0 or ammo != 30:
		fails.append("keyboard fired shots=%d ammo=%d" % [shots_fired, ammo])
	# 2) 触摸模拟鼠标左键(device=-2,摸摇杆场景)不开火
	_mouse_event(MOUSE_BUTTON_LEFT, true, TOUCH_MOUSE_DEVICE)
	await get_tree().create_timer(0.9).timeout
	_mouse_event(MOUSE_BUTTON_LEFT, false, TOUCH_MOUSE_DEVICE)
	await get_tree().create_timer(0.1).timeout
	if shots_fired != 0:
		fails.append("touch-emulated mouse fired shots=%d" % shots_fired)
	# 3) 真实鼠标左键(默认绑定)开火
	_mouse_event(MOUSE_BUTTON_LEFT, true)
	await get_tree().create_timer(0.9).timeout
	_mouse_event(MOUSE_BUTTON_LEFT, false)
	await get_tree().create_timer(0.1).timeout
	if shots_fired < 1:
		fails.append("real mouse did not fire")
	# 4) 改绑开火到键盘 F:鼠标左键不再开火,F 开火
	_apply_binding("fire", "key", KEY_F)
	ammo = 30
	var before := shots_fired
	_mouse_event(MOUSE_BUTTON_LEFT, true)
	await get_tree().create_timer(0.9).timeout
	_mouse_event(MOUSE_BUTTON_LEFT, false)
	await get_tree().create_timer(0.1).timeout
	if shots_fired != before:
		fails.append("mouse fired after rebind to F")
	_key_event(KEY_F, true)
	await get_tree().create_timer(0.9).timeout
	_key_event(KEY_F, false)
	await get_tree().create_timer(0.1).timeout
	if shots_fired <= before:
		fails.append("F did not fire after rebind")
	bindings = _default_bindings()
	_save_config()
	# 5) 跳跃:键盘 Space 离地,触摸跳跃按钮离地,蹲姿跳站起
	await get_tree().create_timer(1.2).timeout
	var y0 := player.global_position.y
	var ymax := y0
	_key_event(KEY_SPACE, true)
	for i in 20:
		await get_tree().create_timer(0.05).timeout
		ymax = maxf(ymax, player.global_position.y)
	_key_event(KEY_SPACE, false)
	if ymax - y0 < 0.25:
		fails.append("space jump height %.2f" % (ymax - y0))
	await get_tree().create_timer(0.8).timeout
	y0 = player.global_position.y
	ymax = y0
	var vp := get_viewport().get_visible_rect().size
	var jump_center := Vector2.ZERO
	for b in BTNS:
		if b[0] == "jump":
			jump_center = _btn_center(b, vp)
	stance = 0
	player.velocity = Vector3.ZERO
	await get_tree().create_timer(0.5).timeout
	y0 = player.global_position.y
	ymax = y0
	_touch_event(3, jump_center, true)
	for i in 20:
		await get_tree().create_timer(0.05).timeout
		ymax = maxf(ymax, player.global_position.y)
	_touch_event(3, jump_center, false)
	if ymax - y0 < 0.25:
		fails.append("touch jump height %.2f" % (ymax - y0))
	# 6) 探头+开镜+开火三者同按(Q+右键+左键)
	await get_tree().create_timer(1.4).timeout
	ammo = 30
	before = shots_fired
	_key_event(KEY_Q, true)
	_mouse_event(MOUSE_BUTTON_RIGHT, true)
	await get_tree().create_timer(1.2).timeout
	_mouse_event(MOUSE_BUTTON_LEFT, true)
	await get_tree().create_timer(1.0).timeout
	if absf(lean) < 0.5:
		fails.append("lean not active %.2f" % lean)
	if ads_t < 0.7:
		fails.append("ads not active %.2f" % ads_t)
	if shots_fired <= before:
		fails.append("no fire while lean+ads")
	_mouse_event(MOUSE_BUTTON_LEFT, false)
	_mouse_event(MOUSE_BUTTON_RIGHT, false)
	_key_event(KEY_Q, false)
	await get_tree().create_timer(1.0).timeout
	# 6b) 往外探头:转身90°后右探头,相机须沿视角右方向外移,不往前钻墙
	yaw = PI / 2.0
	_key_event(KEY_E, true)
	await get_tree().create_timer(0.8).timeout
	var vr := Vector3(cos(yaw), 0, -sin(yaw))
	var vf := Vector3(-sin(yaw), 0, -cos(yaw))
	if head.position.dot(vr) < 0.42:
		fails.append("lean not outward %.2f" % head.position.dot(vr))
	if absf(head.position.dot(vf)) > 0.12:
		fails.append("lean drifts forward %.2f" % head.position.dot(vf))
	_key_event(KEY_E, false)
	# 背对标靶(yaw=180°)右探头同样沿本地右方向外探,不反
	yaw = PI
	_key_event(KEY_E, true)
	await get_tree().create_timer(0.8).timeout
	var vr180 := Vector3(cos(yaw), 0, -sin(yaw))
	if head.position.dot(vr180) < 0.42:
		fails.append("lean180 not outward %.2f" % head.position.dot(vr180))
	_key_event(KEY_E, false)
	yaw = 0.0
	await get_tree().create_timer(0.6).timeout
	# 6c) 贴墙右探头:相机不钻进右侧墙(x=5)内,仍向外探
	player.position = Vector3(4.55, 0.1, -14)
	player.velocity = Vector3.ZERO
	_key_event(KEY_E, true)
	await get_tree().create_timer(0.8).timeout
	if player.global_position.x + head.position.x > 4.96:
		fails.append("lean camera inside wall %.2f" % (player.global_position.x + head.position.x))
	if head.position.x < 0.05:
		fails.append("lean at wall not outward %.2f" % head.position.x)
	_key_event(KEY_E, false)
	player.position = Vector3(0, 0.1, 4)
	player.velocity = Vector3.ZERO
	await get_tree().create_timer(0.6).timeout
	# 6d) 探头与疾跑互斥:Q+W+Shift 不能疾跑;松开探头后疾跑恢复
	_key_event(KEY_Q, true)
	_key_event(KEY_W, true)
	_key_event(KEY_SHIFT, true)
	await get_tree().create_timer(1.0).timeout
	if is_sprinting:
		fails.append("sprint while leaning")
	if absf(lean) < 0.5:
		fails.append("lean not active in lean+sprint test %.2f" % lean)
	_key_event(KEY_Q, false)
	await get_tree().create_timer(0.8).timeout
	if not is_sprinting:
		fails.append("sprint did not resume after lean release")
	_key_event(KEY_W, false)
	_key_event(KEY_SHIFT, false)
	await get_tree().create_timer(0.6).timeout
	player.position = Vector3(0, 0.1, 4)
	player.velocity = Vector3.ZERO
	# 7) 疾跑不能开火:Shift+W 疾跑中按左键,抬枪延迟内不掉弹,延迟后退出疾跑可打
	ammo = 30
	before = shots_fired
	_key_event(KEY_SHIFT, true)
	_key_event(KEY_W, true)
	await get_tree().create_timer(1.4).timeout
	if not is_sprinting:
		fails.append("sprint not active")
	_mouse_event(MOUSE_BUTTON_LEFT, true)
	await get_tree().create_timer(0.12).timeout
	if shots_fired != before:
		fails.append("fired during sprint raise delay")
	await get_tree().create_timer(1.2).timeout
	if shots_fired <= before:
		fails.append("no fire after raise delay")
	if is_sprinting:
		fails.append("still sprinting while firing")
	_mouse_event(MOUSE_BUTTON_LEFT, false)
	_key_event(KEY_W, false)
	_key_event(KEY_SHIFT, false)
	await get_tree().create_timer(1.0).timeout
	# 8) 触摸越过疾跑点疾跑、未越过走路,不锁定;疾跑点同竖线且距离可调
	mouse_down.clear()
	touch_held.clear()
	keys_down.clear()
	sprint_suppress = false
	layout.clear()
	await get_tree().create_timer(0.5).timeout
	var vp2 := get_viewport().get_visible_rect().size
	var joy_home := _btn_center(JOY_BTN, vp2)
	if absf(_sprint_point(joy_home).x - joy_home.x) > 0.01:
		fails.append("sprint point not on joystick vertical line")
	sprint_dist = 90.0
	if absf(_sprint_point(joy_home).y - (joy_home.y - 90.0)) > 0.01:
		fails.append("sprint point distance setting not applied")
	_touch_event(4, joy_home, true)
	_drag_event(4, joy_home + Vector2(0, -sprint_dist - 30.0), Vector2(0, -120))
	await get_tree().create_timer(1.2).timeout
	if not is_sprinting:
		fails.append("joystick sprint not triggered")
	_drag_event(4, joy_home + Vector2(0, -sprint_dist + 30.0), Vector2(0, 60))
	await get_tree().create_timer(0.6).timeout
	if is_sprinting or joy_sprinting:
		fails.append("joystick sprint did not stop below threshold (lock?)")
	_drag_event(4, joy_home + Vector2(0, -sprint_dist - 30.0), Vector2(0, -60))
	await get_tree().create_timer(0.8).timeout
	if not is_sprinting:
		fails.append("joystick sprint not re-triggered")
	_touch_event(4, joy_home + Vector2(0, -sprint_dist - 30.0), false)
	await get_tree().create_timer(0.9).timeout
	if is_sprinting or joy_sprinting:
		fails.append("joystick sprint did not stop on release (lock?)")
	# 9) 全屏设置页:撑满屏,右上✕关闭,Esc关闭,右侧分类标签可切换
	_open_menu(true)
	await get_tree().create_timer(0.3).timeout
	if not menu_open or not menu_panel.visible:
		fails.append("menu did not open")
	var vp3 := get_viewport().get_visible_rect().size
	var pr := menu_panel.get_global_rect()
	if pr.size.x < vp3.x * 0.95 or pr.size.y < vp3.y * 0.95:
		fails.append("menu not fullscreen %s vs %s" % [str(pr.size), str(vp3)])
	var close_r := menu_close_btn.get_global_rect()
	if not Rect2(Vector2.ZERO, vp3).encloses(close_r) or close_r.position.x < vp3.x * 0.8 or close_r.position.y > vp3.y * 0.2:
		fails.append("close X not at top-right %s" % str(close_r))
	_show_menu_page("灵敏度")
	await get_tree().create_timer(0.2).timeout
	if not (menu_pages["灵敏度"] as Control).visible or (menu_pages["基础"] as Control).visible:
		fails.append("menu tab switch failed")
	_show_menu_page("基础")
	menu_close_btn.pressed.emit()
	await get_tree().create_timer(0.2).timeout
	if menu_open:
		fails.append("menu X button did not close")
	_open_menu(true)
	await get_tree().create_timer(0.2).timeout
	_key_event(KEY_ESCAPE, true)
	await get_tree().create_timer(0.2).timeout
	_key_event(KEY_ESCAPE, false)
	if menu_open:
		fails.append("menu Esc did not close")
	# 10) 触摸布局:面板不遮挡默认键位;逐个键(含摇杆)可选中;被面板盖住也能拖出;摇杆可拖并保存
	layout.clear()
	_set_layout_edit(true)
	await get_tree().create_timer(0.2).timeout
	var panel_rect := layout_panel.get_global_rect()
	if panel_rect.size.y > vp3.y * 0.25:
		fails.append("layout panel too tall %s" % str(panel_rect.size))
	for b in BTNS + [JOY_BTN]:
		var bc := _btn_center(b, vp3)
		if panel_rect.grow(-4.0).has_point(bc):
			fails.append("layout panel covers %s center" % b[0])
		layout_drag = false
		_layout_pick(bc, vp3)
		if layout_sel != b[0] or not layout_drag:
			fails.append("layout pick failed for %s got %s" % [b[0], layout_sel])
		layout_drag = false
	# 把开火键放到面板背景区域下面,仍能点中并拖出来
	var fire_b: Array = BTNS[0]
	var under_panel := Vector2(panel_rect.position.x + 10.0, panel_rect.get_center().y)
	layout["fire"] = {"fx": under_panel.x / vp3.x, "fy": under_panel.y / vp3.y, "scale": 1.0, "alpha": 1.0}
	layout_drag = false
	_touch_event(5, under_panel, true)
	await get_tree().create_timer(0.1).timeout
	if layout_sel != "fire" or not layout_drag:
		fails.append("btn under layout panel not pickable sel=%s" % layout_sel)
	_drag_event(5, Vector2(vp3.x * 0.32, vp3.y * 0.45), Vector2(-100, 100))
	await get_tree().create_timer(0.1).timeout
	_touch_event(5, Vector2(vp3.x * 0.32, vp3.y * 0.45), false)
	if _btn_center(fire_b, vp3).distance_to(under_panel) < 80.0:
		fails.append("btn under panel did not drag out")
	# 摇杆拖到新位置并保存落盘
	var joy_c0 := _btn_center(JOY_BTN, vp3)
	_touch_event(6, joy_c0, true)
	await get_tree().create_timer(0.1).timeout
	if layout_sel != "joystick" or not layout_drag:
		fails.append("joystick not pickable sel=%s" % layout_sel)
	_drag_event(6, Vector2(vp3.x * 0.25, vp3.y * 0.62), Vector2(80, -60))
	await get_tree().create_timer(0.1).timeout
	_touch_event(6, Vector2(vp3.x * 0.25, vp3.y * 0.62), false)
	var joy_c1 := _btn_center(JOY_BTN, vp3)
	if joy_c1.distance_to(joy_c0) < 60.0:
		fails.append("layout drag did not move joystick %s -> %s" % [str(joy_c0), str(joy_c1)])
	_set_layout_edit(false)
	var cfgc := ConfigFile.new()
	if cfgc.load("user://movesim.cfg") != OK or not cfgc.has_section_key("layout", "fire") \
			or not cfgc.has_section_key("layout", "joystick"):
		fails.append("layout/joystick not saved to cfg")
	# 新摇杆位置在游戏中生效:按住新底座上推能移动(先回出生点防撞墙)
	player.global_position = Vector3(0, 0.1, 4)
	player.velocity = Vector3.ZERO
	yaw = 0.0
	await get_tree().create_timer(0.5).timeout
	var pos_before := player.global_position
	_touch_event(7, joy_c1, true)
	_drag_event(7, joy_c1 + Vector2(0, -60), Vector2(0, -60))
	await get_tree().create_timer(1.0).timeout
	_touch_event(7, joy_c1 + Vector2(0, -60), false)
	if player.global_position.distance_to(pos_before) < 0.5:
		fails.append("moved joystick base not effective in game")
	layout.clear()
	_save_config()
	# 10b) 开镜三方式 + 开镜按钮滑动转视角
	layout.clear()
	touch_ads_toggle = false
	touch_held.clear()
	btn_touch.clear()
	var ads_center := Vector2.ZERO
	for b in BTNS:
		if b[0] == "ads":
			ads_center = _btn_center(b, vp3)
	# 长按开镜:按住开,松开关
	ads_mode = 0
	_touch_event(8, ads_center, true)
	await get_tree().create_timer(0.5).timeout
	if ads_t < 0.5:
		fails.append("hold ads did not open ads_t=%.2f" % ads_t)
	_touch_event(8, ads_center, false)
	await get_tree().create_timer(0.6).timeout
	if ads_t > 0.4:
		fails.append("hold ads did not close on release ads_t=%.2f" % ads_t)
	# 点击开镜:点一下开,再点关
	ads_mode = 1
	_touch_event(8, ads_center, true)
	await get_tree().create_timer(0.1).timeout
	_touch_event(8, ads_center, false)
	await get_tree().create_timer(0.5).timeout
	if ads_t < 0.5:
		fails.append("click ads did not toggle on ads_t=%.2f" % ads_t)
	_touch_event(8, ads_center, true)
	await get_tree().create_timer(0.1).timeout
	_touch_event(8, ads_center, false)
	await get_tree().create_timer(0.6).timeout
	if ads_t > 0.4:
		fails.append("click ads did not toggle off ads_t=%.2f" % ads_t)
	# 混合开镜:短点切换开,长按松开关
	ads_mode = 2
	_touch_event(8, ads_center, true)
	await get_tree().create_timer(0.08).timeout
	_touch_event(8, ads_center, false)
	await get_tree().create_timer(0.5).timeout
	if ads_t < 0.5:
		fails.append("hybrid tap did not toggle on ads_t=%.2f" % ads_t)
	_touch_event(8, ads_center, true)
	await get_tree().create_timer(0.6).timeout
	_touch_event(8, ads_center, false)
	await get_tree().create_timer(0.6).timeout
	if ads_t > 0.4:
		fails.append("hybrid long-press release did not close ads_t=%.2f" % ads_t)
	# 开镜可滑动屏幕:按住开镜按钮滑动转视角(开),关掉后滑动不转
	ads_mode = 0
	ads_slide = true
	var yaw_before := yaw
	_touch_event(9, ads_center, true)
	await get_tree().create_timer(0.3).timeout
	for i in 6:
		_drag_event(9, ads_center + Vector2(i * 14.0, 0), Vector2(14, 0))
		await get_tree().create_timer(0.05).timeout
	if absf(yaw - yaw_before) < 0.05:
		fails.append("ads button slide did not turn view dyaw=%.3f" % (yaw - yaw_before))
	_touch_event(9, ads_center + Vector2(84, 0), false)
	ads_slide = false
	yaw_before = yaw
	_touch_event(9, ads_center, true)
	await get_tree().create_timer(0.3).timeout
	for i in 6:
		_drag_event(9, ads_center + Vector2(i * 14.0, 0), Vector2(14, 0))
		await get_tree().create_timer(0.05).timeout
	if absf(yaw - yaw_before) > 0.02:
		fails.append("ads slide off but view turned dyaw=%.3f" % (yaw - yaw_before))
	_touch_event(9, ads_center + Vector2(84, 0), false)
	ads_slide = true
	ads_mode = 2
	touch_ads_toggle = false
	await get_tree().create_timer(0.5).timeout
	# 11) 跳跃空中转向:向左起跳,空中拉右,水平速度方向能反转(不被惯性锁死)
	stance = 0
	yaw = 0.0
	player.global_position = Vector3(0, 0.1, 4)
	player.velocity = Vector3.ZERO
	await get_tree().create_timer(0.8).timeout
	var air_y0 := player.global_position.y
	# 用触摸摇杆路径测:摇杆拉左起跳,空中突然拉右
	var vp_air := get_viewport().get_visible_rect().size
	var joy_home_air := _btn_center(JOY_BTN, vp_air)
	var jump_c_air := Vector2.ZERO
	for b in BTNS:
		if b[0] == "jump":
			jump_c_air = _btn_center(b, vp_air)
	_touch_event(5, joy_home_air + Vector2(-60, 0), true)
	_drag_event(5, joy_home_air + Vector2(-68, 0), Vector2(-8, 0))
	await get_tree().create_timer(0.5).timeout
	_touch_event(6, jump_c_air, true)
	await get_tree().create_timer(0.15).timeout
	_touch_event(6, jump_c_air, false)
	var vx_left := player.velocity.x
	_drag_event(5, joy_home_air + Vector2(68, 0), Vector2(136, 0))
	await get_tree().create_timer(0.3).timeout
	var vx_right := player.velocity.x
	var air_h := player.global_position.y - air_y0
	_touch_event(5, joy_home_air + Vector2(68, 0), false)
	if vx_left > -1.0:
		fails.append("air steer setup vx_left %.2f" % vx_left)
	if vx_right < vx_left + 0.4 or vx_right > 0.6:
		fails.append("air inertia wrong: should decelerate not reverse vx %.2f -> %.2f" % [vx_left, vx_right])
	if air_h < 0.05:
		fails.append("air steer sampled after landing h=%.2f" % air_h)
	await get_tree().create_timer(0.8).timeout
	# 还原默认绑定并保存,避免污染存档
	bindings = _default_bindings()
	_save_config()
	var sp_stand := _spread_for(0.0, true, 0.0, 0.0)
	var sp_walk := _spread_for(4.2, true, 0.0, 0.0)
	var sp_jump := _spread_for(4.2, false, 0.0, 0.0)
	var sp_ads := _spread_for(4.2, true, 1.0, 0.0)
	if not (sp_stand < sp_walk and sp_walk < sp_jump and sp_ads < sp_stand * 0.5):
		fails.append("spread states stand=%.4f walk=%.4f jump=%.4f ads=%.4f" % [sp_stand, sp_walk, sp_jump, sp_ads])
	_equip_gun(4)
	if gun_idx != 4 or knife_root == null:
		fails.append("knife equip failed")
	_swing_knife()
	if swing_t <= 0.0:
		fails.append("knife swing failed")
	# 11b) 0.1.25 阵容:HK416(idx0)/MK416(idx1,原 vanguard 改名)/SCAR-H/AK-47/M9刀(idx4)
	var roster_names := ["HK416", "MK416", "SCAR-H", "AK-47", "M9刺刀"]
	var roster_ids := ["hk416", "vanguard", "reaver", "ak47", "knife"]
	if GUNS.size() != 5:
		fails.append("roster size %d" % GUNS.size())
	for i in mini(GUNS.size(), 5):
		if str(GUNS[i].name) != roster_names[i] or str(GUNS[i].id) != roster_ids[i]:
			fails.append("roster[%d]=%s/%s" % [i, str(GUNS[i].name), str(GUNS[i].id)])
	for i in 4:
		_equip_gun(i)
		if gun_idx != i or gun_model == null or ammo != int(GUNS[i].mag):
			fails.append("equip gun %d failed idx=%d ammo=%d" % [i, gun_idx, ammo])
	_equip_gun(0)
	if ammo != 40 or gun_model.find_child("mb_barrel", true, false) == null \
			or gun_model.find_child("qm_body", true, false) == null \
			or gun_model.find_child("vf_post", true, false) == null:
		fails.append("hk416 parts missing ammo=%d" % ammo)
	var hk_barrel := gun_model.find_child("barrel", true, false) as MeshInstance3D
	if hk_barrel == null or hk_barrel.transparency < 0.99:
		fails.append("hk416 original barrel not hidden")
	_equip_gun(1)
	if gun_model.find_child("mb_barrel", true, false) != null:
		fails.append("mk416 should not have hk416 barrel")
	_equip_gun(0)
	# 12) 背包(GLoot v2.4.13):占格/旋转/放不下拒绝/堆叠合并/拖拽/B键开关/丢弃拾取/存档往返
	var bp_snapshot := JSON.stringify(bp_inv.serialize())
	var bp_dropped_snapshot := _bp_serialize_dropped()
	_bp_reset_initial()
	_save_config()
	if bp_inv.size != Vector2i(6, 7) or bp_inv.get_item_count() != 17:
		fails.append("backpack initial size/count %s %d" % [str(bp_inv.size), bp_inv.get_item_count()])
	var vest_item = bp_inv.get_item_by_id("vest")
	if vest_item == null or bp_inv.get_item_size(vest_item) != Vector2i(2, 3):
		fails.append("vest not 2x3")
	var scope_item = bp_inv.get_item_by_id("att_scope4x")
	if scope_item == null or str(scope_item.get_property("slot_type", "")) != "optic":
		fails.append("scope slot_type metadata missing")
	# 旋转:四倍镜 2x1 -> 拖到空位并旋转成 1x2,再转回原位
	if not _bp_try_move(scope_item, Vector2i(2, 5), true) or bp_inv.get_item_size(scope_item) != Vector2i(1, 2) \
			or bp_inv.get_item_position(scope_item) != Vector2i(2, 5):
		fails.append("scope rotate-move failed size=%s pos=%s" % [str(bp_inv.get_item_size(scope_item)), str(bp_inv.get_item_position(scope_item))])
	if not _bp_try_move(scope_item, Vector2i(2, 2), false) or bp_inv.get_item_size(scope_item) != Vector2i(2, 1):
		fails.append("scope rotate back failed")
	# 放不下拒绝:急救包往战术背心位置放,必须拒绝且位置不变
	var med_item = bp_inv.get_item_by_id("medkit")
	if _bp_try_move(med_item, Vector2i(0, 0), false) or bp_inv.get_item_position(med_item) != Vector2i(2, 0):
		fails.append("occupied cell not rejected")
	if _bp_try_move(med_item, Vector2i(5, 6), false):
		fails.append("out of bounds not rejected")
	# 堆叠合并:两堆 5.56(40+25)拖到一起变一堆 65
	var ammo_stacks: Array = bp_inv.get_items_by_id("ammo_556")
	if ammo_stacks.size() != 2:
		fails.append("ammo_556 stacks %d" % ammo_stacks.size())
	else:
		var dst_ammo = ammo_stacks[0]
		var src_ammo = ammo_stacks[1]
		if not _bp_try_move(src_ammo, bp_inv.get_item_position(dst_ammo), false):
			fails.append("ammo merge failed")
		elif bp_inv.get_items_by_id("ammo_556").size() != 1 or _bp_stack(dst_ammo) != 65:
			fails.append("ammo merge result stacks=%d size=%d" % [bp_inv.get_items_by_id("ammo_556").size(), _bp_stack(dst_ammo)])
	# B 键打开 + 指针拖拽绷带到右下空位 + B 关闭,关闭后层不吞触摸
	_key_event(KEY_B, true)
	await get_tree().create_timer(0.15).timeout
	_key_event(KEY_B, false)
	if not bp_open or not bp_canvas.visible:
		fails.append("B did not open backpack")
	var bpg := _bp_geom(get_viewport().get_visible_rect().size)
	var bandage_item = bp_inv.get_item_by_id("bandage")
	var bandage_center: Vector2 = _bp_item_px_rect(bandage_item, bpg).get_center()
	var target_center: Vector2 = bpg.origin + Vector2(5.5, 6.5) * bpg.cell
	_bp_pointer_down(bandage_center)
	_bp_pointer_move((bandage_center + target_center) * 0.5)
	_bp_pointer_move(target_center)
	_bp_pointer_up(target_center)
	if bp_inv.get_item_position(bandage_item) != Vector2i(5, 6):
		fails.append("drag bandage failed pos=%s" % str(bp_inv.get_item_position(bandage_item)))
	_key_event(KEY_B, true)
	await get_tree().create_timer(0.15).timeout
	_key_event(KEY_B, false)
	if bp_open or bp_canvas.visible or bp_canvas.mouse_filter != Control.MOUSE_FILTER_IGNORE:
		fails.append("backpack close/mouse_filter audit failed")
	# 关背包后第一次鼠标点击只重新捕获不开火,第二次正常开火
	ammo = 30
	before = shots_fired
	_mouse_event(MOUSE_BUTTON_LEFT, true)
	await get_tree().create_timer(0.4).timeout
	_mouse_event(MOUSE_BUTTON_LEFT, false)
	await get_tree().create_timer(0.1).timeout
	if shots_fired != before:
		fails.append("recapture click fired")
	_mouse_event(MOUSE_BUTTON_LEFT, true)
	await get_tree().create_timer(0.5).timeout
	_mouse_event(MOUSE_BUTTON_LEFT, false)
	await get_tree().create_timer(0.1).timeout
	if shots_fired <= before:
		fails.append("fire after backpack close failed")
	# 丢弃到脚边:走过去不自动拾取,靠近出现按钮,手动拾取才进包
	var ruby_item = bp_inv.get_item_by_id("ruby")
	_bp_drop_item(ruby_item)
	if bp_inv.has_item(ruby_item) or bp_dropped.is_empty():
		fails.append("drop ruby failed")
	else:
		var drop_node: Node3D = bp_dropped[bp_dropped.size() - 1].node
		player.global_position = Vector3(drop_node.global_position.x, 0.1, drop_node.global_position.z)
		player.velocity = Vector3.ZERO
		await get_tree().create_timer(0.4).timeout
		if bp_inv.get_item_by_id("ruby") != null:
			fails.append("auto pickup still on")
		_bp_update_nearby()
		if bp_near.is_empty():
			fails.append("nearby pickup button missing")
		_bp_pickup_nearest()
		if bp_inv.get_item_by_id("ruby") == null:
			fails.append("manual pickup ruby failed")
	# 改枪:换瞄具保存 + 每枪独立
	gun_optics["ak47"] = "acog"
	gun_optics["vanguard"] = "holo_sight"
	gun_optics["hk416"] = "holo_sight"
	_save_config()
	var cfg_gs := ConfigFile.new()
	if cfg_gs.load("user://movesim.cfg") != OK or str(cfg_gs.get_value("gunsmith", "ak47", "")) != "acog" \
			or str(cfg_gs.get_value("gunsmith", "vanguard", "")) != "holo_sight" \
			or str(cfg_gs.get_value("gunsmith", "hk416", "")) != "holo_sight":
		fails.append("gunsmith optic save failed")
	gun_optics["ak47"] = "none"
	gun_optics["vanguard"] = "red_dot"
	gun_optics["hk416"] = "red_dot"
	_save_config()
	# GLoot 序列化往返 + 存档文件含背包数据
	var tmp_inv = BPInvScript.new()
	add_child(tmp_inv)
	if not tmp_inv.deserialize(JSON.parse_string(JSON.stringify(bp_inv.serialize()))) \
			or tmp_inv.get_item_count() != bp_inv.get_item_count() or tmp_inv.size != Vector2i(6, 7):
		fails.append("gloot serialize roundtrip failed")
	tmp_inv.queue_free()
	var cfg_bp := ConfigFile.new()
	if cfg_bp.load("user://movesim.cfg") != OK or not cfg_bp.has_section_key("backpack", "data"):
		fails.append("backpack not in save cfg")
	# 恢复测试前背包/掉落物,不污染存档
	bp_inv.deserialize(JSON.parse_string(bp_snapshot))
	for entry in bp_dropped:
		if is_instance_valid(entry.node):
			entry.node.queue_free()
		if is_instance_valid(entry.item):
			entry.item.queue_free()
	bp_dropped.clear()
	bp_dropped_raw = bp_dropped_snapshot
	_bp_load_dropped()
	bp_selected = null
	_save_config()
	print("KEYTEST shots=%d fails=%s" % [shots_fired, str(fails)])
	print("KEYTEST PASS" if fails.is_empty() else "KEYTEST FAIL")
	get_tree().quit()

func _touch_event(idx: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = idx
	e.position = pos
	e.pressed = pressed
	Input.parse_input_event(e)

func _drag_event(idx: int, pos: Vector2, rel: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = idx
	e.position = pos
	e.relative = rel
	Input.parse_input_event(e)
