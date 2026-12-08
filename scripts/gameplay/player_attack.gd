extends Node

# Serangan dasar pemain. Memukul musuh dalam jarak dan arah pandang.

const RANGE := 2.5
const DAMAGE := 25.0
const COOLDOWN := 0.5
const FACING_THRESHOLD := 0.3

var body: CharacterBody3D
var cooldown := 0.0


func _ready() -> void:
	body = get_parent() as CharacterBody3D


func _process(delta: float) -> void:
	cooldown = max(0.0, cooldown - delta)


func attack() -> void:
	if cooldown > 0.0:
		return
	cooldown = COOLDOWN

	var forward := -body.global_transform.basis.z
	for enemy in get_tree().get_nodes_in_group("enemy"):
		var to_enemy: Vector3 = enemy.global_position - body.global_position
		to_enemy.y = 0.0
		if to_enemy.length() <= RANGE and forward.dot(to_enemy.normalized()) > FACING_THRESHOLD:
			enemy.take_damage(DAMAGE)
