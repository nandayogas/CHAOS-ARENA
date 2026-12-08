extends Control

func set_master_volume(value: float):
    var bus = AudioServer.get_bus_index("Master")
    AudioServer.set_bus_volume_linear(
        bus, clamp(value, 0.0, 1.0)
    )

func set_graphics_quality(value: int):
    # 0 = Low, 1 = Medium, 2 = High
    get_viewport().scaling_3d_scale = [0.65, 0.85, 1.0][clampi(value, 0, 2)]
