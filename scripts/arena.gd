extends Node3D

const GROUND_PATH := "res://assets/06_NATURE/Ground_Grass.glb"
const PLAYER_SCENE := "res://scenes/player.tscn"
const ENEMY_SCENE := "res://scenes/enemy.tscn"
const MENU_SCENE := "res://scenes/main_menu.tscn"
const JOYSTICK_SCRIPT := "res://scripts/ui/virtual_joystick.gd"
const WAVE_SCRIPT := "res://scripts/gameplay/wave_manager.gd"
const SPAWN_POINTS := [
	Vector3(-15, 0, -15), Vector3(15, 0, -15),
	Vector3(-15, 0, 15), Vector3(15, 0, 15),
]

var player: Node3D
var wave_manager
var hp_label: Label
var wave_label: Label
var enemy_label: Label
var game_over := false


func _ready() -> void:
	_setup_input()
	_build_world()
	_build_hud()
	_spawn_player()
	_build_waves()
	get_tree().create_timer(2.0).timeout.connect(wave_manager.start_next_wave)


func _process(_delta: float) -> void:
	if wave_manager != null:
		enemy_label.text = "Musuh: %d" % wave_manager.alive


# Action input untuk keyboard. Joystick Android memakai action yang sama.
func _setup_input() -> void:
	var bindings := {
		"move_forward": KEY_W,
		"move_back": KEY_S,
		"move_left": KEY_A,
		"move_right": KEY_D,
		"jump": KEY_SPACE,
	}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var ev := InputEventKey.new()
			ev.keycode = bindings[action]
			InputMap.action_add_event(action, ev)


func _build_world() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.7, 0.85)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1, 1, 1)
	env.ambient_light_energy = 0.7
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.shadow_enabled = true
	add_child(sun)

	var ground_scene := load(GROUND_PATH) as PackedScene
	if ground_scene != null:
		add_child(ground_scene.instantiate())
	else:
		push_error("Asset lantai tidak ditemukan: " + GROUND_PATH)

	# Collision lantai. Model GLB tidak punya collision sendiri.
	var floor_body := StaticBody3D.new()
	var floor_shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(40, 1, 40)
	floor_shape.shape = box
	floor_shape.position = Vector3(0, -0.5, 0)
	floor_body.add_child(floor_shape)
	add_child(floor_body)

	# Navigation untuk musuh. Permukaannya sama dengan lantai di atas.
	var nav_region := NavigationRegion3D.new()
	var nav_mesh := NavigationMesh.new()
	nav_mesh.vertices = PackedVector3Array([
		Vector3(-20, 0, -20), Vector3(20, 0, -20),
		Vector3(20, 0, 20), Vector3(-20, 0, 20),
	])
	nav_mesh.add_polygon(PackedInt32Array([0, 1, 2]))
	nav_mesh.add_polygon(PackedInt32Array([0, 2, 3]))
	nav_region.navigation_mesh = nav_mesh
	add_child(nav_region)


func _build_hud() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)

	hp_label = Label.new()
	hp_label.position = Vector2(20, 20)
	ui.add_child(hp_label)

	wave_label = Label.new()
	wave_label.position = Vector2(20, 60)
	ui.add_child(wave_label)

	enemy_label = Label.new()
	enemy_label.position = Vector2(20, 100)
	ui.add_child(enemy_label)

	var back_button := Button.new()
	back_button.text = "KEMBALI"
	back_button.position = Vector2(480, 20)
	back_button.custom_minimum_size = Vector2(200, 80)
	back_button.pressed.connect(_on_back_pressed)
	ui.add_child(back_button)

	var attack_button := Button.new()
	attack_button.text = "SERANG"
	attack_button.position = Vector2(520, 1000)
	attack_button.custom_minimum_size = Vector2(180, 180)
	attack_button.pressed.connect(_on_attack_pressed)
	ui.add_child(attack_button)

	var joystick := Control.new()
	joystick.set_script(load(JOYSTICK_SCRIPT))
	joystick.position = Vector2(40, 980)
	ui.add_child(joystick)


func _spawn_player() -> void:
	var player_scene := load(PLAYER_SCENE) as PackedScene
	if player_scene == null:
		push_error("Scene pemain tidak ditemukan: " + PLAYER_SCENE)
		return
	player = player_scene.instantiate()
	add_child(player)
	player.global_position = Vector3(0, 1, 0)

	var health := player.get_node("HealthSystem")
	health.health_changed.connect(_on_player_health)
	health.died.connect(_on_player_died)
	_on_player_health(health.health, health.max_health)


func _build_waves() -> void:
	wave_manager = Node.new()
	wave_manager.set_script(load(WAVE_SCRIPT))
	wave_manager.enemy_scene = load(ENEMY_SCENE)
	wave_manager.enemies_per_wave = 3

	var points: Array[Node3D] = []
	for pos in SPAWN_POINTS:
		var marker := Node3D.new()
		marker.position = pos
		add_child(marker)
		points.append(marker)
	wave_manager.spawn_points = points
	add_child(wave_manager)

	wave_manager.wave_started.connect(_on_wave_started)
	wave_manager.wave_completed.connect(_on_wave_completed)


func _on_player_health(value, maximum) -> void:
	hp_label.text = "HP: %d / %d" % [int(value), int(maximum)]


func _on_wave_started(number: int) -> void:
	wave_label.text = "Wave %d" % number


func _on_wave_completed(_number: int) -> void:
	if not game_over:
		get_tree().create_timer(3.0).timeout.connect(wave_manager.start_next_wave)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MENU_SCENE)


func _on_attack_pressed() -> void:
	if player != null and not game_over:
		player.get_node("PlayerAttack").attack()


func _on_player_died() -> void:
	game_over = true
	wave_label.text = "KALAH"
	if player != null:
		player.set_physics_process(false)
