extends CanvasLayer
## タッチ操作UI：左スティック＋右ボタン3つ（剣／銃／回避）。
## タッチスクリーンがある環境でのみ表示する。
## ボタンは "player" グループの perform_*() を直接呼ぶ。
## レイアウト（右下・画面端から28px）：
## - 剣：120px（一番大きく、右下の主ボタン）
## - 銃：104px（剣の上）
## - 回避：96px（剣の左）

const VirtualJoystick := preload("res://scripts/virtual_joystick.gd")

func _ready() -> void:
	visible = DisplayServer.is_touchscreen_available()
	if not visible:
		return

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var stick := VirtualJoystick.new()
	stick.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(stick)

	_make_button(root, "剣", -148, -148, -28, -28, 120.0, 32, "perform_melee")
	_make_button(root, "銃", -140, -268, -36, -164, 104.0, 28, "perform_ranged")
	_make_button(root, "回避", -260, -124, -164, -28, 96.0, 24, "perform_dodge")

func _make_button(parent: Control, label: String, l: float, t: float, r: float, b: float, size: float, font_size: int, method: String) -> void:
	var btn := Button.new()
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
	btn.button_down.connect(func() -> void: get_tree().call_group("player", method))
	parent.add_child(btn)
