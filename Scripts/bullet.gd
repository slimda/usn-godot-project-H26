extends Area3D

##@export var direction: Vector3
var direction = Vector3.FORWARD
var speed = 50

func _ready() -> void:
	_self_destruction()

func _self_destruction() -> void:
	get_tree().create_timer(2).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	
func _on_area_entered(area: Area3D) -> void:
	queue_free()

func _on_body_entered(_body: Node3D) -> void:
	queue_free()
