extends Node3D

const PLAYER_SCENE := "res://scenes/player.tscn"
const BOSS_SCENE := "res://scenes/boss.tscn"
const MENU_SCENE := "res://scenes/main_menu.tscn"
const JOYSTICK_SCRIPT := "res://scripts/ui/virtual_joystick.gd"
const WAVE_SCRIPT := "res://scripts/gameplay/wave_manager.gd"
const PAUSE_SCRIPT := "res://scripts/ui/pause_controller.gd"
const SETTINGS_SCRIPT := "res://scripts/ui/settings_controller.gd"
const VICTORY_SCRIPT := "res://scripts/ui/victory_controller.gd"
const SPAWN_POINTS := [
    Vector3(-15, 0, -15), Vector3(15, 0, -15),
    Vector3(-15, 0, 15), Vector3(15, 0, 15),
]
# Wave biasa. Setelah wave terakhir, boss muncul otomatis.
const WAVES := [
    {"scene": "res://scenes/enemy.tscn", "count": 3},
    {"scene": "res://scenes/enemy.tscn", "count": 5},
    {"scene": "res://scenes/enemy_elite.tscn", "count": 3},
    {"scene": "res://scenes/enemy_mini.tscn", "count": 1},
]
const REWARD_COINS := 100
const HALF := 20.0
const SKY_PATH := "res://assets/09_HDRI/Kloofendal_48d_Partly_Cloudy_Pure_Sky.hdr"
const GROUND_PATH := "res://assets/06_NATURE/Ground_Grass.glb"
const WALL_PATH := "res://assets/05_ARENA/Wall.glb"
const PILLAR_PATH := "res://assets/05_ARENA/Pillar.glb"
const TREE_PATH := "res://assets/05_ARENA/Tree_Shrub.glb"
const PALM_PATH := "res://assets/07_PROPS/Environment_Palm_Tree_2.glb"
const BUSH_PATH := "res://assets/07_PROPS/Bush.glb"
const ROCK_LARGE_PATH := "res://assets/06_NATURE/Rock_Large_A.glb"
const ROCK_TALL_PATH := "res://assets/06_NATURE/Rock_Tall_D.glb"

var player
var wave_manager
var hp_label: Label
var wave_label: Label
var enemy_label: Label
var message_label: Label
var boss_bar: ProgressBar
var pause_panel
var settings_panel
var victory_panel
var victory_label: Label
var volume_slider: HSlider
var quality_option: OptionButton
var game_over := false
var boss_hooked := false
var hp_bar: ProgressBar
var boss_panel: VBoxContainer
var combo_label: Label
var combo_count := 0
var combo_timer := 0.0
var bar_layer: CanvasLayer
var bars := {}
var tracked := {}

# Dekorasi tambahan dari asset. Tanpa collision agar tidak menghalangi jalan.
const EXTRA_PROPS := [
    ["res://assets/06_NATURE/Rock_Small_A.glb", Vector3(-4, 0, 8), 20.0, false],
    ["res://assets/06_NATURE/Rock_Small_B.glb", Vector3(5, 0, 3), 110.0, false],
    ["res://assets/06_NATURE/Rock_Small_Top_A.glb", Vector3(-16, 0, -4), 60.0, false],
    ["res://assets/06_NATURE/Rock_Small_F.glb", Vector3(12, 0, -15), 0.0, false],
    ["res://assets/06_NATURE/Rock_Small_D.glb", Vector3(-12, 0, -8), 0.0, false],
    ["res://assets/05_ARENA/Tree_Shrub.glb", Vector3(-17, 0, 14), 0.0, false],
    ["res://assets/07_PROPS/Bush.glb", Vector3(3, 0, -4), 0.0, false],
    ["res://assets/07_PROPS/Bush.glb", Vector3(-7, 0, -2), 0.0, false],
    ["res://assets/07_PROPS/Bush.glb", Vector3(16, 0, 10), 0.0, false],
]


func _ready() -> void:
    _setup_input()
    _build_world()
    _build_hud()
    _build_panels()
    _apply_saved_settings()
    _spawn_player()
    _build_waves()
    get_tree().create_timer(2.0).timeout.connect(wave_manager.start_next_wave)


