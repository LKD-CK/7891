extends Node3D
## 移动模拟器 MoveSim 0.1.18
## 0.1.18: SCAR开镜贴图(隐藏枪手大模型,全屏红点贴图等比适配,开火视角抖动+贴图同步微抖)
## 0.1.17: 脚步音效重上,每种7-8段不同步段随机不重复;0.1.16: 四枪 SCAR/AUG/AKM(长枪管木护木)/AKS-74U(短枪管保留)+刀;后坐力 AKM最大 74U次之 SCAR居中 AUG最小
## 0.1.14: 逐枪瞄具按参考 SCAR开放式红点/AUG四倍大圆镜筒十字红点/AK机瞄左手扶护木
## 0.1.13: AK开镜按和平精英参考(机匣导轨下中延伸/照门大准星居中,Ayush整套开镜不再藏枪),袖子缩小,后坐力加强(枪口上跳+相机上抬连发累积停火回正)
## 0.1.12: 持刀姿态重做(对标暗区式右手握柄+刀身左前斜出)
## 0.1.10(手模): 手模位置/比例/左手姿态/开镜缩放重调,减少穿模与巨手
## 0.1.10: 疾跑持枪改为标准 FPS 姿态(枪适度下沉+枪口略朝左前下,不再横置右半屏)
## 0.1.9: 合并左手按枪数据驱动(lh_swing/lh_ads_swing/疾跑收手),开镜隐手臂/枪缩小后移/Ayush 缩小
## 单独游戏:手模套现成动画(GDQuest/Ayush 整套 AK),不再自写 IK 拧手。原生安卓键鼠 + 自定义绑定 + 真实视角摇晃 + 触摸。
## raidpoint 只借鉴设计思路(数据驱动武器表/ADS 与腰射灵敏度分开),代码全部自写。

const VERSION := "0.1.19"

# ---------- 数据驱动武器表 ----------
# lh_swing / lh_ads_swing: 左上臂额外旋转(度),按枪调左手扶护木(Grok 版合并)
const GUNS := [
	{"name": "SCAR-L", "path": "res://assets/models/scar/scar.glb", "scale": 0.0626, "rot_y": 0.0,
		"off": Vector3(0, 0.02, -0.10), "sight_y": 0.085, "lh_z": -0.36,
		"ads": Vector3(0.0, -0.155, -0.54), "ads_fov": 62.0, "reddot": true, "ads_scale": 0.82,
		"lh_swing": Vector3(5, -6, -38), "lh_ads_swing": Vector3(10, -12, -22),
		"rpm": 625.0, "mag": 30, "kick": 0.58},
	{"name": "AUG A3", "path": "res://assets/models/aug/aug.glb", "scale": 0.093, "rot_y": 0.0,
		"off": Vector3(0, 0.0, -0.02), "sight_y": 0.11, "lh_z": -0.28,
		"ads": Vector3(0.0, -0.095, -0.52), "ads_fov": 38.0, "optic": true, "ads_scale": 0.88,
		"lh_swing": Vector3(3, -4, -34), "lh_ads_swing": Vector3(8, -10, -20),
		"rpm": 680.0, "mag": 30, "kick": 0.38},
	{"name": "AKM", "path": "res://assets/models/ak74u/ak74u.glb", "scale": 0.0655, "rot_y": 180.0,
		"off": Vector3(0, 0.03, 0.02), "sight_y": 0.07, "lh_z": -0.26,
		"ads": Vector3(0.0, -0.105, -0.40), "ads_fov": 52.0, "ads_scale": 1.08,
		"lh_swing": Vector3(6, 0, -40), "lh_ads_swing": Vector3(12, -8, -24),
		"rpm": 600.0, "mag": 30, "kick": 0.95},
	{"name": "AKS-74U", "path": "res://assets/models/ak74u/ak74u.glb", "scale": 0.0655, "rot_y": 180.0,
		"off": Vector3(0, 0.03, 0.02), "sight_y": 0.07, "lh_z": -0.26,
		"ads": Vector3(0.0, -0.105, -0.40), "ads_fov": 52.0, "ads_scale": 1.08,
		"lh_swing": Vector3(6, 0, -40), "lh_ads_swing": Vector3(12, -8, -24),
		"rpm": 700.0, "mag": 30, "kick": 0.78},
	{"name": "M9刺刀", "path": "", "scale": 1.0, "rot_y": 0.0, "knife": true,
		"off": Vector3(0, 0, 0), "sight_y": 0.0, "lh_z": -0.20,
		"ads": Vector3(0.12, -0.14, -0.36), "ads_fov": 75.0, "ads_scale": 1.0,
		"lh_swing": Vector3(-8, 25, -12), "lh_ads_swing": Vector3(-8, 25, -12),
		"rpm": 130.0, "mag": 0, "kick": 0.0},
]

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
	["menu", "绑定/设置", "key", KEY_ESCAPE],
]

var bindings := {}          # action -> {"kind":..., "code":int}
var hand_model := 0  # 0=GDQuest现成动画 1=Ayush整套AK(手+枪一体) 2=无手模;旧IK手模已删除(拧手)
const HAND_NAMES := ["手模1 GDQuest", "手模2 Ayush整套AK", "无手模"]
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
var ads_overlay: TextureRect  # SCAR开镜贴图(红点正中心2400x1350)
var gdquest_root: Node3D
var gdquest_anim: AnimationPlayer
var ayush_root: Node3D
var ayush_anim: AnimationPlayer
var hand_anim_state := ""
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
# 手模(《黑域》现有素材,raidpoint 无手模):双骨 IK + 手指卷曲,手跟枪一起摇晃
var arms_root: Node3D
var skeleton: Skeleton3D
var bone_idx := {}
var bone_rest_rot := {}
var bone_rest_basis := {}
var rh_target: Node3D
var lh_target: Node3D
var curl_cur := {"L": [38.0, 46.0, 52.0, 58.0, 12.0], "R": [68.0, 138.0, 148.0, 156.0, 46.0]}

