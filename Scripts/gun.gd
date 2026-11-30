extends Node3D

@onready var bullet_start_marker: Marker3D = $bulletStartMarker

var Bullet = preload("res://Scenes/bullet.tscn")

func _physics_process(delta: float) -> void:
	
	## dette funker ikke (ser ikke våpenet engang)
	position = $".".position
	position.x += 4
	print("gun placed!")
	
	
	if Input.is_action_pressed("shoot") and $gunCooldown.is_stopped():
		print("shot gun")
		var b = Bullet.instantiate()
		b.position = bullet_start_marker
		owner.add_child(b)
		$gunCooldown.start()
