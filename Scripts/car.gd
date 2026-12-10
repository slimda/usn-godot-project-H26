class_name RallyCar
extends CharacterBody3D

signal durability_changed(current: float, maximum: float)
signal weapon_status_changed(current_ammo: int, magazine_size: int, status: String, progress: float)

const SPEED_SCALE := 0.12
const ACCELERATION_SCALE := 0.8
const HANDLING_SCALE := 0.18
const LATERAL_GRIP_RATE := 14.0
const MINIMUM_COLLISION_RESPONSE_SPEED := 1.0
const MINIMUM_DAMAGING_IMPACT_SPEED := 2.0
const COLLISION_STOP_RATIO := 0.75
const COLLISION_BOUNCE_SCALE := 0.35
const COLLISION_DAMAGE_SCALE := 0.15
const COLLISION_COOLDOWN := 0.75
const CAR_COLLISION_PUSH_SCALE := 0.35

@onready var visual_root: Node3D = $VisualRoot
@onready var GunMarker: Marker3D = $gunMarker

var Gun = preload("res://Scenes/gun.tscn")

var acceleration := 12.0
var braking := 30.0
var coasting_drag := 6.0
var max_forward_speed := 25.0
var max_reverse_speed := 8.0
var steering_rate := 1.8
var grip := 0.65
var forward_speed := 0.0
var lateral_speed := 0.0
var max_durability := 100.0
var durability := 100.0
var race_active := false
var collision_cooldown := 0.0
var weapon_enabled := true
var ai_controlled := false
var ai_throttle := 0.0
var ai_steering := 0.0
var ai_braking := false

func _ready() -> void:
	add_to_group("damageable")

func configure(owned_car: OwnedCar) -> void:
	if owned_car == null or owned_car.definition == null:
		push_error("Cannot configure the race car without an owned car definition.")
		return

	var definition := owned_car.definition
	max_forward_speed = owned_car.get_speed() * SPEED_SCALE
	max_reverse_speed = max_forward_speed * 0.32
	acceleration = owned_car.get_acceleration() * ACCELERATION_SCALE
	steering_rate = owned_car.get_handling() * HANDLING_SCALE
	grip = owned_car.get_grip()
	max_durability = owned_car.get_armor()
	durability = max_durability
	_load_car_model(
		definition.model_scene_path,
		definition.model_scale,
		definition.body_color_material_name,
		owned_car.get_color()
	)
	durability_changed.emit(durability, max_durability)
	load_gun()

func _load_car_model(
	scene_path: String,
	model_scale: float,
	body_color_material_name: String,
	body_color: Color
) -> void:
	if scene_path.is_empty():
		push_error("The selected car has no model scene configured.")
		return

	var model_scene := load(scene_path) as PackedScene
	if model_scene == null:
		push_error("Could not load car model scene: " + scene_path)
		return

	for child in visual_root.get_children():
		visual_root.remove_child(child)
		child.queue_free()

	var model := model_scene.instantiate() as Node3D
	if model == null:
		push_error("The configured car model root must be a Node3D: " + scene_path)
		return
	model.scale = Vector3(0.45, 0.45, 0.45)
	_apply_body_color(model, body_color_material_name, body_color)
	visual_root.add_child(model)

func _apply_body_color(root: Node, material_name: String, color: Color) -> void:
	if material_name.is_empty():
		push_error("The selected car has no body color material configured.")
		return

	var pending: Array[Node] = [root]
	var material_found := false
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node is MeshInstance3D:
			var mesh_instance := node as MeshInstance3D
			if mesh_instance.mesh != null:
				for surface_index in range(mesh_instance.mesh.get_surface_count()):
					var material := mesh_instance.mesh.surface_get_material(surface_index)
					if material == null or material.resource_name != material_name:
						continue
					var colored_material := material.duplicate() as StandardMaterial3D
					if colored_material == null:
						push_error("Car paint material must be a StandardMaterial3D: " + material_name)
						continue
					colored_material.albedo_color = color
					mesh_instance.set_surface_override_material(surface_index, colored_material)
					material_found = true
		pending.append_array(node.get_children())

	if not material_found:
		push_error("Could not find car paint material '%s' in model %s." % [material_name, root.name])

func set_race_active(active: bool) -> void:
	race_active = active and durability > 0.0
	var gun := GunMarker.get_node_or_null("Gun") as GunController
	if gun != null:
		gun.set_weapon_active(race_active and weapon_enabled)
	if not race_active:
		forward_speed = 0.0
		lateral_speed = 0.0
		velocity = Vector3.ZERO

func set_weapon_enabled(enabled: bool) -> void:
	weapon_enabled = enabled
	var gun := GunMarker.get_node_or_null("Gun") as GunController
	if gun != null:
		gun.set_weapon_active(race_active and weapon_enabled)

func set_ai_controls(throttle: float, steering: float, braking_input: bool) -> void:
	ai_controlled = true
	ai_throttle = clampf(throttle, -1.0, 1.0)
	ai_steering = clampf(steering, -1.0, 1.0)
	ai_braking = braking_input