var yaw := 0.0
var pitch := 0.0
var vel_y := 0.0
var jump_buffer := 0.0
var coyote := 0.0
var reload_total := 2.2
var reload_mag: MeshInstance3D
var knife_root: Node3D
var scope_model: Node3D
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
var ads_overlay_on := true  # 开镜贴图:开=SCAR贴图开镜 关=模型红点开镜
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
	_equip_gun(0)
	_start_ambient()
	if shot_mode == "bind":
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
	if menu_open or layout_edit or shot_mode != "" or simtest or keytest:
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
		if cfg.has_section_key("set", "hand3"):
			hand_model = clampi(int(cfg.get_value("set", "hand3", 0)), 0, 2)
		elif cfg.has_section_key("set", "hand2"):
			# 旧档迁移:0黑域IK/1GDQuest->0, 2Ayush->1, 3无->2
			hand_model = [0, 0, 1, 2][clampi(int(cfg.get_value("set", "hand2", 0)), 0, 3)]
		else:
			hand_model = 2 if int(cfg.get_value("set", "hand", 0)) == 1 else 0
		sprint_dist = clampf(float(cfg.get_value("set", "sprint_dist", 110.0)), 60.0, 220.0)
		mouse_mode_opt = clampi(int(cfg.get_value("set", "mouse_mode", 0)), 0, 1)
		ads_mode = clampi(int(cfg.get_value("set", "ads_mode", 2)), 0, 2)
		ads_overlay_on = bool(cfg.get_value("set", "ads_overlay", true))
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

func _save_config() -> void:
	var cfg := ConfigFile.new()
	for act in bindings:
		cfg.set_value("bind", act, "%s:%d" % [bindings[act].kind, int(bindings[act].code)])
	cfg.set_value("set", "sway", sway_amount)
	cfg.set_value("set", "sens", mouse_sens)
	cfg.set_value("set", "hand3", hand_model)
	cfg.set_value("set", "sprint_dist", sprint_dist)
	cfg.set_value("set", "mouse_mode", mouse_mode_opt)
	cfg.set_value("set", "ads_mode", ads_mode)
	cfg.set_value("set", "ads_overlay", ads_overlay_on)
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

	# 手部目标(枪根坐标系):右手握把、左手护木(每枪 lh_z 不同)
	rh_target = Node3D.new()
	rh_target.position = Vector3(0.01, -0.015, 0.02)
	rh_target.transform.basis = _hand_basis(Vector3(0.85, -0.35, 0.25), Vector3(0.1, -0.55, -0.82))
	gun_root.add_child(rh_target)
	lh_target = Node3D.new()
	lh_target.position = Vector3(-0.02, -0.045, -0.44)
	lh_target.transform.basis = _hand_basis(Vector3(-0.25, 0.92, 0.15), Vector3(0.85, 0.1, -0.45))
	gun_root.add_child(lh_target)
	# 0.1.2:删除自写 IK 手模(手腕手指拧成麻花),只套现成动画
	_build_github_arms()

	# 换弹用复刻弹匣(原枪模弹匣无独立节点,左手拔/插时用它表现分离)
	reload_mag = MeshInstance3D.new()
	var mm := BoxMesh.new()
	mm.size = Vector3(0.035, 0.16, 0.07)
	mm.material = _mat(Color(0.12, 0.12, 0.13), 0.6, 0.3)
	reload_mag.mesh = mm
	reload_mag.visible = false
	gun_root.add_child(reload_mag)

func _build_github_arms() -> void:
	# 手模1:GDQuest godot-4-FPS-arms,素材 CC-BY-NC-SA 4.0(署名见设置页)
	var gscene := load("res://assets/models/gdquest_arms/fps_arms.glb") as PackedScene
	if gscene:
		gdquest_root = gscene.instantiate() as Node3D
		# 手相对枪根:略后、略下,缩小到与枪模匹配,减少巨掌穿模
		gdquest_root.position = Vector3(0.04, -0.028, -0.06)
		gdquest_root.rotation_degrees = Vector3(4, 0, 0)
		gdquest_root.scale = Vector3.ONE * 0.31
		gun_root.add_child(gdquest_root)
		var aps := gdquest_root.find_children("*", "AnimationPlayer", true, false)
		gdquest_anim = aps[0] if aps.size() > 0 else null
		if gdquest_anim:
			# 手动推进动画,之后再叠左上臂前摆,否则动画每帧覆盖骨骼偏移
			gdquest_anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		# 顶点色重映射:皮肤偏暖、战术手套深灰、袖子军绿;略加对比避免一团糊
		var gsh := Shader.new()
		gsh.code = """shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, cull_back;
void fragment() {
	vec3 c = COLOR.rgb;
	vec3 skin = vec3(0.72, 0.52, 0.40);
	vec3 glove = vec3(0.10, 0.11, 0.10);
	vec3 sleeve = vec3(0.28, 0.30, 0.24);
	vec3 alb = sleeve;
	float rough = 0.72;
	if (c.r > c.g + 0.05 && c.r > c.b + 0.05) {
		alb = skin;
		rough = 0.68;
	} else if (c.b >= c.r && c.b > c.g) {
		alb = glove;
		rough = 0.88;
	}
	ALBEDO = alb;
	ROUGHNESS = rough;
	METALLIC = 0.0;
}"""
		var gmat := ShaderMaterial.new()
		gmat.shader = gsh
		for mi in gdquest_root.find_children("*", "MeshInstance3D", true, false):
			mi.layers = 2
			mi.material_override = gmat
			mi.extra_cull_margin = 16384.0
			mi.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
	# 手模2:Ayush FPS-Arms-3D / Cransh "FPS AK-74m animations" CC-BY-4.0
	# 整套使用:手+AK+弹匣一体原动画,不拆不藏,握持以原动画为准
	var ascene := load("res://assets/models/ayush_arms/scene.gltf") as PackedScene
	if ascene:
		ayush_root = ascene.instantiate() as Node3D
		ayush_root.position = Vector3(0.07, -0.11, -0.13)
		ayush_root.rotation_degrees = Vector3(2, 180, 0)
		ayush_root.scale = Vector3.ONE * 0.24
		gun_root.add_child(ayush_root)
		var aps2 := ayush_root.find_children("*", "AnimationPlayer", true, false)
		ayush_anim = aps2[0] if aps2.size() > 0 else null
		for mi in ayush_root.find_children("*", "MeshInstance3D", true, false):
			mi.layers = 2
			mi.extra_cull_margin = 16384.0
			mi.custom_aabb = AABB(Vector3(-300, -300, -300), Vector3(600, 600, 600))
	_apply_hand_visibility()

