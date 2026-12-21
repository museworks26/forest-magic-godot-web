extends CharacterBody3D
## 敵：プレイヤーを追いかけ、近づいたら攻撃アニメーションを出す。
## HP・被ダメージ（点滅＋ノックバック＋被弾アニメ）・死亡（倒れて消える）を実装済み。

const SPEED := 2.2
const STOP_DISTANCE := 1.7
const MAX_HP := 100
## 落下時の安全網：この高さ以下に落ちたら出現位置へ戻す
const RESPAWN_Y := -8.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var hp := MAX_HP

@onready var model: Node3D = $Model
@onready var anim: AnimationPlayer = $Model.find_child("AnimationPlayer", true, false)
@onready var _collision: CollisionShape3D = $CollisionShape3D

var _attack_cooldown := 0.0
var _action_timer := 0.0
var _dead := false
var _death_timer := 0.0
var _flash_timer := 0.0
var _knockback := Vector3.ZERO
var _flash_mat: StandardMaterial3D
var _meshes: Array = []
var _spawn_pos := Vector3.ZERO

func _ready() -> void:
	add_to_group("enemy")
	_spawn_pos = global_position
	# 被弾点滅用マテリアル（全メッシュにオーバーレイする）
	_flash_mat = StandardMaterial3D.new()
	_flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flash_mat.albedo_color = Color(1.0, 0.3, 0.25)
	for n in model.find_children("*", "MeshInstance3D", true, false):
		_meshes.append(n)
	if anim:
		anim.play("Idle")

func is_alive() -> bool:
	return not _dead

## プレイヤーの剣・銃から呼ばれる。from_pos は攻撃者の位置（ノックバック方向の算出用）。
func take_damage(amount: int, from_pos: Vector3, knockback: float) -> void:
	if _dead:
		return
	hp -= amount
	print("[COMBAT] %s took %d damage (hp=%d)" % [name, amount, hp])
	var away := global_position - from_pos
	away.y = 0.0
	if away.length() > 0.01:
		_knockback += away.normalized() * knockback
	_set_flash(true)
	_flash_timer = 0.09
	if hp <= 0:
		_die()
	elif anim and anim.has_animation("Hit_A"):
		anim.play("Hit_A")
		_action_timer = 0.25

func _die() -> void:
	_dead = true
	remove_from_group("enemy")
	print("[COMBAT] %s died" % name)
	_action_timer = 999.0
	_death_timer = 1.5
	velocity.x = 0.0
	velocity.z = 0.0
	if _collision:
		_collision.set_deferred("disabled", true)
	if anim and anim.has_animation("Death_A"):
		anim.play("Death_A")

func _set_flash(on: bool) -> void:
	for m in _meshes:
		(m as MeshInstance3D).material_overlay = _flash_mat if on else null

func _physics_process(delta: float) -> void:
	# 安全網：広場の外などに落ちたら出現位置へ戻す（死亡中は対象外）
	if not _dead and global_position.y < RESPAWN_Y:
		global_position = _spawn_pos
		velocity = Vector3.ZERO
		_knockback = Vector3.ZERO
		print("[SAFETY] %s respawned (fell below y=%.1f)" % [name, RESPAWN_Y])

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1

	if _flash_timer > 0.0:
		_flash_timer -= delta
		if _flash_timer <= 0.0:
			_set_flash(false)

	if _dead:
		_death_timer -= delta
		if _death_timer < 0.5:
			global_position.y -= delta * 0.6 # 消える前に少し沈む
		move_and_slide()
		if _death_timer <= 0.0:
			queue_free()
		return

	_attack_cooldown = max(_attack_cooldown - delta, 0.0)
	_action_timer = max(_action_timer - delta, 0.0)
	_knockback = _knockback.move_toward(Vector3.ZERO, 26.0 * delta)

	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		velocity.x = _knockback.x
		velocity.z = _knockback.z
		move_and_slide()
		return
	var target := players[0] as Node3D
	var to_target := target.global_position - global_position
	to_target.y = 0
	var dist := to_target.length()

	if dist > STOP_DISTANCE:
		var dir := to_target.normalized()
		velocity.x = dir.x * SPEED + _knockback.x
		velocity.z = dir.z * SPEED + _knockback.z
		model.rotation.y = lerp_angle(model.rotation.y, atan2(dir.x, dir.z), 1.0 - pow(0.001, delta))
		if anim and _action_timer <= 0.0 and anim.current_animation != "Walking_B":
			anim.play("Walking_B", 0.15)
	else:
		velocity.x = _knockback.x
		velocity.z = _knockback.z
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