func _process(delta: float) -> void:
    if wave_manager != null:
        enemy_label.text = "Musuh: %d" % wave_manager.alive
    _hook_boss()
    _update_enemies()
    if combo_timer > 0.0:
        combo_timer -= delta
        if combo_timer <= 0.0:
            combo_count = 0
            _refresh_combo()


# ---------- Input ----------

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


# ---------- HUD dan panel ----------

func _build_hud() -> void:
    var ui := CanvasLayer.new()
    add_child(ui)

    bar_layer = CanvasLayer.new()
    bar_layer.layer = 2
    add_child(bar_layer)

    # Kiri atas: HP dan info wave
    var top_left := HudKit.panel(Color(0.08, 0.1, 0.14, 0.78), 18)
    top_left.position = Vector2(16, 16)
    top_left.custom_minimum_size = Vector2(440, 0)
    ui.add_child(top_left)
    var tl_box := VBoxContainer.new()
    tl_box.add_theme_constant_override("separation", 6)
    top_left.add_child(tl_box)
    hp_bar = HudKit.bar(Color(0.9, 0.22, 0.22), Vector2(400, 34))
    tl_box.add_child(hp_bar)
    hp_label = HudKit.label("HP", 24, Color.WHITE)
    tl_box.add_child(hp_label)
    wave_label = HudKit.label("Wave", 26, Color(1.0, 0.85, 0.3))
    tl_box.add_child(wave_label)
    enemy_label = HudKit.label("Musuh", 22, Color(0.85, 0.9, 1.0))
    tl_box.add_child(enemy_label)

    # Kanan atas: pause
    _hud_round(ui, "II", 84, Vector2(620, 16), Color(0.2, 0.25, 0.32), _on_pause_pressed)

    # Atas tengah: bar HP boss, hanya muncul saat boss hadir
    boss_panel = VBoxContainer.new()
    boss_panel.position = Vector2(120, 130)
    boss_panel.custom_minimum_size = Vector2(480, 0)
    boss_panel.visible = false
    ui.add_child(boss_panel)
    boss_panel.add_child(HudKit.label("BOSS", 26, Color(1, 0.9, 0.9)))
    boss_bar = HudKit.bar(Color(0.8, 0.15, 0.15), Vector2(480, 26))
    boss_panel.add_child(boss_bar)

    # Combo
    combo_label = HudKit.label("", 64, Color(1.0, 0.85, 0.2))
    combo_label.position = Vector2(300, 300)
    combo_label.visible = false
    ui.add_child(combo_label)

    message_label = HudKit.label("", 48, Color.WHITE)
    message_label.position = Vector2(120, 560)
    message_label.custom_minimum_size = Vector2(480, 0)
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    ui.add_child(message_label)

    # Tombol aksi: lingkaran besar di kanan bawah
    _hud_round(ui, "SERANG", 200, Vector2(504, 1040), Color(0.85, 0.3, 0.2), _on_attack_pressed)
    _hud_round(ui, "SKILL", 150, Vector2(334, 1065), Color(0.25, 0.5, 0.95), _on_skill_pressed)
    _hud_round(ui, "ULTI", 150, Vector2(334, 880), Color(0.6, 0.3, 0.9), _on_ulti_pressed)
    _hud_round(ui, "DODGE", 120, Vector2(584, 900), Color(0.3, 0.7, 0.5), _on_dodge_pressed)
    _hud_round(ui, "LOMPAT", 120, Vector2(584, 760), Color(0.95, 0.7, 0.2), _on_jump_pressed)

    var joystick := Control.new()
    joystick.set_script(load(JOYSTICK_SCRIPT))
    joystick.position = Vector2(40, 980)
    ui.add_child(joystick)


func _hud_round(parent: Node, text: String, diameter: float, pos: Vector2, color: Color, handler: Callable) -> Button:
    var button := HudKit.round_button(text, diameter, color)
    button.position = pos
    button.pressed.connect(handler)
    parent.add_child(button)
    return button


