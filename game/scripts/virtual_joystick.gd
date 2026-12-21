extends Control
## 左半分用のバーチャルスティック。
## 触れた位置を起点にスティックが出て、倒した方向を
## move_left/right/forward/back の Input アクション強度に変換する。
## - デッドゾーンは小さめ（0.06）＋デッドゾーン分を差し引いて再スケールするので、
##   少し倒しただけでも滑らかに効き始める。
## - 指を大きく倒すと起点が指に追随してずれる（動的起点）ので、旋回が速い。

const RADIUS := 80.0
const DEADZONE := 0.06

var _touch_id := -1
var _origin := Vector2.ZERO
var _knob := Vector2.ZERO
var active := false

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE

func _input(event: InputEvent) -> void:
	var vp := get_viewport_rect().size
	if event is InputEventScreenTouch:
		if event.pressed and _touch_id == -1 and event.position.x < vp.x * 0.55 and event.position.y > vp.y * 0.30:
			_touch_id = event.index
			_origin = event.position
			_knob = event.position
			active = true
			queue_redraw()
		elif not event.pressed and event.index == _touch_id:
			_release()
	elif event is InputEventScreenDrag and event.index == _touch_id:
		_knob = event.position
		var offset := _knob - _origin
		if offset.length() > RADIUS:
			# 起点を指方向へずらして、ノブは常に指の下に置く
			_origin += offset.normalized() * (offset.length() - RADIUS)
		_apply()
		queue_redraw()

func _apply() -> void:
	var v := (_knob - _origin) / RADIUS
	var len := v.length()
	if len < DEADZONE:
		v = Vector2.ZERO
	else:
		# デッドゾーンを超えた分を 0..1 に再スケールして微入力でも効かせる
		var scaled: float = clampf((len - DEADZONE) / (1.0 - DEADZONE), 0.0, 1.0)
		v = v.normalized() * scaled
	_apply_action("move_right", max(v.x, 0.0))
	_apply_action("move_left", max(-v.x, 0.0))
	_apply_action("move_back", max(v.y, 0.0))
	_apply_action("move_forward", max(-v.y, 0.0))

func _apply_action(action: StringName, strength: float) -> void:
	if strength > 0.01:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)

func _release() -> void:
	_touch_id = -1
	active = false
	for a in ["move_left", "move_right", "move_forward", "move_back"]:
		Input.action_release(a)
	queue_redraw()

func _draw() -> void:
	if not active:
		return
	draw_circle(_origin, RADIUS, Color(1, 1, 1, 0.15))
	draw_arc(_origin, RADIUS, 0, TAU, 48, Color(1, 1, 1, 0.5), 3.0)
	draw_circle(_knob, 34.0, Color(1, 1, 1, 0.35))
