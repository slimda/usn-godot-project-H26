class_name GunController
extends Node3D

signal weapon_status_changed(current_ammo: int, magazine_size: int, status: String, progress: float)

const MAGAZINE_SIZE := 6
const COOLDOWN_DURATION := 0.35
const RELOAD_DURATION := 2.0
const BULLET_SCENE = preload("res://Scenes/bullet.tscn")

@onready var bullet_start_marker: Marker3D = $bulletStartMarker
@onready var shot_cooldown: Timer = $ShotCooldown
@onready var reload_timer: Timer = $ReloadTimer

var current_ammo := MAGAZINE_SIZE
var weapon_active := false
var awaiting_shoot_release := false
var shooter: Node3D

func _ready() -> void:
	reload_timer.timeout.connect(_on_reload_finished)
	_emit_weapon_status()

func _process(_delta: float) -> void:
	_emit_weapon_status()

func _physics_process(_delta: float) -> void:
	if not weapon_active:
		return
	if awaiting_shoot_release:
		if not Input.is_action_pressed("shoot"):
			awaiting_shoot_release = false
		return
	if not Input.is_action_just_pressed("shoot"):
		return

	try_fire()

func try_fire(direction: Vector3 = Vector3.ZERO) -> void:
	if not weapon_active:
		return
	if not reload_timer.is_stopped() or not shot_cooldown.is_stopped():
		return
	if current_ammo <= 0:
		_start_reload()
		return

	fire(direction)

func fire(direction: Vector3 = Vector3.ZERO) -> void:
	var bullet := BULLET_SCENE.instantiate() as RallyBullet
	if direction.is_zero_approx():
		bullet.direction = -bullet_start_marker.global_basis.z.normalized()
	else:
		bullet.direction = direction.normalized()
	bullet.shooter = shooter
	bullet.scale = global_transform.basis.get_scale()
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = bullet_start_marker.global_position
	current_ammo -= 1
	shot_cooldown.start(COOLDOWN_DURATION)
	if current_ammo == 0:
		_start_reload()
	_emit_weapon_status()

func set_weapon_active(active: bool) -> void:
	weapon_active = active
	awaiting_shoot_release = active and Input.is_action_pressed("shoot")
	_emit_weapon_status()

func _start_reload() -> void:
	if not reload_timer.is_stopped() or current_ammo == MAGAZINE_SIZE:
		return
	reload_timer.start(RELOAD_DURATION)
	_emit_weapon_status()

func _on_reload_finished() -> void:
	current_ammo = MAGAZINE_SIZE
	_emit_weapon_status()

func _emit_weapon_status() -> void:
	var status := "WAITING"
	var progress := 0.0
	if not reload_timer.is_stopped():
		status = "RELOADING: %.1fs" % reload_timer.time_left
		progress = 1.0 - reload_timer.time_left / RELOAD_DURATION
	elif not shot_cooldown.is_stopped():
		status = "COOLDOWN: %.1fs" % shot_cooldown.time_left
		progress = 1.0 - shot_cooldown.time_left / COOLDOWN_DURATION
	elif weapon_active:
		status = "READY"
		progress = 1.0
	weapon_status_changed.emit(current_ammo, MAGAZINE_SIZE, status, progress)
