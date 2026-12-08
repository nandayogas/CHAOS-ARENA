extends CharacterBody3D

@export var speed = 5.0
@export var gravity = 18.0
@export var jump_force = 5.0

func _physics_process(delta):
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
