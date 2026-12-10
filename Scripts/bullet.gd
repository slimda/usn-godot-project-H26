class_name RallyBullet
extends Area3D

const DAMAGE_AMOUNT := 15.0

var direction: Vector3 = Vector3.FORWARD
var speed := 18.0
var shooter: Node3D

func _ready() -> void:
	_self_destruction()

func _self_destruction() -> void:
	get_tree().create_timer(2).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

func _on_area_entered(_area: Area3D) -> void:
	queue_free()

func _on_body_entered(body: Node3D) -> void:
	if body == shooter:
		return
	if body.is_in_group("damageable") and body.has_method("take_damage"):
		body.call("take_damage", DAMAGE_AMOUNT)
	queue_free()
