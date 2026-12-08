extends Node3D

const MENU_SCENE := "res://scenes/main_menu.tscn"
const GROUND_PATH := "res://assets/06_NATURE/Ground_Grass.glb"
const PLAYER_SCENE := "res://scenes/player.tscn"


func _ready() -> void:
	_build_ground()
	_spawn_player()

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.shadow_enabled = true
	add_child(sun)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 8, 10)
	camera.rotation_degrees = Vector3(-35, 0, 0)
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


func _build_ground() -> void:
	var ground_scene := load(GROUND_PATH) as PackedScene
	if ground_scene == null:
		push_error("Asset lantai tidak ditemukan: " + GROUND_PATH)
		return
	add_child(ground_scene.instantiate())


func _spawn_player() -> void:
	var player_scene := load(PLAYER_SCENE) as PackedScene
	if player_scene == null:
		push_error("Scene pemain tidak ditemukan: " + PLAYER_SCENE)
		return
	add_child(player_scene.instantiate())


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MENU_SCENE)