func _apply_hand_visibility() -> void:
	var is_knife: bool = GUNS[gun_idx].get("knife", false)
	if gdquest_root:
		gdquest_root.visible = hand_model == 0 or is_knife or (hand_model == 1 and gun_idx != 2)
	if ayush_root:
		ayush_root.visible = hand_model == 1 and gun_idx == 2 and not is_knife
	if gun_model:
		gun_model.visible = is_knife or not (hand_model == 1 and gun_idx == 2)
	hand_anim_state = ""

func _play_hand_anim(state: String) -> void:
	if state == hand_anim_state:
		return
	hand_anim_state = state
	if gdquest_anim and hand_model != 2 and not (hand_model == 1 and gun_idx == 2):
		var map := {"idle": "Idle", "walk": "Walk", "run": "Walk", "fire": "Fire", "reload": "ReloadMag"}
		var an: String = map.get(state, "Idle")
		if gdquest_anim.has_animation(an):
			gdquest_anim.speed_scale = 1.6 if state == "run" else (0.55 if state == "reload" else 1.0)
			gdquest_anim.play(an, 0.12)
	elif hand_model == 1 and gun_idx == 2 and ayush_anim:
		var map2 := {"idle": "Rig|AK_Idle", "walk": "Rig|AK_Walk", "run": "Rig|AK_Run",
			"fire": "Rig|AK_Shot", "reload": "Rig|AK_Reload"}
		var an2: String = map2.get(state, "Rig|AK_Idle")
		if ayush_anim.has_animation(an2):
			ayush_anim.speed_scale = 0.6 if state == "reload" else 1.0
			ayush_anim.play(an2, 0.12)

var gdquest_skel: Skeleton3D
var left_arm_bone := -1
func _apply_left_arm_swing() -> void:
	if gdquest_root == null or hand_model == 2 or (hand_model == 1 and gun_idx == 2):
		return  # GDQuest 手可见时才摆左臂(Ayush 整套 AK 时不叠加)
	if gdquest_skel == null:
		var sks := gdquest_root.find_children("*", "Skeleton3D", true, false)
		if sks.is_empty():
			return
		gdquest_skel = sks[0]
		left_arm_bone = gdquest_skel.find_bone("DEF-upper_arm.L")
	if left_arm_bone < 0:
		return
	if gdquest_anim:
		gdquest_anim.advance(get_physics_process_delta_time())
	# 按枪/刀数据驱动左臂;持刀时左手前伸开掌(参考暗区),不按扶护木拧
	var cfg: Dictionary = GUNS[gun_idx]
	var hip_sw: Vector3 = cfg.get("lh_swing", Vector3(0, 0, -38))
	var ads_sw: Vector3 = cfg.get("lh_ads_swing", hip_sw)
	var ae := ads_t * ads_t * (3.0 - 2.0 * ads_t)
	var deg: Vector3 = hip_sw.lerp(ads_sw, ae)
	if cfg.get("knife", false):
		deg = Vector3(-10, 28, -8)  # 持刀:左臂略前伸、外展
	else:
		deg = deg.lerp(Vector3(8, 6, -14), sprint_t)
	var q := Quaternion(Vector3.RIGHT, deg_to_rad(deg.x)) * Quaternion(Vector3.UP, deg_to_rad(deg.y)) * Quaternion(Vector3.BACK, deg_to_rad(deg.z))
	gdquest_skel.set_bone_pose_rotation(left_arm_bone, gdquest_skel.get_bone_pose_rotation(left_arm_bone) * q)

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

var akm_parts: Node3D
func _build_akm_parts() -> void:
	# AKM 化:只加长枪管+斜口制退器+准星座,不加木方块;原模型材质加暖木色调
	if akm_parts:
		akm_parts.queue_free()
	akm_parts = Node3D.new()
	gun_root.add_child(akm_parts)
	var steel := Color(0.08, 0.085, 0.09)
	# 长枪管
	var barrel := MeshInstance3D.new()
	var bc := CylinderMesh.new()
	bc.top_radius = 0.011
	bc.bottom_radius = 0.013
	bc.height = 0.42
	bc.material = _mat(steel, 0.45, 0.7)
	barrel.mesh = bc
	barrel.position = Vector3(0, 0.055, -0.66)
	barrel.rotation_degrees = Vector3(90, 0, 0)
	akm_parts.add_child(barrel)
	# 斜口制退器
	var brake := MeshInstance3D.new()
	var brc := CylinderMesh.new()
	brc.top_radius = 0.017
	brc.bottom_radius = 0.015
	brc.height = 0.07
	brc.material = _mat(steel, 0.4, 0.7)
	brake.mesh = brc
	brake.position = Vector3(0, 0.055, -0.89)
	brake.rotation_degrees = Vector3(90, 0, 18)
	akm_parts.add_child(brake)
	# 准星座
	_box(akm_parts, Vector3(0, 0.085, -0.80), Vector3(0.012, 0.05, 0.02), steel, false)
	# 原枪模材质暖木色调(保留贴图,不叠方块护木/枪托)
	if gun_model:
		for mi in gun_model.find_children("*", "MeshInstance3D", true, false):
			var m: Material = mi.get_active_material(0)
			if m is StandardMaterial3D:
				var dup: StandardMaterial3D = m.duplicate()
				dup.albedo_color = Color(1.25, 0.88, 0.62)
				mi.material_override = dup
	for mi in akm_parts.find_children("*", "MeshInstance3D", true, false):
		mi.layers = 2

