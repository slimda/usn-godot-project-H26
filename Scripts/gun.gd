extends Node3D

@onready var bullet_start_marker: Marker3D = $bulletStartMarker

var Bullet = preload("res://Scenes/bullet.tscn")

func _physics_process(delta: float) -> void:
	
	if Input.is_action_pressed("shoot") and $gunCooldown.is_stopped():
		print("shot gun")
		var b = Bullet.instantiate()
		bullet_start_marker.add_child(b)
		$gunCooldown.start()
