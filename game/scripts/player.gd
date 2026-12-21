extends CharacterBody3D
## プレイヤー（剣＋銃アクションの土台）
## - WASD/左スティックで移動（カメラ基準）、モデルは移動方向を向く
## - AnimationPlayer で Idle / Walking_A / Running_A を切り替え
## - 攻撃・回避はアニメーション再生＋簡易モーションのみ（判定は次工程）

const WALK_SPEED := 3.4
const RUN_SPEED := 5.6
const ACCEL := 14.0
const DODGE_SPEED := 9.0

## KayKitモデルが逆向きに見える場合は PI を入れる
@export var face_offset := 0.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var model: Node3D = $Model
@onready var anim: AnimationPlayer = $Model.find_child("AnimationPlayer", true, false)
@onready var camera_pivot: Node3D = $CameraPivot

var _action_timer := 0.0
var _dodge_dir := Vector3.ZERO
var _dodge_timer := 0.0
var _cam_pitch := -0.55

func _ready() -> void:
	add_to_group("player")
	if anim:
		anim.play("Idle")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_pivot.rotate_y(-event.relative.x * 0.0035)
		_cam_pitch = clamp(_cam_pitch - event.relative.y * 0.003, -1.1, -0.15)
		camera_pivot.rotation.x = _cam_pitch
	if event.is_action_pressed("attack_melee"):
		perform_melee()
	if event.is_action_pressed("attack_ranged"):
		perform_ranged()
	if event.is_action_pressed("dodge"):
		perform_dodge()

## タッチUI（touch_controls）からも呼ばれる公開API
func perform_melee() -> void:
	_play_action("1H_Melee_Attack_Slice_Horizontal", 0.45)

func perform_ranged() -> void:
	_play_action("1H_Ranged_Shoot", 0.4)

func perform_dodge() -> void:
	_start_dodge()

func _play_action(anim_name: String, duration: float) -> void:
	if _action_timer > 0.0:
		return
	_action_timer = duration
	if anim and anim.has_animation(anim_name):
		anim.play(anim_name)

func _start_dodge() -> void:
	if _dodge_timer > 0.0:
		return
	var input_dir := _input_direction()
	_dodge_dir = input_dir if input_dir.length() > 0.1 else -model.global_transform.basis.z
	_dodge_timer = 0.28
	if anim and anim.has_animation("Dodge_Forward"):
		anim.play("Dodge_Forward")
	_action_timer = 0.28

func _input_direction() -> Vector3:
	var iv := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var basis_yaw := camera_pivot.global_transform.basis
	var forward := -basis_yaw.z
	var right := basis_yaw.x
	forward.y = 0
	right.y = 0
	return (right.normalized() * iv.x + forward.normalized() * -iv.y)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1

	_action_timer = max(_action_timer - delta, 0.0)

	var dir := _input_direction()
	var target_speed := RUN_SPEED if dir.length() > 0.85 else WALK_SPEED

	if _dodge_timer > 0.0:
		_dodge_timer -= delta
		velocity.x = _dodge_dir.x * DODGE_SPEED
		velocity.z = _dodge_dir.z * DODGE_SPEED
	else:
		velocity.x = move_toward(velocity.x, dir.x * target_speed, ACCEL * delta * WALK_SPEED)
		velocity.z = move_toward(velocity.z, dir.z * target_speed, ACCEL * delta * WALK_SPEED)

	if dir.length() > 0.1:
		var target_yaw := atan2(dir.x, dir.z) + face_offset
		model.rotation.y = lerp_angle(model.rotation.y, target_yaw, 1.0 - pow(0.0001, delta))

	move_and_slide()
	_update_animation(dir)

func _update_animation(dir: Vector3) -> void:
	if anim == null or _action_timer > 0.0:
		return
	var planar := Vector2(velocity.x, velocity.z).length()
	var want := "Idle"
	if planar > 4.2:
		want = "Running_A"
	elif planar > 0.3:
		want = "Walking_A"
	if anim.current_animation != want and anim.has_animation(want):
		anim.play(want, 0.15)
