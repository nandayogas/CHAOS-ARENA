extends Control

@export_file("*.tscn") var menu_scene

func _ready():
    process_mode = Node.PROCESS_MODE_ALWAYS
    visible = false

func pause_game():
    visible = true
    get_tree().paused = true

func resume_game():
    visible = false
    get_tree().paused = false

func kembali():
    get_tree().paused = false
    get_tree().change_scene_to_file(menu_scene)
