class_name HudKit
extends RefCounted

# Pembuat komponen UI: tombol bulat, panel, bar, dan label dengan outline.
# Semuanya dibuat dari kode Godot, tanpa asset gambar tambahan.


static func round_button(text: String, diameter: float, base: Color) -> Button:
    var button := Button.new()
    button.text = text
    button.custom_minimum_size = Vector2(diameter, diameter)
    button.size = Vector2(diameter, diameter)
    button.add_theme_font_size_override("font_size", int(diameter * 0.2))
    button.add_theme_color_override("font_color", Color.WHITE)
    button.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
    button.add_theme_constant_override("outline_size", 6)
    button.add_theme_stylebox_override("normal", _round_box(base, diameter, 0.9))
    button.add_theme_stylebox_override("hover", _round_box(base.lightened(0.15), diameter, 1.0))
    button.add_theme_stylebox_override("pressed", _round_box(base.darkened(0.25), diameter, 1.0))
    button.add_theme_stylebox_override("focus", _round_box(base, diameter, 0.9))
    return button


static func _round_box(color: Color, diameter: float, alpha: float) -> StyleBoxFlat:
    var box := StyleBoxFlat.new()
    box.bg_color = Color(color.r, color.g, color.b, alpha)
    box.set_corner_radius_all(int(diameter / 2.0))
    box.set_border_width_all(4)
    box.border_color = Color(1, 1, 1, 0.5)
    box.shadow_color = Color(0, 0, 0, 0.4)
    box.shadow_size = 6
    return box


static func panel(bg: Color, radius: int) -> PanelContainer:
    var container := PanelContainer.new()
    var box := StyleBoxFlat.new()
    box.bg_color = bg
    box.set_corner_radius_all(radius)
    box.set_content_margin_all(10)
    container.add_theme_stylebox_override("panel", box)
    return container


static func bar(fill: Color, size: Vector2) -> ProgressBar:
    var bar := ProgressBar.new()
    bar.custom_minimum_size = size
    bar.show_percentage = false
    var background := StyleBoxFlat.new()
    background.bg_color = Color(0, 0, 0, 0.5)
    background.set_corner_radius_all(8)
    var foreground := StyleBoxFlat.new()
    foreground.bg_color = fill
    foreground.set_corner_radius_all(8)
    bar.add_theme_stylebox_override("background", background)
    bar.add_theme_stylebox_override("fill", foreground)
    return bar


static func label(text: String, font_size: int, color: Color) -> Label:
    var label := Label.new()
    label.text = text
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", color)
    label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
    label.add_theme_constant_override("outline_size", 6)
    return label
