extends Node

signal wave_started(number)
signal wave_completed(number)
signal all_waves_completed

@export var enemy_scene: PackedScene
@export var boss_scene: PackedScene
@export var spawn_points: Array[Node3D]
@export var total_waves = 5
@export var enemies_per_wave = 3

var current_wave = 0
var alive = 0
var spawning = false

func start_next_wave():
    if spawning or alive > 0:
        return

    if current_wave >= total_waves:
        spawn_boss()
        return

    current_wave += 1
    spawning = true
    wave_started.emit(current_wave)

    await spawn_enemies()
    spawning = false

    if alive == 0:
        finish_wave()

func spawn_enemies():
    if enemy_scene == null or spawn_points.is_empty():
        push_warning("Enemy scene / spawn points belum diatur.")
        return

    var count = enemies_per_wave + current_wave - 1

    for i in range(count):
        var enemy = enemy_scene.instantiate()
        get_tree().current_scene.add_child(enemy)
        enemy.global_position = spawn_points[i % spawn_points.size()].global_position
        alive += 1

        if enemy.has_signal("died"):
            enemy.died.connect(on_enemy_died)

        await get_tree().create_timer(0.8).timeout

func on_enemy_died():
    alive = max(0, alive - 1)
    if alive == 0 and not spawning:
        finish_wave()

func finish_wave():
    wave_completed.emit(current_wave)

func spawn_boss():
    if boss_scene == null or spawn_points.is_empty():
        push_warning("Boss scene belum diatur.")
        return

    var boss = boss_scene.instantiate()
    get_tree().current_scene.add_child(boss)
    boss.global_position = spawn_points[0].global_position
    alive = 1
    boss.died.connect(on_boss_died)

func on_boss_died():
    alive = 0
    all_waves_completed.emit()
