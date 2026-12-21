extends Node3D
## 銃弾：マズルから目標点へ直進するトレーサー。
## 物理ボディは使わず、毎物理フレームで敵との距離を測って命中判定する
## （高速移動でもすり抜けないようにするため）。

const HIT_RADIUS := 1.2
const HIT_HEIGHT := 1.9

var _start := Vector3.ZERO
var _dir := Vector3.FORWARD
var _speed := 48.0
var _damage := 25
var _life := 1.4
var _shooter: Node3D

## add_child する前に呼ぶ。from から to へ向けて発射する。
func setup(from: Vector3, to: Vector3, speed: float, damage: int, shooter: Node3D) -> void:
	_start = from
	_speed = speed
	_damage = damage
	_shooter = shooter
	_dir = (to - from).normalized()

func _ready() -> void:
	global_position = _start
	look_at(_start + _dir, Vector3.UP)
	# トレーサー本体（発光する細長い箱）
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.07, 0.07, 1.5)
	mi.mesh = box
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.8, 0.35)
	mi.material_override = mat
	add_child(mi)
	# 先端の光
	var tip := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.11
	sph.height = 0.22
	tip.mesh = sph
	tip.material_override = mat
	tip.position = Vector3(0, 0, -0.7)
	add_child(tip)

func _physics_process(delta: float) -> void:
	global_position += _dir * _speed * delta
	_life -= delta
	if _life <= 0.0:
		queue_free()
		return
	for e in get_tree().get_nodes_in_group("enemy"):
		var enemy := e as Node3D
		if enemy == null or not enemy.has_method("is_alive"):
			continue
		if not bool(enemy.call("is_alive")):
			continue
		var d := enemy.global_position - global_position
		if abs(d.y) > HIT_HEIGHT:
			continue
		d.y = 0.0
		if d.length() <= HIT_RADIUS:
			var from_pos := global_position
			if is_instance_valid(_shooter):
				from_pos = _shooter.global_position
				if _shooter.has_method("register_gun_hit"):
					_shooter.call("register_gun_hit")
			enemy.call("take_damage", _damage, from_pos, 3.0)
			queue_free()
			return
