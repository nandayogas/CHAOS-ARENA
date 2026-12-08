extends Node

signal health_changed(value, maximum)
signal died

@export var max_health = 100.0
var health = 100.0
var invulnerable := false


func _ready():
    health = max_health
    health_changed.emit(health, max_health)


func take_damage(amount):
    if invulnerable:
        return
    health = clamp(health - amount, 0.0, max_health)
    health_changed.emit(health, max_health)
    if health <= 0:
        died.emit()


func heal(amount):
    health = clamp(health + amount, 0.0, max_health)
    health_changed.emit(health, max_health)
