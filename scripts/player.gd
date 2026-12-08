extends Node3D

const MODEL_PATH := "res://assets/01_CHARACTERS/Base_Character.glb"

var anim: AnimationPlayer


func _ready() -> void:
	var packed := load(MODEL_PATH) as PackedScene
	if packed == null:
		push_error("Model pemain tidak ditemukan: " + MODEL_PATH)
		return

	var model := packed.instantiate()
	add_child(model)

	anim = _find_anim_player(model)
	if anim == null:
		push_error("Model pemain tidak punya AnimationPlayer")
		return

	play_anim("Idle")


func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_anim_player(child)
		if found != null:
			return found
	return null


func play_anim(anim_name: String) -> void:
	if anim != null and anim.has_animation(anim_name):
		anim.play(anim_name)
	else:
		push_warning("Animasi tidak ditemukan: " + anim_name)
