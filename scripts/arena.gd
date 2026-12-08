extends Node3D

const GROUND_PATH := "res://assets/06_NATURE/Ground_Grass.glb"
const PLAYER_SCENE := "res://scenes/player.tscn"
const MENU_SCENE := "res://scenes/main_menu.tscn"
const JOYSTICK_SCRIPT := "res://scripts/ui/virtual_joystick.gd"
const WAVE_SCRIPT := "res://scripts/gameplay/wave_manager.gd"
const SPAWN_POINTS := [
    Vector3(-15, 0, -15), Vector3(15, 0, -15),
    Vector3(-15, 0, 15), Vector3(15, 0, 15),
]
# Setiap wave: scene musuh dan jumlah musuh yang muncul.
const WAVES := [
    {"scene": "res://scenes/enemy.tscn", "count": 3},
    {"scene": "res://scenes/enemy.tscn", "count": 5},
    {"scene": "res://scenes/enemy_elite.tscn", "count": 3},
    {"scene": "res://scenes/enemy_mini.tscn", "count": 1},
    {"scene": "res://scenes/enemy_boss.tscn", "count": 1},
]
const REWARD_COINS := 100

var player: Node3D
var wave_manager
var hp_label: Label
var wave_label: Label
var enemy_label: Label
var message_label: Label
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

    var floor_body := StaticBody3D.new()
    var floor_shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(40, 1, 40)
    floor_shape.shape = box
    floor_shape.position = Vector3(0, -0.5, 0)
    floor_body.add_child(floor_shape)
    add_child(floor_body)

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

    message_label = Label.new()
    message_label.position = Vector2(200, 560)
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.custom_minimum_size = Vector2(320, 0)
    message_label.add_theme_font_size_override("font_size", 48)
    ui.add_child(message_label)

    _make_button(ui, "KEMBALI", Vector2(480, 20), Vector2(200, 80), _on_back_pressed)
    _make_button(ui, "LOMPAT", Vector2(520, 640), Vector2(160, 120), _on_jump_pressed)
    _make_button(ui, "ULTI", Vector2(330, 820), Vector2(160, 160), _on_ulti_pressed)
    _make_button(ui, "DODGE", Vector2(520, 820), Vector2(160, 160), _on_dodge_pressed)
    _make_button(ui, "SKILL", Vector2(330, 1000), Vector2(160, 160), _on_skill_pressed)
    _make_button(ui, "SERANG", Vector2(520, 1000), Vector2(160, 160), _on_attack_pressed)

    var joystick := Control.new()
    joystick.set_script(load(JOYSTICK_SCRIPT))
    joystick.position = Vector2(40, 980)
    ui.add_child(joystick)


func _make_button(parent: Node, text: String, pos: Vector2, size: Vector2, handler: Callable) -> Button:
    var button := Button.new()
    button.text = text
    button.position = pos
    button.custom_minimum_size = size
    button.pressed.connect(handler)
    parent.add_child(button)
    return button


func _spawn_player() -> void:
    var player_scene := load(PLAYER_SCENE) as PackedScene
    if player_scene == null:
        push_error("Scene pemain tidak ditemukan: " + PLAYER_SCENE)
        return
    player = player_scene.instantiate()

    # Ganti model sesuai karakter yang dipilih. Animasi dicari ulang saat masuk tree.
    var old_model: Node = player.get_node("Model")
    player.remove_child(old_model)
    old_model.queue_free()
    var model_scene := load(SaveData.selected_character) as PackedScene
    if model_scene == null:
        push_error("Model karakter tidak ditemukan: " + SaveData.selected_character)
        return
    var new_model := model_scene.instantiate()
    new_model.name = "Model"
    player.add_child(new_model)

    add_child(player)
    player.global_position = Vector3(0, 1, 0)

    var health := player.get_node("HealthSystem")
    health.health_changed.connect(_on_player_health)
    health.died.connect(_on_player_died)
    _on_player_health(health.health, health.max_health)


func _build_waves() -> void:
    wave_manager = Node.new()
    wave_manager.set_script(load(WAVE_SCRIPT))
    wave_manager.enemies_per_wave = WAVES[0]["count"]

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


# Dipanggil sebelum wave_manager memunculkan musuh.
# Pack menghitung total = enemies_per_wave + wave - 1, jadi dikurangi agar pas dengan count.
func _on_wave_started(number: int) -> void:
    var config: Dictionary = WAVES[number - 1]
    wave_manager.enemy_scene = load(config["scene"])
    wave_manager.enemies_per_wave = config["count"] - number + 1
    wave_label.text = "Wave %d / %d" % [number, WAVES.size()]


func _on_wave_completed(number: int) -> void:
    if game_over:
        return
    if number >= WAVES.size():
        _on_victory()
    else:
        get_tree().create_timer(3.0).timeout.connect(wave_manager.start_next_wave)


func _on_victory() -> void:
    game_over = true
    SaveData.coins += REWARD_COINS
    SaveData.unlocked_arena = max(SaveData.unlocked_arena, SaveData.selected_arena + 1)
    SaveData.save_game()
    message_label.text = "MENANG!\n+%d koin" % REWARD_COINS


func _on_player_died() -> void:
    if game_over:
        return
    game_over = true
    message_label.text = "KALAH"
    if player != null:
        player.set_physics_process(false)


func _on_player_health(value, maximum) -> void:
    hp_label.text = "HP: %d / %d" % [int(value), int(maximum)]


func _on_attack_pressed() -> void:
    if player != null and not game_over:
        player.get_node("PlayerCombat").attack()


func _on_skill_pressed() -> void:
    if player != null and not game_over:
        player.get_node("PlayerCombat").skill()


func _on_ulti_pressed() -> void:
    if player != null and not game_over:
        player.get_node("PlayerCombat").ultimate()


func _on_dodge_pressed() -> void:
    if player != null and not game_over:
        player.get_node("PlayerCombat").dodge()


# Tombol lompat: tekan action jump sebentar agar is_action_just_pressed bernilai true.
func _on_jump_pressed() -> void:
    if game_over:
        return
    Input.action_press("jump")
    get_tree().create_timer(0.1).timeout.connect(func(): Input.action_release("jump"))


func _on_back_pressed() -> void:
    get_tree().change_scene_to_file(MENU_SCENE)
