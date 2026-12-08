extends Control

# Arena 2 terkunci sampai Arena 1 dimenangkan.
const ARENA_COUNT := 2


func _ready() -> void:
    set_anchors_preset(Control.PRESET_FULL_RECT)
    var bg := ColorRect.new()
    bg.color = Color(0.1, 0.1, 0.12)
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

    var box := VBoxContainer.new()
    box.set_anchors_preset(Control.PRESET_FULL_RECT)
    box.alignment = BoxContainer.ALIGNMENT_CENTER
    box.add_theme_constant_override("separation", 30)
    add_child(box)

    var title := Label.new()
    title.text = "PILIH ARENA"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 48)
    box.add_child(title)

    for i in range(1, ARENA_COUNT + 1):
        var unlocked: bool = i <= SaveData.unlocked_arena
        var button := _make_button(box, "ARENA %d%s" % [i, "" if unlocked else " (TERKUNCI)"], _pick.bind(i))
        button.disabled = not unlocked

    _make_button(box, "KEMBALI", _back)


func _pick(index: int) -> void:
    SaveData.selected_arena = index
    get_tree().change_scene_to_file("res://scenes/arena.tscn")


func _back() -> void:
    get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _make_button(parent: Control, text: String, handler: Callable) -> Button:
    var button := Button.new()
    button.text = text
    button.custom_minimum_size = Vector2(420, 110)
    button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    button.add_theme_font_size_override("font_size", 36)
    button.pressed.connect(handler)
    parent.add_child(button)
    return button
