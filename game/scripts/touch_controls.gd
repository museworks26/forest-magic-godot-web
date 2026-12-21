extends CanvasLayer
## タッチ操作UI：左スティック＋右ボタン3つ（剣／銃／回避）＋左上HUD。
## - 表示条件に DisplayServer.is_touchscreen_available() を使わない。
##   実機ブラウザ（iOS Safari等）では false を返すことがあり、UIごと
##   消えてしまうため、常時表示にする（PCではマウスでも押せる）。
## - ボタンはプレイヤーノードへの直接参照でメソッドを呼ぶ（call_group 経由は廃止）。
## - 銃ボタンは長押し連射対応：button_down/up でプレイヤーのトリガー状態を切り替え、
##   タップ1回でも押した瞬間に必ず1発出る。
## - HUD（左上）：バージョン「v3」と発射数／命中数カウンタを表示し、
##   実機で発射が届いているかを目で確認できるようにする。
## レイアウト（右下・画面端から28px）：
## - 剣：120px（一番大きく、右下の主ボタン）
## - 銃：104px（剣の上）
## - 回避：96px（剣の左）

const VirtualJoystick := preload("res://scripts/virtual_joystick.gd")
const VERSION_TEXT := "v3"

var _player: Node = null
var _hud_label: Label = null

func _ready() -> void:
	# 常時表示（タッチ判定に依存しない）
	visible = true

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var stick := VirtualJoystick.new()
	stick.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(stick)

	_make_button(root, "BtnMelee", "剣", -148, -148, -28, -28, 120.0, 32)
	_make_button(root, "BtnGun", "銃", -140, -268, -36, -164, 104.0, 28)
	_make_button(root, "BtnDodge", "回避", -260, -124, -164, -28, 96.0, 24)

	# ボタンの接続（プレイヤーへの直接呼び出し）
	var melee_btn := root.get_node("BtnMelee") as Button
	var gun_btn := root.get_node("BtnGun") as Button
	var dodge_btn := root.get_node("BtnDodge") as Button
	melee_btn.button_down.connect(_on_melee_down)
	dodge_btn.button_down.connect(_on_dodge_down)
	gun_btn.button_down.connect(_on_gun_down)
	gun_btn.button_up.connect(_on_gun_up)

	# HUD（左上）
	_hud_label = Label.new()
	_hud_label.name = "HudLabel"
	_hud_label.position = Vector2(14, 10)
	_hud_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_label.add_theme_font_size_override("font_size", 22)
	_hud_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.95))
	_hud_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	_hud_label.add_theme_constant_override("shadow_offset_x", 2)
	_hud_label.add_theme_constant_override("shadow_offset_y", 2)
	_hud_label.text = VERSION_TEXT + "\n弾 0 / 命中 0"
	add_child(_hud_label)

func _process(_delta: float) -> void:
	# HUDカウンタをプレイヤーの実数に追従させる
	var p := _get_player()
	if p != null and _hud_label != null:
		_hud_label.text = "%s\n弾 %d / 命中 %d" % [VERSION_TEXT, int(p.get("shots_fired")), int(p.get("shots_hit"))]

func _get_player() -> Node:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
	return _player

func _on_melee_down() -> void:
	var p := _get_player()
	if p != null and p.has_method("perform_melee"):
		p.call("perform_melee")

func _on_dodge_down() -> void:
	var p := _get_player()
	if p != null and p.has_method("perform_dodge"):
		p.call("perform_dodge")

func _on_gun_down() -> void:
	var p := _get_player()
	if p != null and p.has_method("set_gun_trigger"):
		p.call("set_gun_trigger", true)

func _on_gun_up() -> void:
	var p := _get_player()
	if p != null and p.has_method("set_gun_trigger"):
		p.call("set_gun_trigger", false)

func _make_button(parent: Control, btn_name: String, label: String, l: float, t: float, r: float, b: float, size: float, font_size: int) -> void:
	var btn := Button.new()
	btn.name = btn_name
	btn.text = label
	btn.focus_mode = Control.FOCUS_NONE
	btn.anchor_left = 1.0
	btn.anchor_top = 1.0
	btn.anchor_right = 1.0
	btn.anchor_bottom = 1.0
	btn.offset_left = l
	btn.offset_top = t
	btn.offset_right = r
	btn.offset_bottom = b
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.05, 0.05, 0.08, 0.45)
	normal.border_color = Color(1, 1, 1, 0.55)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(int(size * 0.5))
	var pressed := StyleBoxFlat.new()
	pressed.bg_color = Color(1, 1, 1, 0.4)
	pressed.border_color = Color(1, 1, 1, 0.8)
	pressed.set_border_width_all(2)
	pressed.set_corner_radius_all(int(size * 0.5))
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("hover", normal)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color(1, 1, 1, 0.95))
	parent.add_child(btn)
