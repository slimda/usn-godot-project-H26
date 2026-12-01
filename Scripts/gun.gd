extends Node3D

@onready var bullet_start_marker: Marker3D = $bulletStartMarker

var Bullet = preload("res://Scenes/bullet.tscn")

func _physics_process(delta: float) -> void:
	
	if Input.is_action_pressed("shoot") and $gunCooldown.is_stopped():
		fire()
		$gunCooldown.start()

func fire() -> void:
	var bullet = Bullet.instantiate()
	bullet.direction = -bullet_start_marker.global_basis.z.normalized()
	
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = bullet_start_marker.global_position
