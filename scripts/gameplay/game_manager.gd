extends Node

func pause_game():
    get_tree().paused = true

func resume_game():
    get_tree().paused = false

func load_menu(path):
    get_tree().paused = false
    get_tree().change_scene_to_file(path)