func _build_panels() -> void:
    # Panel di atas HUD dan tetap bisa ditekan saat game di-pause.
    var menus := CanvasLayer.new()
    menus.layer = 10
    add_child(menus)

    pause_panel = Control.new()
    pause_panel.set_script(load(PAUSE_SCRIPT))
    pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS
    pause_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
    pause_panel.menu_scene = MENU_SCENE
    menus.add_child(pause_panel)
    _dim(pause_panel)
    var pause_box := _column(pause_panel)
    _menu_label(pause_box, "JEDA", 56)
    _menu_button(pause_box, "LANJUT", _on_resume_pressed)
    _menu_button(pause_box, "PENGATURAN", _on_open_settings)
    _menu_button(pause_box, "KEMBALI", _on_back_pressed)

    settings_panel = Control.new()
    settings_panel.set_script(load(SETTINGS_SCRIPT))
    settings_panel.process_mode = Node.PROCESS_MODE_ALWAYS
    settings_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
    menus.add_child(settings_panel)
    _dim(settings_panel)
    var settings_box := _column(settings_panel)
    _menu_label(settings_box, "PENGATURAN", 48)
    _menu_label(settings_box, "Volume", 32)
    volume_slider = HSlider.new()
    volume_slider.min_value = 0.0
    volume_slider.max_value = 1.0
    volume_slider.step = 0.05
    volume_slider.custom_minimum_size = Vector2(400, 60)
    volume_slider.value_changed.connect(_on_volume_changed)
    settings_box.add_child(volume_slider)
    _menu_label(settings_box, "Kualitas grafis", 32)
    quality_option = OptionButton.new()
    quality_option.add_item("Rendah")
    quality_option.add_item("Sedang")
    quality_option.add_item("Tinggi")
    quality_option.custom_minimum_size = Vector2(400, 80)
    quality_option.item_selected.connect(_on_quality_selected)
    settings_box.add_child(quality_option)
    _menu_button(settings_box, "KEMBALI", _on_close_settings)
    settings_panel.visible = false

    victory_panel = Control.new()
    victory_panel.set_script(load(VICTORY_SCRIPT))
    victory_panel.process_mode = Node.PROCESS_MODE_ALWAYS
    victory_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
    menus.add_child(victory_panel)
    _dim(victory_panel)
    var victory_box := _column(victory_panel)
    victory_label = _menu_label(victory_box, "MENANG!", 56)
    _menu_button(victory_box, "KEMBALI KE MENU", _on_back_pressed)


func _apply_saved_settings() -> void:
    volume_slider.set_value_no_signal(SaveData.volume)
    quality_option.select(SaveData.quality)
    settings_panel.set_master_volume(SaveData.volume)
    settings_panel.set_graphics_quality(SaveData.quality)


func _label(parent: Node, pos: Vector2, font_size: int) -> Label:
    var label := Label.new()
    label.position = pos
    label.add_theme_font_size_override("font_size", font_size)
    parent.add_child(label)
    return label


func _menu_label(parent: Node, text: String, font_size: int) -> Label:
    var label := Label.new()
    label.text = text
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.add_theme_font_size_override("font_size", font_size)
    parent.add_child(label)
    return label


func _hud_button(parent: Node, text: String, pos: Vector2, size: Vector2, handler: Callable) -> Button:
    var button := Button.new()
    button.text = text
    button.position = pos
    button.custom_minimum_size = size
    button.pressed.connect(handler)
    parent.add_child(button)
    return button


func _menu_button(parent: Node, text: String, handler: Callable) -> Button:
    var button := Button.new()
    button.text = text
    button.custom_minimum_size = Vector2(420, 110)
    button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    button.add_theme_font_size_override("font_size", 36)
    button.pressed.connect(handler)
    parent.add_child(button)
    return button


func _column(parent: Control) -> VBoxContainer:
    var box := VBoxContainer.new()
    box.set_anchors_preset(Control.PRESET_FULL_RECT)
    box.alignment = BoxContainer.ALIGNMENT_CENTER
    box.add_theme_constant_override("separation", 24)
    parent.add_child(box)
    return box


func _dim(parent: Control) -> void:
    var bg := ColorRect.new()
    bg.color = Color(0, 0, 0, 0.6)
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    parent.add_child(bg)


# ---------- Dunia dan dekorasi ----------

