extends Node3D

const MENU_SCENE := "res://scenes/main_menu.tscn"


func _ready() -> void:
	# Lantai sementara. Akan diganti dengan asset dari 06_NATURE dan 05_ARENA.
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(40, 40)
	ground.mesh = plane
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.35, 0.5, 0.3)
	ground.material_override = ground_mat
	add_child(ground)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.shadow_enabled = true
	add_child(sun)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 12, 14)
	camera.rotation_degrees = Vector3(-40, 0, 0)
	add_child(camera)
	camera.current = true

	var ui := CanvasLayer.new()
	add_child(ui)

	var back_button := Button.new()
	back_button.text = "KEMBALI"
	back_button.position = Vector2(20, 20)
	back_button.custom_minimum_size = Vector2(200, 80)
	back_button.pressed.connect(_on_back_pressed)
	ui.add_child(back_button)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MENU_SCENE)
