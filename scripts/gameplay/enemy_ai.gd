extends CharacterBody3D

signal died

@export var speed = 2.5
@export var max_health = 50.0
@export var damage = 10.0
@export var attack_distance = 1.8
@export var attack_cooldown = 1.0

var health
var target
var attack_timer = 0.0

@onready var agent = get_node_or_null("NavigationAgent3D")

func _ready():
    health = max_health
    target = get_tree().get_first_node_in_group("player")

func _physics_process(delta):
    if not is_instance_valid(target):
        return

    attack_timer = max(0.0, attack_timer - delta)

    var distance = global_position.distance_to(target.global_position)

    if distance <= attack_distance:
        velocity.x = 0
        velocity.z = 0
        if attack_timer <= 0:
            var hp = target.get_node_or_null("HealthSystem")
            if hp:
                hp.take_damage(damage)
            attack_timer = attack_cooldown
    else:
        var next_pos = target.global_position

        if agent:
            agent.target_position = target.global_position
            next_pos = agent.get_next_path_position()

        var direction = global_position.direction_to(next_pos)
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed

    move_and_slide()

func take_damage(amount):
    health -= amount
    if health <= 0:
        died.emit()
        queue_free()
