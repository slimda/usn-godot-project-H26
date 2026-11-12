# race.gd

extends Node

@onready var status_label = $CanvasLayer/Control/VBoxContainer/RacestatusLabel
@onready var start_button = $CanvasLayer/Control/VBoxContainer/StartRaceButton
@onready var end_button = $CanvasLayer/Control/VBoxContainer/EndRaceButton
@onready var return_button = $CanvasLayer/Control/VBoxContainer/ReturnToGarageButton
@onready var player_car: RallyCar = $World/Car

var race_started := false
var race_finished := false

func _ready():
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
	if body != player_car or not race_started or race_finished:
		return
	_finish_race(true)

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
	status_label.text = "Race in progress | Armor: %d/%d" % [
		roundi(player_car.durability),
		roundi(player_car.max_durability)
	]
