extends Control

func _ready():
    visible = false

func show_victory():
    get_tree().paused = true
    visible = true
