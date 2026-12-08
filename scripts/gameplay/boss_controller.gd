extends CharacterBody3D

signal health_changed(current, maximum)
signal died

@export var max_health = 1000.0
@export var move_speed = 2.0
@export var attack_distance = 2.5
@export var attack_damage = 20.0

var health
var target
var attack_timer = 0.0
var phase = 1

@onready var agent = get_node_or_null("NavigationAgent3D")

func _ready():
    health = max_health
    add_to_group("boss")
    target = get_tree().get_first_node_in_group("player")
    health_changed.emit(health, max_health)

func _physics_process(delta):
    if not is_instance_valid(target):
        return

    attack_timer = max(0.0, attack_timer - delta)

    if health <= max_health * 0.5:
        phase = 2
        move_speed = 3.0

    var distance = global_position.distance_to(target.global_position)

    if distance > attack_distance:
        var next_pos = target.global_position

        if agent:
            agent.target_position = target.global_position
            next_pos = agent.get_next_path_position()

        var direction = global_position.direction_to(next_pos)
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
    else:
        velocity.x = 0
        velocity.z = 0

        if attack_timer <= 0:
            var hp = target.get_node_or_null("HealthSystem")
            if hp:
                hp.take_damage(attack_damage)
            attack_timer = 2.0 if phase == 1 else 1.2

    move_and_slide()

func take_damage(amount):
    health = clamp(health - amount, 0.0, max_health)
    health_changed.emit(health, max_health)

    if health <= 0:
        died.emit()
        queue_free()
