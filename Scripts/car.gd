extends CharacterBody3D

@export var acceleration := 12.0
@export var braking := 30.0
@export var coasting_drag := 6.0
@export var max_forward_speed := 25.0
@export var max_reverse_speed := 8.0
@export var steering_rate := 1.8

var forward_speed := 0.0

func _physics_process(delta: float) -> void:
	var throttle := Input.get_axis("reverse", "accelerate")

	if throttle != 0.0:
		forward_speed += throttle * acceleration * delta
	else:
		forward_speed = move_toward(forward_speed, 0.0, coasting_drag * delta)

	if Input.is_action_pressed("brake"):
		forward_speed = move_toward(forward_speed, 0.0, braking * delta)

	forward_speed = clampf(forward_speed, -max_reverse_speed, max_forward_speed)

	var steering := Input.get_axis("steer_left", "steer_right")
	var speed_fraction := clampf(absf(forward_speed) / max_forward_speed, 0.0, 1.0)

	if speed_fraction > 0.01:
		rotation.y -= steering * steering_rate * speed_fraction * signf(forward_speed) * delta

	var forward_direction := -global_transform.basis.z
	velocity = forward_direction * forward_speed
	move_and_slide()
