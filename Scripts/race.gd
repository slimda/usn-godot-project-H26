# race.gd

extends Node

@onready var status_label = $CanvasLayer/Control/VBoxContainer/RacestatusLabel
@onready var start_button = $CanvasLayer/Control/VBoxContainer/StartRaceButton
@onready var end_button = $CanvasLayer/Control/VBoxContainer/EndRaceButton
@onready var return_button = $CanvasLayer/Control/VBoxContainer/ReturnToGarageButton
@onready var weapon_status_label: Label = $CanvasLayer/Control/VBoxContainer/WeaponStatusLabel
@onready var weapon_progress: ProgressBar = $CanvasLayer/Control/VBoxContainer/WeaponProgress
@onready var player_car: RallyCar = $Car

@onready var mapgen = $MapGen

var race_started := false
var race_finished := false
var race_checkpoint := false

func _ready():
	var start_tile: MapTile = mapgen.start_tile
	var grid_mark: MeshInstance3D = start_tile.get_node("Node3D/MeshInstance3D6")
	var forward: Vector3 = start_tile.global_transform.basis.x.normalized()
	start_tile.get_node("Goal").body_entered.connect(_on_goal_body_entered)
	mapgen.checkpoint_reached.connect(_on_checkpoint_reached)
	player_car.global_position = grid_mark.global_position - forward * 0.15 
	player_car.look_at(player_car.global_position + forward, Vector3.UP)
	
	start_button.pressed.connect(_on_start_race_button_pressed)
	end_button.pressed.connect(_on_end_race_button_pressed)
	return_button.pressed.connect(_on_return_to_garage_button_pressed)
	player_car.weapon_status_changed.connect(_on_weapon_status_changed)
	player_car.configure(GameManager.current_car)
	player_car.durability_changed.connect(_on_durability_changed)
	status_label.text = "Race not started"
	end_button.visible = false
	return_button.visible = false
	
func _on_start_race_button_pressed() -> void:
	if race_started or race_finished:
		return
	race_started = true
	player_car.set_race_active(true)
	_update_race_status()
	start_button.visible = false
	end_button.visible = true

func _on_end_race_button_pressed() -> void:
	if not race_started or race_finished:
		return
	_finish_race(false)

func _on_goal_body_entered(body: Node3D) -> void:
	if body != player_car or not race_checkpoint or not race_started or race_finished:
		return
	_finish_race(true)

func _on_checkpoint_reached(body: Node3D) -> void:
	if body != player_car or not race_started or race_finished:
		return
	race_checkpoint = true

func _finish_race(completed: bool) -> void:
	race_finished = true
	player_car.set_race_active(false)
	if completed:
		var prize: int = GameManager.EASY_RACE
		GameManager.award_race_prize(prize)
		status_label.text = "Race finished - Prize of ₡%d awarded" % prize
	else:
		status_label.text = "Race ended early - no prize awarded"
	end_button.visible = false
	return_button.visible = true

func _on_return_to_garage_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/garage.tscn")

func _on_durability_changed(_current: float, _maximum: float) -> void:
	if race_started and not race_finished:
		_update_race_status()

func _on_weapon_status_changed(
	current_ammo: int,
	magazine_size: int,
	status: String,
	progress: float
) -> void:
	weapon_status_label.text = "Weapon: %d/%d | %s" % [current_ammo, magazine_size, status]
	weapon_progress.value = progress * 100.0

func _update_race_status() -> void:
	if player_car.durability <= 0.0:
		status_label.text = "Car disabled - durability depleted"
		return
	status_label.text = "Race in progress | Armor: %d/%d" % [
		roundi(player_car.durability),
		roundi(player_car.max_durability)
	]
