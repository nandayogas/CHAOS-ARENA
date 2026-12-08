extends Node

signal wave_started(number)
signal wave_completed(number)

@export var enemy_scene: PackedScene
@export var spawn_points: Array[Node3D]
@export var enemies_per_wave = 3

var current_wave = 0
var alive = 0
var spawning = false

func start_next_wave():
    if spawning or alive > 0:
        return
    current_wave += 1
    spawning = true
    wave_started.emit(current_wave)
    spawn_wave()

func spawn_wave():
    if enemy_scene == null or spawn_points.is_empty():
        spawning = false
        push_warning("Enemy scene atau spawn point belum diatur.")
        return

    var total = enemies_per_wave + current_wave - 1

    for i in range(total):
        var enemy = enemy_scene.instantiate()
        get_tree().current_scene.add_child(enemy)
        enemy.global_position = spawn_points[i % spawn_points.size()].global_position

        alive += 1
        if enemy.has_signal("died"):
            enemy.died.connect(on_enemy_died)

        await get_tree().create_timer(0.8).timeout

    spawning = false

func on_enemy_died():
    alive = max(0, alive - 1)
    if alive == 0 and not spawning:
        wave_completed.emit(current_wave)