func _physics_process(delta: float) -> void:
	if not race_active:
		velocity = Vector3.ZERO
		return

	collision_cooldown = maxf(0.0, collision_cooldown - delta)
	var throttle := ai_throttle if ai_controlled else Input.get_axis("reverse", "accelerate")

	if throttle != 0.0:
		forward_speed += throttle * acceleration * delta
	else:
		forward_speed = move_toward(forward_speed, 0.0, coasting_drag * delta)

	var braking_input := ai_braking if ai_controlled else Input.is_action_pressed("brake")
	if braking_input:
		forward_speed = move_toward(forward_speed, 0.0, braking * delta)

	forward_speed = clampf(forward_speed, -max_reverse_speed, max_forward_speed)

	var steering := ai_steering if ai_controlled else Input.get_axis("steer_left", "steer_right")
	var speed_fraction := clampf(absf(forward_speed) / max_forward_speed, 0.0, 1.0)

	if speed_fraction > 0.01:
		rotation.y -= steering * steering_rate * speed_fraction * signf(forward_speed) * delta

	var forward_direction := -global_transform.basis.z
	var right_direction := global_transform.basis.x
	lateral_speed = velocity.dot(right_direction)
	_apply_lateral_grip(delta)
	velocity = forward_direction * forward_speed + right_direction * lateral_speed
	var impact_velocity := velocity
	move_and_slide()

	var collision_velocity := impact_velocity
	for collision_index in range(get_slide_collision_count()):
		var collision := get_slide_collision(collision_index)
		var other_car := collision.get_collider() as RallyCar
		collision_velocity = _resolve_collision(
			collision.get_normal(),
			collision_velocity,
			other_car
		)

func _resolve_collision(
	collision_normal: Vector3,
	impact_velocity: Vector3,
	other_car: RallyCar = null
) -> Vector3:
	if collision_normal.is_zero_approx():
		return impact_velocity

	var normal := collision_normal.normalized()
	if absf(normal.y) >= 0.7:
		return impact_velocity

	var relative_velocity := impact_velocity
	if other_car != null:
		relative_velocity -= other_car.velocity
	var impact_speed := maxf(0.0, -relative_velocity.dot(normal))
	if impact_speed <= MINIMUM_COLLISION_RESPONSE_SPEED:
		return impact_velocity

	_apply_collision_damage(impact_speed)
	if other_car != null and get_instance_id() < other_car.get_instance_id():
		other_car.apply_vehicle_collision(-normal, impact_speed)
	if durability <= 0.0:
		return Vector3.ZERO

	var normal_speed_ratio := impact_speed / maxf(impact_velocity.length(), 0.001)
	var resolved_velocity := Vector3.ZERO
	if normal_speed_ratio < COLLISION_STOP_RATIO:
		resolved_velocity = impact_velocity.slide(normal) + normal * impact_speed * COLLISION_BOUNCE_SCALE

	var forward_direction := -global_transform.basis.z.normalized()
	var right_direction := global_transform.basis.x.normalized()
	forward_speed = clampf(
		resolved_velocity.dot(forward_direction),
		-max_reverse_speed,
		max_forward_speed
	)
	lateral_speed = resolved_velocity.dot(right_direction)
	velocity = forward_direction * forward_speed + right_direction * lateral_speed
	return velocity

func apply_vehicle_collision(direction: Vector3, impact_speed: float) -> void:
	if not race_active or durability <= 0.0:
		return

	var horizontal_direction := Vector3(direction.x, 0.0, direction.z).normalized()
	if horizontal_direction.is_zero_approx():
		return

	var impulse := horizontal_direction * impact_speed * CAR_COLLISION_PUSH_SCALE
	var forward_direction := -global_transform.basis.z.normalized()
	var right_direction := global_transform.basis.x.normalized()
	forward_speed = clampf(
		forward_speed + impulse.dot(forward_direction),
		-max_reverse_speed,
		max_forward_speed
	)
	lateral_speed += impulse.dot(right_direction)
	velocity = forward_direction * forward_speed + right_direction * lateral_speed
	_apply_collision_damage(impact_speed)

func _apply_lateral_grip(delta: float) -> void:
	lateral_speed *= exp(-LATERAL_GRIP_RATE * grip * delta)

func _apply_collision_damage(impact_speed: float) -> void:
	if collision_cooldown > 0.0:
		return

	if impact_speed <= MINIMUM_DAMAGING_IMPACT_SPEED:
		return

	collision_cooldown = COLLISION_COOLDOWN
	take_damage(impact_speed * COLLISION_DAMAGE_SCALE)

func take_damage(amount: float) -> void:
	if amount <= 0.0 or durability <= 0.0:
		return

	durability = maxf(0.0, durability - amount)
	durability_changed.emit(durability, max_durability)
	if durability == 0.0:
		set_race_active(false)

func load_gun() -> void:
	var gun := Gun.instantiate() as GunController
	gun.shooter = self
	gun.weapon_status_changed.connect(_on_weapon_status_changed)
	GunMarker.add_child(gun)
	gun.set_weapon_active(race_active and weapon_enabled)

func _on_weapon_status_changed(
	current_ammo: int,
	magazine_size: int,
	status: String,
	progress: float
) -> void:
	weapon_status_changed.emit(current_ammo, magazine_size, status, progress)
