extends Node

# Basic attack combo, dodge, skill, dan ultimate.

const COMBO_WINDOW := 0.9
const COMBO_DAMAGES := [25.0, 25.0, 45.0]
const ATTACK_REACH := 2.5
const ATTACK_COOLDOWN := 0.4
const FACING_THRESHOLD := 0.3

const DODGE_COOLDOWN := 1.0
const DODGE_TIME := 0.25
const DODGE_FORCE := 12.0

const SKILL_COOLDOWN := 6.0
const SKILL_RADIUS := 4.0
const SKILL_DAMAGE := 40.0

const ULTI_COOLDOWN := 20.0
const ULTI_RADIUS := 8.0
const ULTI_DAMAGE := 150.0

var body
var health
var combo_index := 0
var combo_timer := 0.0
var attack_cooldown := 0.0
var dodge_cooldown := 0.0
var skill_cooldown := 0.0
var ulti_cooldown := 0.0


func _ready() -> void:
    body = get_parent()
    health = body.get_node("HealthSystem")


func _process(delta: float) -> void:
    combo_timer = max(0.0, combo_timer - delta)
    if combo_timer <= 0.0:
        combo_index = 0
    attack_cooldown = max(0.0, attack_cooldown - delta)
    dodge_cooldown = max(0.0, dodge_cooldown - delta)
    skill_cooldown = max(0.0, skill_cooldown - delta)
    ulti_cooldown = max(0.0, ulti_cooldown - delta)


func attack() -> void:
    if attack_cooldown > 0.0:
        return
    attack_cooldown = ATTACK_COOLDOWN
    var damage: float = COMBO_DAMAGES[combo_index]
    combo_index = (combo_index + 1) % COMBO_DAMAGES.size()
    combo_timer = COMBO_WINDOW
    _hit_in_front(ATTACK_REACH, damage)
    _play_anim(["Punch", "punch", "SwordSlash"], 0.35)


func dodge() -> void:
    if dodge_cooldown > 0.0:
        return
    dodge_cooldown = DODGE_COOLDOWN
    var backward: Vector3 = body.global_transform.basis.z
    body.dash(backward, DODGE_TIME, DODGE_FORCE)
    _play_anim(["Roll", "roll"], DODGE_TIME + 0.1)
    health.invulnerable = true
    get_tree().create_timer(DODGE_TIME).timeout.connect(_end_invulnerable)


func skill() -> void:
    if skill_cooldown > 0.0:
        return
    skill_cooldown = SKILL_COOLDOWN
    _hit_around(SKILL_RADIUS, SKILL_DAMAGE)
    _play_anim(["SwordSlash", "Punch"], 0.5)


func ultimate() -> void:
    if ulti_cooldown > 0.0:
        return
    ulti_cooldown = ULTI_COOLDOWN
    _hit_around(ULTI_RADIUS, ULTI_DAMAGE)
    _play_anim(["SwordSlash", "Punch"], 0.6)


func _end_invulnerable() -> void:
    if is_instance_valid(health):
        health.invulnerable = false


func _hit_in_front(reach: float, damage: float) -> void:
    var forward: Vector3 = -body.global_transform.basis.z
    for enemy in _targets():
        var to_enemy: Vector3 = enemy.global_position - body.global_position
        to_enemy.y = 0.0
        if to_enemy.length() <= reach and forward.dot(to_enemy.normalized()) > FACING_THRESHOLD:
            enemy.take_damage(damage)


func _hit_around(radius: float, damage: float) -> void:
    for enemy in _targets():
        var to_enemy: Vector3 = enemy.global_position - body.global_position
        to_enemy.y = 0.0
        if to_enemy.length() <= radius:
            enemy.take_damage(damage)


func _play_anim(names: Array, duration: float) -> void:
    var driver = body.get_node_or_null("AnimDriver")
    if driver != null:
        driver.play_action(names, duration)


func _targets() -> Array:
    var all := []
    all.append_array(get_tree().get_nodes_in_group("enemy"))
    all.append_array(get_tree().get_nodes_in_group("boss"))
    return all