func _build_world() -> void:
    var sky_material := PanoramaSkyMaterial.new()
    sky_material.panorama = load(SKY_PATH) as Texture2D
    var sky := Sky.new()
    sky.sky_material = sky_material

    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    env.ambient_light_energy = 0.8
    env.tonemap_mode = Environment.TONE_MAPPER_ACES
    env.glow_enabled = true
    env.glow_intensity = 0.6
    env.glow_bloom = 0.1
    env.fog_enabled = true
    env.fog_density = 0.008
    env.fog_light_color = Color(0.8, 0.86, 0.92)
    env.adjustment_enabled = true
    env.adjustment_saturation = 1.15
    env.adjustment_contrast = 1.05
    var world_env := WorldEnvironment.new()
    world_env.environment = env
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-50, 30, 0)
    sun.light_energy = 1.2
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 60.0
    add_child(sun)

    _build_decor()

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


func _build_decor() -> void:
    _build_ground()
    _build_walls()
    for pos in [Vector3(-10, 0, -10), Vector3(10, 0, -10), Vector3(-10, 0, 10), Vector3(10, 0, 10)]:
        _place(PILLAR_PATH, pos, 0.0, true)
    _place(ROCK_LARGE_PATH, Vector3(-8, 0, 4), 30.0, true)
    _place(ROCK_TALL_PATH, Vector3(9, 0, -6), 0.0, true)
    _place(TREE_PATH, Vector3(-14, 0, 0), 0.0, false)
    _place(TREE_PATH, Vector3(14, 0, 4), 0.0, false)
    _place(PALM_PATH, Vector3(-13, 0, -13), 0.0, false)
    _place(PALM_PATH, Vector3(13, 0, 13), 0.0, false)
    for pos in [Vector3(-5, 0, -16), Vector3(6, 0, 15), Vector3(-16, 0, 8)]:
        _place(BUSH_PATH, pos, 0.0, false)
    for entry in EXTRA_PROPS:
        _place(entry[0], entry[1], entry[2], entry[3])


func _build_ground() -> void:
    var tile := _measure(GROUND_PATH)
    if tile.x < 0.5 or tile.z < 0.5:
        push_error("Asset lantai tidak terbaca: " + GROUND_PATH)
        return
    var nx := clampi(int(ceil(2.0 * HALF / tile.x)), 1, 12)
    var nz := clampi(int(ceil(2.0 * HALF / tile.z)), 1, 12)
    for ix in range(nx):
        for iz in range(nz):
            var px := -HALF + tile.x * (ix + 0.5)
            var pz := -HALF + tile.z * (iz + 0.5)
            _place(GROUND_PATH, Vector3(px, 0, pz), 0.0, false)


func _build_walls() -> void:
    var wall := _measure(WALL_PATH)
    if wall.x < 0.5:
        return
    var count := clampi(int(ceil(2.0 * HALF / wall.x)), 1, 30)
    var step := 2.0 * HALF / count
    for i in range(count):
        var t := -HALF + step * (i + 0.5)
        _place(WALL_PATH, Vector3(t, 0, -HALF), 0.0, true)
        _place(WALL_PATH, Vector3(t, 0, HALF), 0.0, true)
        _place(WALL_PATH, Vector3(-HALF, 0, t), 90.0, true)
        _place(WALL_PATH, Vector3(HALF, 0, t), 90.0, true)


# Pusat horizontal di pos, dasar menyentuh lantai. collide = true membuat StaticBody3D sebesar asset.
func _place(path: String, pos: Vector3, yaw: float, collide: bool) -> Vector3:
    var piece := _instance(path)
    if piece == null:
        return Vector3.ZERO
    piece.rotation_degrees.y = yaw
    add_child(piece)

    var box := _local_aabb(piece)
    var center := box.get_center()
    piece.position = pos - piece.basis * Vector3(center.x, box.position.y, center.z)

    if collide and box.size.length() > 0.01:
        var world_size: Vector3 = piece.basis * box.size
        var shape := BoxShape3D.new()
        shape.size = Vector3(absf(world_size.x), absf(world_size.y), absf(world_size.z))
        var collider := CollisionShape3D.new()
        collider.shape = shape
        var body := StaticBody3D.new()
        body.add_child(collider)
        add_child(body)
        body.position = Vector3(pos.x, shape.size.y * 0.5, pos.z)
    return box.size


func _measure(path: String) -> Vector3:
    var piece := _instance(path)
    if piece == null:
        return Vector3.ZERO
    add_child(piece)
    var size := _local_aabb(piece).size
    piece.queue_free()
    return size


