extends Node3D
## カメラリグ：プレイヤーを滑らかに追従する三人称カメラ。
## - リグ本体はヨー（左右回転）、子ノード Pitch が上下角度を持つ
## - SpringArm でカメラを後方に引き、壁や地面との衝突を回避する
## - マウスドラッグで回転（クリックでキャプチャ）

const PITCH_MIN := -1.15
const PITCH_MAX := -0.18
const FOLLOW_STIFFNESS := 0.0005 ## 小さいほど追従が速い（指数減衰の底）

var yaw := 0.0
var pitch := -0.62

var _target: Node3D
var _snapped := false

@onready var _pitch_node: Node3D = $Pitch

func _ready() -> void:
	add_to_group("camera_rig")
	_apply_rotation()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * 0.0035
		pitch = clamp(pitch - event.relative.y * 0.003, PITCH_MIN, PITCH_MAX)
		_apply_rotation()

func _apply_rotation() -> void:
	rotation.y = yaw
	if _pitch_node:
		_pitch_node.rotation.x = pitch

func _process(delta: float) -> void:
	if _target == null:
		_target = get_tree().get_first_node_in_group("player") as Node3D
		if _target != null and not _snapped:
			global_position = _target.global_position
			_snapped = true
	if _target == null:
		return
	var goal := _target.global_position
	if _target is CharacterBody3D:
		var v := (_target as CharacterBody3D).velocity
		v.y = 0.0
		goal += v * 0.22 # 進行方向へ少し先行させて見やすくする
	global_position = global_position.lerp(goal, 1.0 - pow(FOLLOW_STIFFNESS, delta))
	_apply_rotation()