func _equip_gun(idx: int) -> void:
	reload_gen += 1  # 切枪取消未播完的换弹音效段
	gun_idx = wrapi(idx, 0, GUNS.size())
	if gun_model:
		gun_model.queue_free()
	if akm_parts:
		akm_parts.queue_free()
		akm_parts = null
	knife_root = null
	swing_t = 0.0
	var cfg: Dictionary = GUNS[gun_idx]
	if cfg.get("knife", false):
		gun_model = _build_m9_knife()  # CC0 刺刀模型 + 程序细节(血槽/锯齿/环)
	else:
		var scene := load(cfg.path) as PackedScene
		gun_model = scene.instantiate() as Node3D
		gun_model.scale = Vector3.ONE * float(cfg.scale)
		gun_model.rotation_degrees = Vector3(0, float(cfg.rot_y), 0)
		gun_model.position = cfg.off
	gun_root.add_child(gun_model)
	if scope_model:
		scope_model.queue_free()
		scope_model = null
	if gun_idx == 0:
		# CC0 瞄准镜(Quaternius scope-2,经 shooter-asset-library)装 SCAR 导轨,开镜用镜内画面
		var sscene := load("res://assets/models/cc0/scope.glb") as PackedScene
		if sscene:
			scope_model = sscene.instantiate() as Node3D
			scope_model.scale = Vector3.ONE * 0.092
			scope_model.rotation_degrees = Vector3(0, 90, 0)
			scope_model.position = Vector3(0, 0.125, -0.36)
			gun_root.add_child(scope_model)
			for mi in scope_model.find_children("*", "MeshInstance3D", true, false):
				mi.layers = 2
	for mi in gun_model.find_children("*", "MeshInstance3D", true, false):
		mi.layers = 2
	if gun_idx == 2:
		_build_akm_parts()
	gun_model.visible = cfg.get("knife", false) or not (hand_model == 1 and gun_idx == 2)
	_apply_hand_visibility()
	muzzle.position = Vector3(0, float(cfg.sight_y) - 0.02, -0.72)
	if lh_target:
		lh_target.position = Vector3(-0.02, -0.045, float(cfg.lh_z) - 0.14)
	ammo = int(cfg.mag)
	reloading = 0.0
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
	ads_overlay = TextureRect.new()
	ads_overlay.texture = load("res://assets/ui/red-dot-ads-overlay.png")
	ads_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ads_overlay.stretch_mode = TextureRect.STRETCH_SCALE
	ads_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ads_overlay.visible = false
	layer.add_child(ads_overlay)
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
	hint.text = "键鼠:WASD+鼠标 | Esc 设置(内含触摸按键布局)"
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
	"joystick": "摇杆"}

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
			var d := minf(vp.x, vp.y) * 0.94
			scope_rect.position = (vp - Vector2(d, d)) * 0.5
			scope_rect.size = Vector2(d, d)
			scope_rect.modulate.a = clampf((ads_t - 0.55) / 0.45, 0.0, 1.0)
	if on and scope_cam and camera:
		scope_cam.global_transform = camera.global_transform
		scope_cam.fov = lerpf(fov_base, 38.0, ads_t)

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
	hud.draw_arc(c, r + 10.0, 0, TAU, 96, Color(0.015, 0.015, 0.018, 0.99 * a), 58.0)
	for i in 48:
		var a0 := TAU * i / 48.0
		var shade := 0.10 + 0.16 * maxf(cos(a0 + 2.35), 0.0)  # 左上受光
		hud.draw_arc(c, r - 2.0, a0, a0 + TAU / 48.0 + 0.01, 4, Color(shade, shade * 1.04, shade * 1.12, 0.98 * a), 34.0)
	hud.draw_arc(c, r - 20.0, 0, TAU, 96, Color(0.42, 0.46, 0.50, 0.85 * a), 3.0)
	hud.draw_arc(c, r - 24.0, 0, TAU, 96, Color(0.02, 0.03, 0.035, 0.9 * a), 5.0)
	hud.draw_arc(c, r + 24.0, PI * 0.95, PI * 1.55, 32, Color(0.65, 0.70, 0.76, 0.55 * a), 4.0)
	# 镜框螺丝与倍率刻字
	for ang in [0.65, 2.45, 3.75, 5.55]:
		var sp := c + Vector2(cos(ang), sin(ang)) * (r + 2.0)
		hud.draw_circle(sp, 6.0, Color(0.30, 0.32, 0.35, 0.95 * a))
		hud.draw_line(sp + Vector2(-4, 0), sp + Vector2(4, 0), Color(0.06, 0.06, 0.07, a), 2.0)
	hud.draw_string(font, c + Vector2(-24, r - 34), "4×", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.75, 0.78, 0.80, 0.9 * a))
	# 镜片反光:左上弧形高光 + 右下淡青反光
	hud.draw_arc(c, r - 42.0, PI * 0.92, PI * 1.42, 40, Color(0.85, 0.95, 1.0, 0.20 * a), 16.0)
	hud.draw_arc(c, r - 58.0, PI * 0.05, PI * 0.38, 32, Color(0.45, 0.85, 0.90, 0.10 * a), 22.0)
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

