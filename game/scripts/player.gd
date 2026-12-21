extends CharacterBody3D
## プレイヤー（剣＋銃アクション）
## - WASD/左スティックで移動（カメラ基準・スティックの倒し量で速度が変わる）
## - 剣：振った瞬間に前方の近距離範囲へダメージ＋大きめのノックバック
## - 銃：最も近い敵へ自動照準して実弾を発射（トレーサー＋マズルフラッシュ）
## - 回避：短距離ダッシュ
## カメラは scenes/main.tscn の CameraRig が担当する。

const WALK_SPEED := 3.8
const RUN_SPEED := 6.4
const ACCEL := 42.0 ## 速度の立ち上がり・止まりの速さ（大きいほどキビキビ）
const DODGE_SPEED := 10.0

const MELEE_DAMAGE := 40
const MELEE_RANGE := 2.5
const MELEE_ARC_DOT := 0.15 ## 前方何度まで当たるか（cos相当。0.15≒±81°）
const MELEE_HIT_DELAY := 0.15 ## 振り始めてから判定が出るまでの秒数
const MELEE_KNOCKBACK := 7.0

const GUN_DAMAGE := 25
const GUN_RANGE := 32.0
const GUN_COOLDOWN := 0.32
const GUN_KNOCKBACK := 3.0
const BULLET_SPEED := 48.0

## 落下時の安全網：この高さ以下に落ちたら広場の中心へ戻す（速度もリセット）
const RESPAWN_Y := -8.0
const RESPAWN_POS := Vector3(0, 1.0, 0)

const BulletScript := preload("res://scripts/bullet.gd")

## KayKitモデルが逆向きに見える場合は PI を入れる
@export var face_offset := 0.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var model: Node3D = $Model
@onready var anim: AnimationPlayer = $Model.find_child("AnimationPlayer", true, false)

var _action_timer := 0.0
var _dodge_dir := Vector3.ZERO
var _dodge_timer := 0.0
var _gun_cooldown := 0.0
var _gun_held := false ## 銃ボタンが押されている間 true（連射用）
var _melee_timer := -1.0

## HUD表示用カウンタ（touch_controls が読む）
var shots_fired := 0
var shots_hit := 0
var _rig: Node3D
var _flash_mesh: MeshInstance3D
var _flash_timer := 0.0

func _ready() -> void:
	add_to_group("player")
	if anim:
		anim.play("Idle")
	# マズルフラッシュ（発光球。発射時に一瞬だけ表示する）
	_flash_mesh = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.17
	sm.height = 0.34
	_flash_mesh.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.85, 0.4)
	_flash_mesh.material_override = mat
	_flash_mesh.visible = false
	add_child(_flash_mesh)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack_melee"):
		perform_melee()
	if event.is_action_pressed("attack_ranged"):
		perform_ranged()
	if event.is_action_pressed("dodge"):
		perform_dodge()

## タッチUI（touch_controls）からも呼ばれる公開API
func perform_melee() -> void:
	if _action_timer > 0.0:
		return
	_action_timer = 0.45
	if anim and anim.has_animation("1H_Melee_Attack_Slice_Horizontal"):
		anim.play("1H_Melee_Attack_Slice_Horizontal")
	# 近くに敵がいればそちらを向いてから振る
	var near := _nearest_enemy(3.4)
	if near:
		_face_toward(near.global_position)
	_melee_timer = MELEE_HIT_DELAY

## 銃ボタンの押下状態をタッチUIから直接受ける。
## 押した瞬間に必ず1発撃ち、押している間はクールダウン間隔で連射する。
func set_gun_trigger(held: bool) -> void:
	_gun_held = held
	if held:
		perform_ranged()

## 弾が敵に命中したときに bullet.gd から呼ばれる（HUDカウンタ用）
func register_gun_hit() -> void:
	shots_hit += 1

func perform_ranged() -> void:
	if _gun_cooldown > 0.0 or _dodge_timer > 0.0:
		return
	_gun_cooldown = GUN_COOLDOWN
	shots_fired += 1
	if _action_timer <= 0.0:
		_action_timer = 0.3
		if anim and anim.has_animation("1H_Ranged_Shoot"):
			anim.play("1H_Ranged_Shoot")
	var target := _nearest_enemy(GUN_RANGE)
	var aim_point: Vector3
	if target:
		_face_toward(target.global_position)
		aim_point = target.global_position + Vector3(0, 1.0, 0)
	else:
		aim_point = global_position + Vector3(0, 1.2, 0) + _facing() * 20.0
	var muzzle := global_position + Vector3(0, 1.35, 0) + _facing() * 0.7
	_show_flash()
	var bullet: Node3D = BulletScript.new()
	bullet.setup(muzzle, aim_point, BULLET_SPEED, GUN_DAMAGE, self)
	get_parent().add_child(bullet)
	print("[COMBAT] player fired gun (target=%s)" % (target.name if target else "none"))

func perform_dodge() -> void:
	_start_dodge()

