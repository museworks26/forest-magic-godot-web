extends Node3D
## 広場の小物配置（Kenney Nature Kit / CC0）
## 中央は戦闘用に空け、周囲に木・岩・キノコなどを並べる。

const PROPS: Array = [
	# [パス, x, z, 回転Y(deg), スケール]
	["res://assets/nature/tree_oak.glb", -14.0, -12.0, 20.0, 1.6],
	["res://assets/nature/tree_pineTallA.glb", 13.0, -14.0, -35.0, 1.4],
	["res://assets/nature/tree_default.glb", -18.0, 2.0, 80.0, 1.5],
	["res://assets/nature/tree_fat.glb", 17.0, 6.0, 140.0, 1.5],
	["res://assets/nature/tree_detailed.glb", -10.0, 15.0, -60.0, 1.4],
	["res://assets/nature/tree_pineTallA.glb", 9.0, 16.0, 10.0, 1.3],
	["res://assets/nature/rock_largeA.glb", -8.0, -16.0, 45.0, 1.8],
	["res://assets/nature/rock_smallA.glb", 15.0, -6.0, 0.0, 1.2],
	["res://assets/nature/stone_smallA.glb", -16.0, -5.0, 70.0, 1.4],
	["res://assets/nature/rock_smallTopA.glb", 6.0, -11.0, 110.0, 1.1],
	["res://assets/nature/mushroom_red.glb", -5.5, 8.0, 0.0, 1.6],
	["res://assets/nature/mushroom_redGroup.glb", 7.5, 9.5, 30.0, 1.4],
	["res://assets/nature/mushroom_tan.glb", 4.0, -8.5, 0.0, 1.5],
	["res://assets/nature/plant_bushLarge.glb", -12.0, 9.0, 15.0, 1.3],
	["res://assets/nature/plant_bush.glb", 12.0, 12.0, -25.0, 1.2],
	["res://assets/nature/stump_round.glb", -6.0, -6.5, 55.0, 1.3],
	["res://assets/nature/log.glb", 10.5, -2.0, 85.0, 1.2],
	["res://assets/nature/flower_redA.glb", -3.0, 12.5, 0.0, 1.6],
	["res://assets/nature/flower_purpleA.glb", 3.5, 13.0, 0.0, 1.6],
	["res://assets/nature/flower_yellowA.glb", -11.0, -2.5, 0.0, 1.6],
	["res://assets/nature/grass_large.glb", 8.0, 3.0, 0.0, 1.8],
	["res://assets/nature/grass_large.glb", -9.0, -11.0, 40.0, 1.8],
]

func _ready() -> void:
	for entry in PROPS:
		var scene := load(entry[0]) as PackedScene
		if scene == null:
			push_warning("props: failed to load %s" % entry[0])
			continue
		var node := scene.instantiate() as Node3D
		node.position = Vector3(entry[1], 0.0, entry[2])
		node.rotation_degrees.y = entry[3]
		var s := float(entry[4])
		node.scale = Vector3(s, s, s)
		add_child(node)