func _draw_iron_sight(c: Vector2, vp: Vector2, a: float) -> void:
	# 机瞄精致化:金属照门双翼+准星柱清晰居中,叠在枪模瞄具上强化轮廓(枪模不动)
	var u := vp.y / 720.0
	var dark := Color(0.04, 0.045, 0.05, 0.92 * a)
	var metal := Color(0.34, 0.37, 0.40, 0.9 * a)
	var hi := Color(0.72, 0.76, 0.80, 0.85 * a)
	# 照门:左右双翼向中心收,内侧倒角高光
	for dir in [-1.0, 1.0]:
		hud.draw_colored_polygon(PackedVector2Array([
			c + Vector2(dir * 40 * u, 104 * u), c + Vector2(dir * 30 * u, 18 * u),
			c + Vector2(dir * 34 * u, 58 * u), c + Vector2(dir * 76 * u, 104 * u)]), dark)
		hud.draw_line(c + Vector2(dir * 34 * u, 58 * u), c + Vector2(dir * 30 * u, 18 * u), hi, 2.5 * u)
		hud.draw_line(c + Vector2(dir * 40 * u, 104 * u), c + Vector2(dir * 76 * u, 104 * u), metal, 3.0 * u)
	# 准星柱:细柱+尖顶+护圈弧,正对中心
	hud.draw_rect(Rect2(c + Vector2(-2.2 * u, -34 * u), Vector2(4.4 * u, 52 * u)), dark)
	hud.draw_line(c + Vector2(-2.2 * u, -34 * u), c + Vector2(-2.2 * u, 18 * u), hi, 1.6 * u)
	hud.draw_colored_polygon(PackedVector2Array([
		c + Vector2(-4 * u, -30 * u), c + Vector2(0, -42 * u), c + Vector2(4 * u, -30 * u)]), dark)
	hud.draw_arc(c + Vector2(0, 6 * u), 30 * u, PI * 1.08, PI * 1.92, 28, dark, 5.0 * u)
	hud.draw_arc(c + Vector2(0, 6 * u), 30 * u, PI * 1.15, PI * 1.55, 16, hi, 1.8 * u)


func _draw_reddot(c: Vector2, vp: Vector2, a: float) -> void:
	# 开放式红点(借鉴 godot-reflex-sight 视差思路自研):细圆角框+透明镜片微反光+小亮红点+镜座贴导轨
	var u := vp.y / 720.0
	var w := 156.0 * u
	var h := 138.0 * u
	var top := c.y - h * 0.5
	# 镜片:极淡青色透明+斜向反光带
	hud.draw_rect(Rect2(c - Vector2(w, h) * 0.42, Vector2(w, h) * 0.84), Color(0.55, 0.85, 0.9, 0.05 * a))
	hud.draw_colored_polygon(PackedVector2Array([c + Vector2(-w*0.30, -h*0.40), c + Vector2(-w*0.05, -h*0.40), c + Vector2(-w*0.32, h*0.40), c + Vector2(-w*0.42, h*0.40)]), Color(0.9, 0.97, 1.0, 0.07 * a))
	# 细框:上下横梁+两侧立柱,圆角用弧补
	var fc := Color(0.04, 0.045, 0.05, 0.96 * a)
	hud.draw_line(c + Vector2(-w*0.5, -h*0.5), c + Vector2(w*0.5, -h*0.5), fc, 9.0 * u)
	hud.draw_line(c + Vector2(-w*0.5, h*0.5), c + Vector2(w*0.5, h*0.5), fc, 11.0 * u)
	hud.draw_line(c + Vector2(-w*0.5, -h*0.5), c + Vector2(-w*0.5, h*0.5), fc, 8.0 * u)
	hud.draw_line(c + Vector2(w*0.5, -h*0.5), c + Vector2(w*0.5, h*0.5), fc, 8.0 * u)
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			hud.draw_circle(c + Vector2(sx * w * 0.5, sy * h * 0.5), 5.0 * u, fc)
	# 框内缘高光
	hud.draw_rect(Rect2(c - Vector2(w, h) * 0.44, Vector2(w, h) * 0.88), Color(0.6, 0.65, 0.68, 0.35 * a), false, 1.5 * u)
	# 镜座+旋钮
	hud.draw_colored_polygon(PackedVector2Array([c + Vector2(-30, h*0.5) * u, c + Vector2(30, h*0.5) * u, c + Vector2(18, h*0.5 + 52) * u, c + Vector2(-18, h*0.5 + 52) * u]), fc)
	hud.draw_circle(c + Vector2(w * 0.5 + 10 * u, h * 0.28), 11.0 * u, fc)
	hud.draw_circle(c + Vector2(w * 0.5 + 10 * u, h * 0.28), 5.0 * u, Color(0.35, 0.37, 0.4, 0.9 * a))
	# 红点:小而亮+光晕
	hud.draw_circle(c, 8.0 * u, Color(1, 0.08, 0.05, 0.18 * a))
	hud.draw_circle(c, 3.2 * u, Color(1, 0.15, 0.1, 1.0 * a))
	hud.draw_circle(c, 1.4 * u, Color(1, 0.75, 0.7, 1.0 * a))

# SCAR开镜贴图:按屏幕高度等比缩放居中,红点(图中心)对准屏幕中心,超宽屏不拉伸
# 开火:视角抖动走 recoil_cam(已有),贴图同步微抖(上抬+随机横移,随recoil衰减)
func _update_ads_overlay(reddot_now: bool) -> void:
	if ads_overlay == null:
		return
	var on := ads_overlay_on and reddot_now and ads_t > 0.35
	ads_overlay.visible = on
	if not on:
		return
	var vp := get_viewport().get_visible_rect().size
	var a := clampf((ads_t - 0.35) / 0.4, 0.0, 1.0)
	ads_overlay.modulate.a = a
	var zoom := lerpf(1.07, 1.0, _smooth01(a))
	var h := vp.y * zoom
	var w := h * (2400.0 / 1350.0)
	var shake := Vector2(recoil_cam_y * vp.y * 1.4, -recoil_cam * vp.y * 1.4)
	ads_overlay.size = Vector2(w, h)
	ads_overlay.position = (vp - Vector2(w, h)) * 0.5 + shake * a

