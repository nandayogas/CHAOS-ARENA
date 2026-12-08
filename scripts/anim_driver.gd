extends Node

# Memutar Walk saat bergerak dan Idle saat diam.
# Aksi sekali pakai (Punch, Roll, dll) dikunci sebentar agar tidak langsung ditimpa.
# Nama klip berbeda-beda antar model, jadi dicari dari daftar kandidat.

const IDLE_NAMES := ["Idle", "idle", "Idle_Neutral", "Idle_B"]
const WALK_NAMES := ["Walk", "walk", "Walking_A", "Walking_B"]

var body
var anim: AnimationPlayer
var current_anim := ""
var lock_time := 0.0


func _ready() -> void:
    body = get_parent()
    anim = _find_anim_player(body)
    if anim == null:
        push_warning("AnimationPlayer tidak ditemukan di " + body.name)


func _process(delta: float) -> void:
    if anim == null or body == null:
        return
    if lock_time > 0.0:
        lock_time -= delta
        return
    var moving := Vector2(body.velocity.x, body.velocity.z).length() > 0.1
    var target := _resolve(WALK_NAMES if moving else IDLE_NAMES)
    if target != "" and target != current_anim:
        current_anim = target
        anim.play(target)


func play_action(candidates: Array, duration: float) -> void:
    if anim == null:
        return
    var target := _resolve(candidates)
    if target == "":
        return
    current_anim = target
    lock_time = duration
    anim.play(target)


func _resolve(candidates: Array) -> String:
    for name_option in candidates:
        if anim.has_animation(name_option):
            return name_option
    return ""


func _find_anim_player(node: Node) -> AnimationPlayer:
    if node is AnimationPlayer:
        return node as AnimationPlayer
    for child in node.get_children():
        var found := _find_anim_player(child)
        if found != null:
            return found
    return null
