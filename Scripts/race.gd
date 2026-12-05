# race.gd

extends Node

const TOTAL_ROUNDS := 2

@onready var status_label = $CanvasLayer/Control/HudPanel/VBoxContainer/RacestatusLabel
@onready var start_button = $CanvasLayer/Control/HudPanel/VBoxContainer/StartRaceButton
@onready var end_button = $CanvasLayer/Control/HudPanel/VBoxContainer/EndRaceButton
@onready var return_button = $CanvasLayer/Control/HudPanel/VBoxContainer/ReturnToGarageButton
@onready var player_car: RallyCar = $World/Car
@onready var generated_track: Node3D = $World/GeneratedTrack
@onready var finish_line: Area3D = $World/FinishLine

var race_started := false
var race_finished := false
var rounds_completed := 0
var ignore_start_pass := false

func _ready():
	var generated_camera := generated_track.get_node_or_null("Camera3D") as Camera3D
	if generated_camera != null:
		generated_camera.current = false

	var placed_tiles: Array = generated_track.get("placed_tiles")
	if placed_tiles.is_empty():
		push_error("The generated race track has no start tile.")
		start_button.disabled = true
		return

	var start_tile := placed_tiles[0] as MapTile
	if start_tile == null:
		push_error("The first generated race tile is not a MapTile.")
		start_button.disabled = true
		return
	var decorative_car := start_tile.get_node_or_null("race-future") as Node3D
	if decorative_car != null:
		decorative_car.visible = false

	player_car.global_position = start_tile.to_global(Vector3(-0.15, 0.0, 0.0))
	player_car.global_rotation.y = start_tile.global_rotation.y - PI / 2.0
	finish_line.global_position = start_tile.to_global(Vector3(1.0, 2.0, 0.0))
	finish_line.global_rotation.y = start_tile.global_rotation.y

	player_car.configure(GameManager.current_car)
	player_car.durability_changed.connect(_on_durability_changed)
	status_label.text = "Race not started"
	end_button.visible = false
	return_button.visible = false

func _on_start_race_button_pressed() -> void:
	if race_started or race_finished:
		return
	race_started = true
	ignore_start_pass = true
	player_car.set_race_active(true)
	_update_race_status()
	start_button.visible = false
	end_button.visible = true

func _on_end_race_button_pressed() -> void:
	if not race_started or race_finished:
		return
	_finish_race(false)

func _on_goal_body_entered(body: Node3D) -> void:
	if body != player_car or not race_started or race_finished:
		return

	if ignore_start_pass:
		ignore_start_pass = false
		_update_race_status()
		return

	rounds_completed += 1
	if rounds_completed >= TOTAL_ROUNDS:
		_finish_race(true)
	else:
		_update_race_status()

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

func _update_race_status() -> void:
	if player_car.durability <= 0.0:
		status_label.text = "Car disabled - durability depleted"
		return
	status_label.text = "Round %d/%d | Armor: %d/%d" % [
		rounds_completed,
		TOTAL_ROUNDS,
		roundi(player_car.durability),
		roundi(player_car.max_durability)
	]