func _draw_hud() -> void:
	var vp := hud.size
	var c := vp * 0.5
	# AUG 光学瞄具(0.1.7 精致化):厚实金属镜框/倒角高光/调节旋钮/镜片反光/精细分划,镜外周围可见
	var optic: bool = GUNS[gun_idx].get("optic", false)
	if optic and ads_t > 0.55:
		_draw_scope_detail(c, vp.y * 0.47, clampf((ads_t - 0.55) / 0.45, 0.0, 1.0), vp)
	elif ads_t > 0.55 and GUNS[gun_idx].get("reddot", false) and not ads_overlay_on:
		_draw_reddot(c, vp, clampf((ads_t - 0.55) / 0.45, 0.0, 1.0))
	elif ads_t > 0.55 and not GUNS[gun_idx].get("knife", false) and not GUNS[gun_idx].get("reddot", false):
		_draw_iron_sight(c, vp, clampf((ads_t - 0.55) / 0.45, 0.0, 1.0))
	# 准星(光学瞄具完全开镜时隐藏,用分划)
	if not (optic and ads_t > 0.9) and not (GUNS[gun_idx].get("reddot", false) and ads_t > 0.55):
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
	base.add_child(_switch_row("开镜贴图", ads_overlay_on,
		func(v: bool) -> void: ads_overlay_on = v))
	base.add_child(_switch_row("开镜可滑动屏幕", ads_slide,
		func(v: bool) -> void: ads_slide = v))
	base.add_child(_switch_row("探头可滑动屏幕", lean_slide,
		func(v: bool) -> void: lean_slide = v))
	base.add_child(_choice_row("开火模式", ["自动", "三连点射"], fire_mode,
		func(i: int) -> void: fire_mode = i))
	base.add_child(_switch_row("开火震动", vibrate_on,
		func(v: bool) -> void: vibrate_on = v))
	base.add_child(_slider_row("总音量", master_volume * 100.0, 0, 100,
		func(v: float) -> void:
			master_volume = v / 100.0
			_apply_volume()
			_save_config()))
	var hand_btn := Button.new()
	hand_btn.text = "手模: %s (点切换)" % HAND_NAMES[hand_model]
	hand_btn.custom_minimum_size = Vector2(0, 54)
	_style_btn(hand_btn, false)
	hand_btn.pressed.connect(func() -> void:
		hand_model = wrapi(hand_model + 1, 0, 3)
		if hand_model == 1:
			_equip_gun(2)
		_apply_hand_visibility()
		hand_btn.text = "手模: %s (点切换)" % HAND_NAMES[hand_model]
		_save_config())
	base.add_child(hand_btn)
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
	about.add_child(_mk_label("移动模拟器 v%s" % VERSION, 24))
	var credits := _mk_label("手模1: GDQuest godot-4-FPS-arms,素材 CC-BY-NC-SA 4.0\n手模2: \"FPS AK-74m animations\" by Cransh, CC-BY-4.0\n按键图标: 用户提供的 570 图标包(个人/商业可用,无需署名)\n刺刀/瞄准镜: Quaternius CC0 模型,经 Touhid-HZ/shooter-asset-library(CC0,无需署名)", 17, Color(0.65, 0.68, 0.65))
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
				elif b[0] == "next_weapon":
					_equip_gun(gun_idx + 1)
				elif b[0] == "knife":
					_equip_gun(3 if gun_idx != 3 else 0)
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
		_play_reload_sounds()

func _physics_process(delta: float) -> void:
	time_alive += delta
	if menu_open or layout_edit:
		_poll_prev()
		return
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
		_equip_gun(3 if gun_idx != 3 else 0)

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
	var want_sprint := (_action_down("sprint") or joy_sprint) and input_vec.y < -0.3 \
		and stance == 0 and not _action_down("ads") and not touch_ads_toggle and not sprint_suppress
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
	var optic_now: bool = GUNS[gun_idx].get("optic", false)
	camera.fov = fov_base if optic_now else lerpf(fov_base, float(GUNS[gun_idx].ads_fov), ads_t)
	# 腰射略大、开镜收到 ads_scale;避免缩到 0.6 导致手模成坨
	var hip_sc := 0.92
	var ads_sc := float(GUNS[gun_idx].get("ads_scale", 0.88))
	gun_root.scale = Vector3.ONE * lerpf(hip_sc, ads_sc, ads_t)
	# 光学瞄具开镜仍藏枪+手(只留镜片);机瞄保留枪身与手
	var reddot_now: bool = GUNS[gun_idx].get("reddot", false)
	var overlay_on := ads_overlay_on and reddot_now and ads_t > 0.55
	gun_root.visible = not (optic_now and ads_t > 0.55) and not overlay_on
	var show_hands := (true if not optic_now else ads_t < 0.55) and not overlay_on
	_update_ads_overlay(reddot_now)
	var is_knife_now: bool = GUNS[gun_idx].get("knife", false)
	if gdquest_root:
		gdquest_root.visible = (hand_model == 0 or is_knife_now or (hand_model == 1 and gun_idx != 2)) and show_hands
		# 持刀时手臂略右移、略抬,让右手对齐刀柄区、左手更靠画面左侧
		if is_knife_now:
			gdquest_root.position = Vector3(0.02, -0.02, -0.04)
			gdquest_root.rotation_degrees = Vector3(6, -8, 0)
			gdquest_root.scale = Vector3.ONE * 0.38
		else:
			gdquest_root.position = Vector3(0.04, -0.028, -0.06)
			gdquest_root.rotation_degrees = Vector3(4, 0, 0)
			gdquest_root.scale = Vector3.ONE * 0.31
	if ayush_root:
		ayush_root.visible = hand_model == 1 and gun_idx == 2 and not is_knife_now  # 整套含枪,开镜藏它=枪消失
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
	var hip_pos := Vector3(0.10, -0.22, -0.42) if cfg.get("knife", false) else Vector3(0.17, -0.19, -0.50)
	var ads_pos: Vector3 = cfg.ads
	var gpos := hip_pos.lerp(ads_pos, ads_t)
	# 疾跑:标准 FPS 持枪——适度下沉、略收,枪口朝左前下方;不横置右半屏、也不整枪出屏
	sprint_t = move_toward(sprint_t, 1.0 if sprinting else 0.0, delta * 5.5)
	var st := sprint_t * sprint_t * (3.0 - 2.0 * sprint_t)
	var sprint_pos := Vector3(0.14, -0.38, -0.40) if cfg.get("knife", false) else Vector3(0.20, -0.42, -0.48)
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
		var rt := clampf(1.0 - reloading / reload_total, 0.0, 1.0)
		var dip_curve := sin(rt * PI)
		var dip_k := 1.0 if hand_model == 2 else 0.25  # 有现成换弹动画时枪身少动,别和动画打架
		gun_root.position.y -= dip_curve * 0.10 * dip_k
		gun_root.rotation.x -= dip_curve * 0.38 * dip_k
		gun_root.rotation.z += dip_curve * 0.5 * dip_k
		# 左手完整换弹路径:护木->弹匣井拔旧匣->下取新匣->插入->拉栓->回护木
		var lh_home := Vector3(-0.02, -0.045, float(cfg.lh_z) - 0.14)
		var mag_well := Vector3(-0.03, -0.16, -0.10)
		var pouch := Vector3(-0.16, -0.42, 0.02)
		var bolt := Vector3(-0.06, -0.02, 0.10)
		var lh_pos := lh_home
		if rt < 0.18:
			lh_pos = lh_home.lerp(mag_well, _smooth01(rt / 0.18))
		elif rt < 0.38:
			lh_pos = mag_well.lerp(pouch, _smooth01((rt - 0.18) / 0.20))
		elif rt < 0.58:
			lh_pos = pouch.lerp(mag_well + Vector3(0, -0.10, 0), _smooth01((rt - 0.38) / 0.20))
		elif rt < 0.72:
			lh_pos = (mag_well + Vector3(0, -0.10, 0)).lerp(mag_well, _smooth01((rt - 0.58) / 0.14))
		elif rt < 0.86:
			var bt := (rt - 0.72) / 0.14
			lh_pos = mag_well.lerp(bolt, _smooth01(bt))
			if bt > 0.7:
				lh_pos.z += (bt - 0.7) * 0.25  # 拉栓后拉
		else:
			lh_pos = bolt.lerp(lh_home, _smooth01((rt - 0.86) / 0.14))
		if lh_target:
			lh_target.position = lh_pos
		if reload_mag:
			reload_mag.visible = hand_model == 2 and rt > 0.16 and rt < 0.72
			reload_mag.position = lh_pos + Vector3(0.01, -0.05, 0)
			reload_mag.rotation_degrees = Vector3(18, 0, 8)
		if reloading <= 0.0:
			ammo = int(cfg.mag)
			_update_ammo_label()
			if lh_target:
				lh_target.position = lh_home
			if reload_mag:
				reload_mag.visible = false
	elif reload_mag:
		reload_mag.visible = false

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
	if reloading > 0.0:
		_play_hand_anim("reload")
	elif sprinting:
		_play_hand_anim("run")
	elif moving:
		_play_hand_anim("walk")
	else:
		_play_hand_anim("idle")
	# 手部由现成动画驱动;仅左上臂加固定前摆偏移,让左手扶到护木(不拧手腕/手指)
	_apply_left_arm_swing()
	hud.queue_redraw()
	_poll_prev()

