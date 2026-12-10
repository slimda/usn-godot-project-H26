class_name RallyAIDriver
extends Node

const WAYPOINT_REACH_DISTANCE := 0.3
const MAX_TARGET_SPEED := 5.0
const STEERING_ANGLE_RANGE := 0.65
const AI_STEERING_MULTIPLIER := 3.0
const SPEED_BRAKE_MARGIN := 0.5

var vehicle: RallyCar
var waypoints := PackedVector3Array()
var next_waypoint := 1

func configure(car: RallyCar, track_waypoints: PackedVector3Array) -> void:
	if car == null or track_waypoints.size() < 3:
		push_error("The opponent requires a car and a closed track with at least three waypoints.")
		set_physics_process(false)
		return

	vehicle = car
	waypoints = track_waypoints
	next_waypoint = 1
	vehicle.steering_rate *= AI_STEERING_MULTIPLIER

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(vehicle):
		return
	if not vehicle.race_active:
		vehicle.set_ai_controls(0.0, 0.0, false)
		return

	_advance_waypoint_if_reached()
	var local_target := vehicle.to_local(waypoints[next_waypoint])
	var target_angle := atan2(local_target.x, -local_target.z)
	var steering := clampf(target_angle / STEERING_ANGLE_RANGE, -1.0, 1.0)
	var corner_factor := clampf(absf(target_angle) / 1.2, 0.0, 1.0)
	var target_speed := minf(vehicle.max_forward_speed, MAX_TARGET_SPEED) * (1.0 - 0.45 * corner_factor)
	var current_speed := maxf(vehicle.forward_speed, 0.0)
	var braking := current_speed > target_speed + SPEED_BRAKE_MARGIN
	var throttle := 0.0
	if not braking:
		throttle = clampf(
			(target_speed - current_speed) / maxf(vehicle.acceleration, 0.1),
			0.0,
			1.0
		)
	vehicle.set_ai_controls(throttle, steering, braking)

func _advance_waypoint_if_reached() -> void:
	for _index in range(waypoints.size()):
		var target := waypoints[next_waypoint]
		var horizontal_distance := Vector2(
			target.x - vehicle.global_position.x,
			target.z - vehicle.global_position.z
		).length()
		if horizontal_distance > WAYPOINT_REACH_DISTANCE:
			return
		next_waypoint = (next_waypoint + 1) % waypoints.size()
