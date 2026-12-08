extends Control

# Daftar karakter pemain. Tambah atau hapus baris di sini sesuai pilihan Anda.
const CHARACTERS := [
    ["BASE CHARACTER", "res://assets/01_CHARACTERS/Base_Character.glb"],
    ["CHARACTER B", "res://assets/01_CHARACTERS/Character_B.glb"],
    ["KARAKTER A", "res://assets/04_ANIMATED/Character_A.glb"],
]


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
    title.text = "PILIH KARAKTER"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 48)
    box.add_child(title)

    for entry in CHARACTERS:
        var path: String = entry[1]
        _add_button(box, entry[0], _pick.bind(path))

    _add_button(box, "KEMBALI", _back)


func _pick(path: String) -> void:
    SaveData.selected_character = path
    get_tree().change_scene_to_file("res://scenes/arena_select.tscn")


func _back() -> void:
    get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _add_button(parent: Control, text: String, handler: Callable) -> void:
    var button := Button.new()
    button.text = text
    button.custom_minimum_size = Vector2(420, 110)
    button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    button.add_theme_font_size_override("font_size", 36)
    button.pressed.connect(handler)
    parent.add_child(button)
