extends Control

@export_file("*.tscn") var game_scene
@export_file("*.tscn") var menu_scene

func play_game():
    get_tree().change_scene_to_file(game_scene)

func resume_game():
    get_tree().paused = false
    visible = false

func pause_game():
    visible = true
    get_tree().paused = true

func kembali():
    get_tree().paused = false
    get_tree().change_scene_to_file(menu_scene)

func exit_game():
    get_tree().quit()
