extends Control

# Joystick virtual untuk Android. Mengisi action move_* yang sama
# dengan tombol keyboard, jadi player_controller tidak perlu tahu sumbernya.

const RADIUS := 90.0
const DEADZONE := 0.15
const ACTIONS := ["move_left", "move_right", "move_forward", "move_back"]

var _touch_index := -1
var _knob := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(220, 220)
	size = Vector2(220, 220)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_update(event.position)
			accept_event()
		elif not event.pressed and event.index == _touch_index:
			_release()
			accept_event()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update(event.position)
		accept_event()


func _update(pos: Vector2) -> void:
	var center := size / 2.0
	var offset := (pos - center).limit_length(RADIUS)
	_knob = offset
	var v := offset / RADIUS
	_set_action("move_left", -v.x)
	_set_action("move_right", v.x)
	_set_action("move_forward", -v.y)
	_set_action("move_back", v.y)
	queue_redraw()


func _release() -> void:
	_touch_index = -1
	_knob = Vector2.ZERO
	for action in ACTIONS:
		Input.action_release(action)
	queue_redraw()


func _set_action(action: String, strength: float) -> void:
	if strength > DEADZONE:
		Input.action_press(action, min(strength, 1.0))
	else:
		Input.action_release(action)


func _draw() -> void:
	var center := size / 2.0
	draw_circle(center, RADIUS, Color(1, 1, 1, 0.15))
	draw_circle(center + _knob, 40.0, Color(1, 1, 1, 0.45))