func _instance(path: String) -> Node3D:
    var packed := load(path) as PackedScene
    if packed == null:
        push_warning("Asset tidak ditemukan: " + path)
        return null
    return packed.instantiate() as Node3D


func _local_aabb(root: Node3D) -> AABB:
    var result := AABB()
    var first := true
    for mi in _mesh_instances(root):
        var local_box: AABB = (root.global_transform.affine_inverse() * mi.global_transform) * mi.get_aabb()
        if first:
            result = local_box
            first = false
        else:
            result = result.merge(local_box)
    return result


func _mesh_instances(node: Node) -> Array:
    var found := []
    if node is MeshInstance3D:
        found.append(node)
    for child in node.get_children():
        found.append_array(_mesh_instances(child))
    return found


# ---------- Pemain dan wave ----------

func _spawn_player() -> void:
    var player_scene := load(PLAYER_SCENE) as PackedScene
    if player_scene == null:
        push_error("Scene pemain tidak ditemukan: " + PLAYER_SCENE)
        return
    player = player_scene.instantiate()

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

    var health = player.get_node("HealthSystem")
    health.health_changed.connect(_on_player_health)
    health.died.connect(_on_player_died)
    _on_player_health(health.health, health.max_health)


func _build_waves() -> void:
    wave_manager = Node.new()
    wave_manager.set_script(load(WAVE_SCRIPT))
    wave_manager.total_waves = WAVES.size()
    wave_manager.boss_scene = load(BOSS_SCENE)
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
    wave_manager.all_waves_completed.connect(_on_victory)


# Dipanggil sebelum musuh muncul. Pack menghitung jumlah = enemies_per_wave + wave - 1.
func _on_wave_started(number: int) -> void:
    var config: Dictionary = WAVES[number - 1]
    wave_manager.enemy_scene = load(config["scene"])
    wave_manager.enemies_per_wave = config["count"] - number + 1
    wave_label.text = "Wave %d / %d" % [number, WAVES.size()]


func _on_wave_completed(_number: int) -> void:
    if game_over:
        return
    # Setelah wave terakhir, start_next_wave memunculkan boss.
    get_tree().create_timer(3.0).timeout.connect(wave_manager.start_next_wave)


func _hook_boss() -> void:
    if boss_hooked:
        return
    var boss = get_tree().get_first_node_in_group("boss")
    if boss == null:
        return
    boss_hooked = true
    wave_label.text = "BOSS"
    boss_panel.visible = true
    boss.health_changed.connect(_on_boss_health)
    _on_boss_health(boss.health, boss.max_health)


func _on_boss_health(value, maximum) -> void:
    boss_bar.max_value = maximum
    boss_bar.value = value


func _on_victory() -> void:
    if game_over:
        return
    game_over = true
    SaveData.coins += REWARD_COINS
    SaveData.unlocked_arena = max(SaveData.unlocked_arena, SaveData.selected_arena + 1)
    SaveData.save_game()
    victory_label.text = "MENANG!\n+%d koin" % REWARD_COINS
    victory_panel.show_victory()


func _on_player_died() -> void:
    if game_over:
        return
    game_over = true
    message_label.text = "KALAH"
    if player != null:
        player.set_physics_process(false)


func _on_player_health(value, maximum) -> void:
    hp_bar.max_value = maximum
    hp_bar.value = value
    hp_label.text = "%d / %d" % [int(value), int(maximum)]


# ---------- Tombol ----------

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


func _on_jump_pressed() -> void:
    if game_over:
        return
    Input.action_press("jump")
    get_tree().create_timer(0.1).timeout.connect(func(): Input.action_release("jump"))


func _on_pause_pressed() -> void:
    if game_over:
        return
    pause_panel.pause_game()


func _on_resume_pressed() -> void:
    pause_panel.resume_game()


func _on_open_settings() -> void:
    pause_panel.visible = false
    settings_panel.visible = true


func _on_close_settings() -> void:
    settings_panel.visible = false
    pause_panel.visible = true


func _on_volume_changed(value: float) -> void:
    SaveData.volume = value
    settings_panel.set_master_volume(value)
    SaveData.save_game()


func _on_quality_selected(index: int) -> void:
    SaveData.quality = index
    settings_panel.set_graphics_quality(index)
    SaveData.save_game()


