extends CanvasLayer
## タッチ操作UI（土台）：左スティック＋右ボタン3つ（剣／銃／回避）。
## タッチスクリーンがある環境でのみ表示する。
## ボタンは "player" グループの perform_*() を直接呼ぶ。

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

	_make_button(root, "剣", -176, -196, -88, -108, "perform_melee")
	_make_button(root, "銃", -88, -284, -16, -196, "perform_ranged")
	_make_button(root, "回避", -264, -160, -184, -88, "perform_dodge")

func _make_button(parent: Control, label: String, l: float, t: float, r: float, b: float, method: String) -> void:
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
	btn.modulate = Color(1, 1, 1, 0.85)
	btn.add_theme_font_size_override("font_size", 26)
	btn.button_down.connect(func() -> void: get_tree().call_group("player", method))
	parent.add_child(btn)
