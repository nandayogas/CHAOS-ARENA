extends Node3D

# Kamera third person. Node induk (CharacterBody3D) ikut berputar mengikuti
# arah kamera, sedangkan pivot ini hanya mengatur kemiringan (pitch).
# Di Android, putaran diambil dari geser layar di luar joystick.

@export var sensitivity = 0.003
@export var min_pitch = -80.0
@export var max_pitch = 80.0


func _unhandled_input(event):
	var rel := Vector2.ZERO
	if event is InputEventMouseMotion and not OS.has_feature("mobile"):
		rel = event.relative
	elif event is InputEventScreenDrag:
		rel = event.relative
	else:
		return

	get_parent().rotate_y(-rel.x * sensitivity)
	rotation.x = clamp(
		rotation.x - rel.y * sensitivity,
		deg_to_rad(min_pitch),
		deg_to_rad(max_pitch)
	)
