extends CharacterBody3D
## 敵（土台）：プレイヤーを追いかけ、近づいたら攻撃アニメーションを出すだけ。
## HP・ダメージ判定は次工程で実装する。

const SPEED := 2.2
const STOP_DISTANCE := 1.7
const ATTACK_RANGE := 2.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var model: Node3D = $Model
@onready var anim: AnimationPlayer = $Model.find_child("AnimationPlayer", true, false)

var _attack_cooldown := 0.0
var _action_timer := 0.0

func _ready() -> void:
	add_to_group("enemy")
	if anim:
		anim.play("Idle")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1

	_attack_cooldown = max(_attack_cooldown - delta, 0.0)
	_action_timer = max(_action_timer - delta, 0.0)

	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		velocity.x = 0
		velocity.z = 0
		move_and_slide()
		return
	var target := players[0] as Node3D
	var to_target := target.global_position - global_position
	to_target.y = 0
	var dist := to_target.length()

	if dist > STOP_DISTANCE:
		var dir := to_target.normalized()
		velocity.x = dir.x * SPEED
		velocity.z = dir.z * SPEED
		model.rotation.y = lerp_angle(model.rotation.y, atan2(dir.x, dir.z), 1.0 - pow(0.001, delta))
		if anim and _action_timer <= 0.0 and anim.current_animation != "Walking_B":
			anim.play("Walking_B", 0.15)
	else:
		velocity.x = 0
		velocity.z = 0
		if dist > 0.05:
			var dir2 := to_target.normalized()
			model.rotation.y = lerp_angle(model.rotation.y, atan2(dir2.x, dir2.z), 1.0 - pow(0.001, delta))
		if _attack_cooldown <= 0.0 and anim:
			anim.play("1H_Melee_Attack_Chop")
			_attack_cooldown = 1.6
			_action_timer = 0.6
		elif anim and _action_timer <= 0.0 and anim.current_animation != "Idle_Combat":
			if anim.has_animation("Idle_Combat"):
				anim.play("Idle_Combat", 0.15)

	move_and_slide()