func _start_dodge() -> void:
	if _dodge_timer > 0.0:
		return
	var input_dir := _input_direction()
	_dodge_dir = input_dir.normalized() if input_dir.length() > 0.1 else _facing()
	_dodge_timer = 0.28
	if anim and anim.has_animation("Dodge_Forward"):
		anim.play("Dodge_Forward")
	_action_timer = 0.28

func _facing() -> Vector3:
	var f := model.global_transform.basis.z
	f.y = 0.0
	return f.normalized() if f.length() > 0.01 else Vector3.FORWARD

func _face_toward(world_pos: Vector3) -> void:
	var d := world_pos - global_position
	d.y = 0.0
	if d.length() > 0.05:
		model.rotation.y = atan2(d.x, d.z) + face_offset

func _nearest_enemy(max_dist: float) -> Node3D:
	var best: Node3D = null
	var best_d := max_dist
	for e in get_tree().get_nodes_in_group("enemy"):
		var enemy := e as Node3D
		if enemy == null or not enemy.has_method("is_alive"):
			continue
		if not bool(enemy.call("is_alive")):
			continue
		var d := global_position - enemy.global_position
		d.y = 0.0
		if d.length() < best_d:
			best_d = d.length()
			best = enemy
	return best

func _show_flash() -> void:
	var f := _facing()
	_flash_mesh.position = Vector3(f.x * 0.7, 1.35, f.z * 0.7)
	_flash_mesh.visible = true
	_flash_timer = 0.05

func _apply_melee_hit() -> void:
	var facing := _facing()
	var hit := 0
	for e in get_tree().get_nodes_in_group("enemy"):
		var enemy := e as Node3D
		if enemy == null or not enemy.has_method("is_alive"):
			continue
		if not bool(enemy.call("is_alive")):
			continue
		var to := enemy.global_position - global_position
		var dy: float = absf(to.y)
		to.y = 0.0
		var dist := to.length()
		if dist > MELEE_RANGE or dy > 1.6:
			continue
		if dist > 0.9 and to.normalized().dot(facing) < MELEE_ARC_DOT:
			continue
		enemy.call("take_damage", MELEE_DAMAGE, global_position, MELEE_KNOCKBACK)
		hit += 1
	print("[COMBAT] melee swing hit %d enemy(ies)" % hit)

func _input_direction() -> Vector3:
	var iv := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if _rig == null:
		_rig = get_tree().get_first_node_in_group("camera_rig") as Node3D
	var basis_yaw := _rig.global_transform.basis if _rig else global_transform.basis
	var forward := -basis_yaw.z
	var right := basis_yaw.x
	forward.y = 0
	right.y = 0
	return (right.normalized() * iv.x + forward.normalized() * -iv.y)

func _physics_process(delta: float) -> void:
	# 安全網：広場の外などに落ちたら中心へ戻す（無限落下の防止）
	if global_position.y < RESPAWN_Y:
		global_position = RESPAWN_POS
		velocity = Vector3.ZERO
		_dodge_timer = 0.0
		print("[SAFETY] player respawned (fell below y=%.1f)" % RESPAWN_Y)

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1

	_action_timer = max(_action_timer - delta, 0.0)
	_gun_cooldown = max(_gun_cooldown - delta, 0.0)
	# 銃ボタンを押している間は連射（クールダウンは perform_ranged 側で管理）
	if _gun_held:
		perform_ranged()
	if _flash_timer > 0.0:
		_flash_timer -= delta
		if _flash_timer <= 0.0:
			_flash_mesh.visible = false
	if _melee_timer > 0.0:
		_melee_timer -= delta
		if _melee_timer <= 0.0:
			_apply_melee_hit()

	var dir := _input_direction()
	var mag: float = clampf(dir.length(), 0.0, 1.0)

	if _dodge_timer > 0.0:
		_dodge_timer -= delta
		velocity.x = _dodge_dir.x * DODGE_SPEED
		velocity.z = _dodge_dir.z * DODGE_SPEED
	else:
		var target := Vector3.ZERO
		if mag > 0.03:
			# スティックを80%倒せば最高速。倒し量に応じて速度が滑らかに変わる
			var speed_factor: float = clampf(mag * 1.25, 0.0, 1.0)
			target = dir.normalized() * RUN_SPEED * speed_factor
		velocity.x = move_toward(velocity.x, target.x, ACCEL * delta)
		velocity.z = move_toward(velocity.z, target.z, ACCEL * delta)

	if dir.length() > 0.1 and _melee_timer <= 0.0:
		var target_yaw := atan2(dir.x, dir.z) + face_offset
		model.rotation.y = lerp_angle(model.rotation.y, target_yaw, 1.0 - pow(0.000001, delta))

	move_and_slide()
	_update_animation()

func _update_animation() -> void:
	if anim == null or _action_timer > 0.0:
		return
	var planar := Vector2(velocity.x, velocity.z).length()
	var want := "Idle"
	if planar > 3.6:
		want = "Running_A"
	elif planar > 0.4:
		want = "Walking_A"
	if anim.current_animation != want and anim.has_animation(want):
		anim.play(want, 0.15)