func _on_back_pressed() -> void:
    get_tree().paused = false
    get_tree().change_scene_to_file(MENU_SCENE)


# ---------- Bar HP musuh dan efek pukulan ----------

func _enemy_nodes() -> Array:
    var nodes := []
    nodes.append_array(get_tree().get_nodes_in_group("enemy"))
    nodes.append_array(get_tree().get_nodes_in_group("boss"))
    return nodes


# Bar HP diproyeksikan dari posisi 3D ke layar. Ledakan kecil saat musuh terkena pukulan,
# dan ledakan lebih besar saat musuh hilang.
func _update_enemies() -> void:
    var camera := get_viewport().get_camera_3d()
    if camera == null:
        return

    var alive := {}
    for node in _enemy_nodes():
        var id: int = node.get_instance_id()
        alive[id] = true
        var hp: float = node.health
        var max_hp: float = node.max_health
        var pos: Vector3 = node.global_position

        if tracked.has(id) and hp < tracked[id]["hp"]:
            _spawn_burst(pos, Color(1.0, 0.75, 0.25), 18)
            _register_hit(tracked[id]["hp"] - hp, pos + Vector3(0, 2.3, 0), camera)
        tracked[id] = {"hp": hp, "pos": pos}

        var bar := _get_bar(id)
        bar.max_value = max_hp
        bar.value = hp
        var head := pos + Vector3(0, 2.3, 0)
        if camera.is_position_behind(head):
            bar.visible = false
        else:
            bar.visible = true
            bar.position = camera.unproject_position(head) - bar.size * 0.5

    for id in tracked.keys():
        if not alive.has(id):
            _spawn_burst(tracked[id]["pos"], Color(1.0, 0.45, 0.15), 40)
            tracked.erase(id)
            if bars.has(id):
                bars[id].queue_free()
                bars.erase(id)


func _get_bar(id: int) -> ProgressBar:
    if not bars.has(id):
        var bar := ProgressBar.new()
        bar.custom_minimum_size = Vector2(90, 12)
        bar.size = Vector2(90, 12)
        bar.show_percentage = false
        bar_layer.add_child(bar)
        bars[id] = bar
    return bars[id]


func _spawn_burst(pos: Vector3, color: Color, amount: int) -> void:
    var particles := GPUParticles3D.new()
    particles.amount = amount
    particles.one_shot = true
    particles.explosiveness = 1.0
    particles.lifetime = 0.6

    var mat := ParticleProcessMaterial.new()
    mat.direction = Vector3(0, 1, 0)
    mat.spread = 180.0
    mat.initial_velocity_min = 2.0
    mat.initial_velocity_max = 5.0
    mat.gravity = Vector3(0, -6, 0)
    mat.scale_min = 0.6
    mat.scale_max = 1.2
    particles.process_material = mat

    var dot := SphereMesh.new()
    dot.radius = 0.06
    dot.height = 0.12
    var dot_mat := StandardMaterial3D.new()
    dot_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    dot_mat.albedo_color = color
    dot_mat.emission_enabled = true
    dot_mat.emission = color
    dot_mat.emission_energy_multiplier = 3.0
    dot.material = dot_mat
    particles.draw_pass_1 = dot

    particles.global_position = pos + Vector3(0, 1.0, 0)
    add_child(particles)
    particles.emitting = true
    get_tree().create_timer(1.5).timeout.connect(particles.queue_free)


# ---------- Combo dan angka damage ----------

func _register_hit(damage: float, head: Vector3, camera: Camera3D) -> void:
    combo_count += 1
    combo_timer = 2.0
    _refresh_combo()
    if camera.is_position_behind(head):
        return
    var label := HudKit.label("-%d" % int(round(damage)), 34, Color(1.0, 0.95, 0.5))
    label.position = camera.unproject_position(head) + Vector2(randf_range(-20.0, 20.0), 0.0)
    bar_layer.add_child(label)
    var tween := create_tween()
    tween.tween_property(label, "position:y", label.position.y - 70.0, 0.8)
    tween.parallel().tween_property(label, "modulate:a", 0.0, 0.8)
    tween.tween_callback(label.queue_free)


func _refresh_combo() -> void:
    combo_label.visible = combo_count >= 2
    if combo_count >= 2:
        combo_label.text = "%d COMBO!" % combo_count
