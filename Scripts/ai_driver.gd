class_name RallyAIDriver
extends Node

const WAYPOINT_REACH_DISTANCE := 0.3
const STEERING_ANGLE_RANGE := 0.65
const AI_STEERING_MULTIPLIER := 3.0
const SPEED_BRAKE_MARGIN := 0.5
const CRUISE_SPEED_FRACTION := 0.85
const PURSUIT_SPEED_FRACTION := 0.98
const CORNER_SPEED_REDUCTION := 0.35
const WEAPON_RANGE := 16.0
const SHOT_LEAD_TIME := 0.35

var vehicle: RallyCar
var target_vehicle: RallyCar
var waypoints := PackedVector3Array()
var next_waypoint := 1
var total_route_length := 0.0

func configure(
	car: RallyCar,
	track_waypoints: PackedVector3Array,
	player_car: RallyCar
) -> void:
	if car == null or player_car == null or track_waypoints.size() < 3:
		push_error("The opponent requires two cars and a closed track with at least three waypoints.")
		set_physics_process(false)
		return

	vehicle = car
	target_vehicle = player_car
	waypoints = track_waypoints
	next_waypoint = 1
	vehicle.steering_rate *= AI_STEERING_MULTIPLIER
	vehicle.set_ai_controls(0.0, 0.0, false)
	for index in range(waypoints.size()):
		total_route_length += _horizontal_distance(
			waypoints[index],
			waypoints[(index + 1) % waypoints.size()]
		)

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(vehicle) or not is_instance_valid(target_vehicle):
		return
	if not vehicle.race_active:
		vehicle.set_ai_controls(0.0, 0.0, false)
		return

	_advance_waypoint_if_reached()
	var local_target := vehicle.to_local(waypoints[next_waypoint])
	var target_angle := atan2(local_target.x, -local_target.z)
	var steering := clampf(target_angle / STEERING_ANGLE_RANGE, -1.0, 1.0)
	var corner_factor := clampf(absf(target_angle) / 1.2, 0.0, 1.0)
	var speed_fraction := PURSUIT_SPEED_FRACTION if _player_is_ahead() else CRUISE_SPEED_FRACTION
	var target_speed := vehicle.max_forward_speed * speed_fraction
	target_speed *= 1.0 - CORNER_SPEED_REDUCTION * corner_factor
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
	_shoot_if_player_is_ahead()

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

func _shoot_if_player_is_ahead() -> void:
	if target_vehicle.durability <= 0.0:
		return
	var aim_point := target_vehicle.global_position + target_vehicle.velocity * SHOT_LEAD_TIME
	var distance := vehicle.global_position.distance_to(aim_point)
	if distance > WEAPON_RANGE or not _player_is_ahead():
		return

	var gun := vehicle.get_node_or_null("gunMarker/Gun") as GunController
	if gun != null:
		gun.try_fire(aim_point - gun.global_position)

func _player_is_ahead() -> bool:
	if total_route_length <= 0.0:
		return false

	var opponent_progress := _route_progress(vehicle.global_position)
	var player_progress := _route_progress(target_vehicle.global_position)
	var distance_ahead := fposmod(player_progress - opponent_progress, total_route_length)
	return distance_ahead > WAYPOINT_REACH_DISTANCE and distance_ahead < total_route_length * 0.5

func _route_progress(position: Vector3) -> float:
	var best_distance_squared := INF
	var best_progress := 0.0
	var distance_along_route := 0.0

	for index in range(waypoints.size()):
		var start := waypoints[index]
		var finish := waypoints[(index + 1) % waypoints.size()]
		var segment := Vector2(finish.x - start.x, finish.z - start.z)
		var segment_length_squared := segment.length_squared()
		if segment_length_squared <= 0.0001:
			continue

		var segment_length := sqrt(segment_length_squared)
		var position_from_start := Vector2(position.x - start.x, position.z - start.z)
		var fraction := clampf(
			position_from_start.dot(segment) / segment_length_squared,
			0.0,
			1.0
		)
		var closest_point := Vector2(start.x, start.z) + segment * fraction
		var distance_squared := Vector2(position.x, position.z).distance_squared_to(closest_point)
		if distance_squared < best_distance_squared:
			best_distance_squared = distance_squared
			best_progress = distance_along_route + segment_length * fraction
		distance_along_route += segment_length

	return best_progress

func _horizontal_distance(start: Vector3, finish: Vector3) -> float:
	return Vector2(finish.x - start.x, finish.z - start.z).length()
