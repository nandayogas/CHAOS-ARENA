extends Node

# Memutar animasi Walk saat bergerak dan Idle saat diam.
# Dipasang sebagai child dari CharacterBody3D (pemain atau musuh).

var body: CharacterBody3D
var anim: AnimationPlayer
var current_anim := ""


func _ready() -> void:
	body = get_parent() as CharacterBody3D
	anim = _find_anim_player(body)
	if anim == null:
		push_warning("AnimationPlayer tidak ditemukan di " + body.name)


func _process(_delta: float) -> void:
	if anim == null or body == null:
		return
	var moving := Vector2(body.velocity.x, body.velocity.z).length() > 0.1
	_play("Walk" if moving else "Idle")


func _play(anim_name: String) -> void:
	if anim_name == current_anim or not anim.has_animation(anim_name):
		return
	current_anim = anim_name
	anim.play(anim_name)


func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_anim_player(child)
		if found != null:
			return found
	return null