# ---- 手臂两骨 IK + 手指卷曲(手跟枪一起摇晃/开镜) ----
func _update_arms(delta: float) -> void:
	if skeleton == null:
		return
	_solve_arm("L")
	_solve_arm("R")
	_apply_fingers("L", delta)
	_apply_fingers("R", delta)

func _solve_arm(side: String) -> void:
	var target: Node3D = lh_target if side == "L" else rh_target
	if target == null or not target.global_position.is_finite():
		return
	var sk_inv := skeleton.global_transform.affine_inverse()
	var wrist: Vector3 = sk_inv * target.global_position
	var tb := target.global_transform.basis.orthonormalized()
	var finger_dir: Vector3 = (-tb.z).normalized()
	var palm_dir: Vector3 = tb.y.normalized()
	var hy := finger_dir
	var hx_raw := palm_dir if side == "R" else -palm_dir
	var hz := hx_raw.cross(hy).normalized()
	if hz.length() < 0.1:
		hz = Vector3.BACK
	var hx := hy.cross(hz).normalized()
	hz = hx.cross(hy).normalized()
	var hand_basis: Basis = (sk_inv.basis * Basis(hx, hy, hz)).orthonormalized()
	var ae := ads_t * ads_t * (3.0 - 2.0 * ads_t)
	var shoulder_view := Vector3(-0.27, -0.37, -0.02) if side == "L" else Vector3(0.30, -0.37, -0.02)
	shoulder_view = shoulder_view.lerp(Vector3(-0.20, -0.35, 0.0) if side == "L" else Vector3(0.23, -0.35, 0.0), ae)
	var shoulder: Vector3 = sk_inv * (camera.global_transform * shoulder_view)
	var l1 := 0.347 * 1.28
	var l2 := 0.246 * 1.28
	var to_wrist := wrist - shoulder
	var dist := clampf(to_wrist.length(), 0.08, (l1 + l2) * 0.995)
	var dir := to_wrist.normalized()
	wrist = shoulder + dir * dist
	var cos_a := clampf((l1 * l1 + dist * dist - l2 * l2) / (2.0 * l1 * dist), -1.0, 1.0)
	var proj := l1 * cos_a
	var height := sqrt(maxf(l1 * l1 - proj * proj, 0.0))
	var pole := Vector3(-0.55, -1.0, 0.35).normalized() if side == "L" else Vector3(0.55, -1.0, 0.35).normalized()
	var bend_raw := pole - dir * pole.dot(dir)
	var bend := bend_raw.normalized() if bend_raw.length() > 0.05 else Vector3.DOWN
	var elbow := shoulder + dir * proj + bend * height
	for spec in [["Arm_1." + side, shoulder, elbow], ["Arm_2." + side, elbow, wrist]]:
		var bn: String = spec[0]
		if not bone_idx.has(bn):
			continue
		var rest_basis: Basis = bone_rest_basis[bn]
		var arc := Quaternion(rest_basis.y.normalized(), ((spec[2] as Vector3) - (spec[1] as Vector3)).normalized())
		var basis := (Basis(arc) * rest_basis).orthonormalized()
		skeleton.set_bone_global_pose_override(bone_idx[bn], Transform3D(basis, spec[1]), 1.0, true)
	if bone_idx.has("Hand_1." + side):
		skeleton.set_bone_global_pose_override(bone_idx["Hand_1." + side], Transform3D(hand_basis, wrist), 1.0, true)

