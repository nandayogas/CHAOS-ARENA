extends Node

# Menyimpan koin, arena yang terbuka, dan pilihan pemain. Dimuat otomatis sebagai autoload.

const SAVE_PATH := "user://save.json"

var coins := 0
var unlocked_arena := 1
var selected_arena := 1
var selected_character := "res://assets/01_CHARACTERS/Base_Character.glb"


func _ready() -> void:
    load_game()


func save_game() -> void:
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        push_warning("Gagal menyimpan progres ke " + SAVE_PATH)
        return
    file.store_string(JSON.stringify({"coins": coins, "unlocked_arena": unlocked_arena}))


func load_game() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
    if typeof(parsed) == TYPE_DICTIONARY:
        coins = int(parsed.get("coins", 0))
        unlocked_arena = int(parsed.get("unlocked_arena", 1))
