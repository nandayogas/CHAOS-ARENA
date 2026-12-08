extends CharacterBody3D

@export var speed = 5.0
@export var gravity = 18.0
@export var jump_force = 5.0

var dash_velocity := Vector3.ZERO
var dash_time := 0.0


func _physics_process(delta):
    if dash_time > 0.0:
        dash_time -= delta
        velocity.x = dash_velocity.x
        velocity.z = dash_velocity.z
        if not is_on_floor():
            velocity.y -= gravity * delta
        move_and_slide()
        return

    var input = Input.get_vector(
        "move_left", "move_right",
        "move_forward", "move_back"
    )
    var dir = transform.basis * Vector3(input.x, 0, input.y)
    velocity.x = dir.x * speed
    velocity.z = dir.z * speed

    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_force

    move_and_slide()


func dash(direction: Vector3, duration: float, force: float) -> void:
    var flat := Vector3(direction.x, 0, direction.z).normalized()
    dash_velocity = flat * force
    dash_time = duration