func _apply_fingers(side: String, delta: float) -> void:
	var firing := _action_down("fire")
	var target: Array
	if side == "R":
		target = [88.0 if firing else 68.0, 138.0, 148.0, 156.0, 46.0]
	elif reloading > 0.0:
		target = [58.0, 68.0, 74.0, 80.0, 40.0]
	else:
		target = [38.0, 46.0, 52.0, 58.0, 12.0]
	var cur: Array = curl_cur[side]
	var rates := [16.0, 12.0, 10.0, 8.0, 11.0]
	for f in 5:
		cur[f] = lerpf(float(cur[f]), float(target[f]), clampf(delta * rates[f], 0.0, 1.0))
	curl_cur[side] = cur
	var seg_ws := [[0.44, 0.35, 0.21], [0.46, 0.34, 0.20], [0.48, 0.33, 0.19], [0.50, 0.32, 0.18]]
	var thumb_w := [0.36, 0.30, 0.20, 0.14]
	var adduct := {2: 8.0, 3: 2.0, 4: -5.0, 5: -11.0}
	for f in range(1, 6):
		var total := float(cur[4]) if f == 1 else float(cur[f - 2])
		var weights: Array = thumb_w if f == 1 else seg_ws[f - 2]
		for seg in weights.size():
			var bn := "Finger_%d_%d.%s" % [f, seg + 1, side]
			if not bone_idx.has(bn):
				continue
			var ang := deg_to_rad(total * float(weights[seg]))
			var axis := Vector3(0, 0, -1) if side == "R" else Vector3(0, 0, 1)
			var q: Quaternion = bone_rest_rot[bn] * Quaternion(axis, ang)
			if seg == 0 and f >= 2:
				var grip_k := clampf(total / 85.0, 0.3, 1.0)
				q = bone_rest_rot[bn] * Quaternion(Vector3.RIGHT, deg_to_rad(float(adduct[f]) * grip_k)) * Quaternion(axis, ang)
			if seg == 0 and f == 1:
				q = bone_rest_rot[bn] * Quaternion(Vector3.UP, deg_to_rad(-4.0 if side == "L" else 4.0)) * Quaternion(axis, ang)
			skeleton.set_bone_pose_rotation(bone_idx[bn], q)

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
# AKM枪声/AKM换弹三段 + 水泥地走路/跑步 + 铁板走路/跑步 + 环境;SCAR/AUG 无录制音,保留合成音。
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
	if shot_player == null:
		shot_player = AudioStreamPlayer.new()
		shot_player.max_polyphony = 4
		add_child(shot_player)
	shot_player.stop()
	if gun_idx == 2 or gun_idx == 3:
		shot_player.stream = _recorded_stream("ak_shot")  # AK 录制单发
		shot_player.volume_db = -4.0 + linear_to_db(maxf(master_volume, 0.001))
		shot_player.pitch_scale = randf_range(0.98, 1.02)
	else:
		shot_player.stream = _synth_stream(["scar", "aug"][gun_idx])  # SCAR/AUG 无录制音,保留合成
		shot_player.volume_db = -5.0 + linear_to_db(maxf(master_volume, 0.001))
		shot_player.pitch_scale = randf_range(0.97, 1.03)
	shot_player.play()
	# 弹壳落地声延迟
	var tw := create_tween()
	tw.tween_interval(0.28)
	tw.tween_callback(func() -> void: _play_sfx("casing", -16.0))

func _play_reload_sounds() -> void:
	# 换弹声与动作同步(总长 2.2s):拔匣段在手到弹匣井时、插匣段对插入、拉栓段对拉栓后拉。
	# AK 用录制三段(原录音 2.79s 剪成三段分别触发对齐,不是整段硬拉伸);
	# SCAR/AUG 无录制换弹音,用合成三段同样的时间点。
	reload_gen += 1
	var gen := reload_gen
	var is_ak := gun_idx == 2 or gun_idx == 3
	var stages := [
		[0.22, "ak_reload_out", "mag_out"],
		[1.35, "ak_reload_in", "mag_in"],
		[1.55, "ak_reload_bolt", "bolt"],
	]
	for stg in stages:
		var delay: float = stg[0]
		var rec_key: String = stg[1]
		var synth_key: String = stg[2]
		var tw := create_tween()
		tw.tween_interval(delay)
		tw.tween_callback(func() -> void:
			if gen != reload_gen:
				return  # 已切枪/重新换弹,旧段不播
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
	if shot_mode == "reload":
		ammo = 5
		_start_reload()
		await get_tree().create_timer(1.0).timeout
	if shot_mode.begins_with("hand"):
		hand_model = int(shot_mode.trim_prefix("hand"))
		if hand_model == 1:
			_equip_gun(2)
		_apply_hand_visibility()
		touch_held["forward"] = true
		await get_tree().create_timer(0.9).timeout
		touch_held["forward"] = false
	if shot_mode == "sprint":
		touch_held["forward"] = true
		touch_held["sprint"] = true
		await get_tree().create_timer(1.1).timeout
	if shot_mode.begins_with("hip"):
		hand_model = 0
		_equip_gun(int(shot_mode.trim_prefix("hip")))
		_apply_hand_visibility()
		await get_tree().create_timer(0.5).timeout
	if shot_mode == "knife" or shot_mode == "knifeswing":
		hand_model = 0
		_equip_gun(4)
		_apply_hand_visibility()
		await get_tree().create_timer(0.5).timeout
		if shot_mode == "knifeswing":
			_swing_knife()
			await get_tree().create_timer(0.20).timeout
	if shot_mode.begins_with("ads"):
		var ads_arg := shot_mode.trim_prefix("ads")
		if ads_arg.ends_with("off"):
			ads_overlay_on = false
			ads_arg = ads_arg.trim_suffix("off")
		_equip_gun(int(ads_arg))
		touch_ads_toggle = true
		await get_tree().create_timer(0.8).timeout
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
	_equip_gun(0)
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
