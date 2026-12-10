extends Node

@onready var status_label: Label = $CanvasLayer/Control/RaceStatusPanel/StatusContent/RacestatusLabel
@onready var start_button: Button = $CanvasLayer/Control/StartOverlay/CenterContainer/StartPanel/StartContent/StartRaceButton
@onready var start_title: Label = $CanvasLayer/Control/StartOverlay/CenterContainer/StartPanel/StartContent/StartTitle
@onready var start_description: Label = $CanvasLayer/Control/StartOverlay/CenterContainer/StartPanel/StartContent/StartDescription
@onready var countdown_label: Label = $CanvasLayer/Control/StartOverlay/CenterContainer/StartPanel/StartContent/CountdownLabel
@onready var start_overlay: Control = $CanvasLayer/Control/StartOverlay
@onready var cancel_button: Button = $CanvasLayer/Control/CancelRaceButton
@onready var victory_overlay: Control = $CanvasLayer/Control/VictoryOverlay
@onready var victory_prize_label: Label = $CanvasLayer/Control/VictoryOverlay/CenterContainer/VictoryPanel/VictoryContent/VictoryPrizeLabel
@onready var return_button: Button = $CanvasLayer/Control/VictoryOverlay/CenterContainer/VictoryPanel/VictoryContent/ReturnToGarageButton
@onready var weapon_status_label: Label = $CanvasLayer/Control/WeaponPanel/WeaponContent/WeaponStatusLabel
@onready var weapon_progress: ProgressBar = $CanvasLayer/Control/WeaponPanel/WeaponContent/WeaponProgress
@onready var player_car: RallyCar = $Car
@onready var mapgen = $MapGen
@onready var countdown_timer: Timer = $CanvasLayer/CountdownTimer

var race_started := false
var race_finished := false
var race_checkpoint := false
var countdown_active := false
var countdown_remaining := 3

func _ready() -> void:
	var start_tile: MapTile = mapgen.start_tile
	var grid_mark: MeshInstance3D = start_tile.get_node("Node3D/MeshInstance3D6")
	var forward: Vector3 = start_tile.global_transform.basis.x.normalized()
	start_tile.get_node("Goal").body_entered.connect(_on_goal_body_entered)
	mapgen.checkpoint_reached.connect(_on_checkpoint_reached)
	player_car.global_position = grid_mark.global_position - forward * 0.15
	player_car.look_at(player_car.global_position + forward, Vector3.UP)

	start_button.pressed.connect(_on_start_race_button_pressed)
	cancel_button.pressed.connect(_on_cancel_race_button_pressed)
	return_button.pressed.connect(_on_return_to_garage_button_pressed)
	countdown_timer.timeout.connect(_on_countdown_timer_timeout)
	player_car.weapon_status_changed.connect(_on_weapon_status_changed)
	player_car.durability_changed.connect(_on_durability_changed)
	player_car.configure(GameManager.current_car)
	status_label.text = "READY TO RACE"

func _on_start_race_button_pressed() -> void:
	if race_started or race_finished or countdown_active:
		return
	countdown_active = true
	countdown_remaining = 3
	start_title.hide()
	start_description.hide()
	start_button.hide()
	countdown_label.text = str(countdown_remaining)
	countdown_label.show()
	status_label.text = "LAUNCH COUNTDOWN"
	countdown_timer.start()

func _on_countdown_timer_timeout() -> void:
	if not countdown_active:
		return

	countdown_remaining -= 1
	if countdown_remaining > 0:
		countdown_label.text = str(countdown_remaining)
		countdown_timer.start()
		return

	countdown_active = false
	race_started = true
	start_overlay.hide()
	player_car.set_race_active(true)
	_update_race_status()

func _on_cancel_race_button_pressed() -> void:
	countdown_active = false
	countdown_timer.stop()
	player_car.set_race_active(false)
	get_tree().change_scene_to_file("res://Scenes/garage.tscn")

func _on_goal_body_entered(body: Node3D) -> void:
	if body != player_car or not race_checkpoint or not race_started or race_finished:
		return
	_finish_race()

func _on_checkpoint_reached(body: Node3D) -> void:
	if body != player_car or not race_started or race_finished:
		return
	race_checkpoint = true

func _finish_race() -> void:
	race_finished = true
	player_car.set_race_active(false)
	var prize: int = GameManager.EASY_RACE
	GameManager.award_race_prize(prize)
	status_label.text = "RACE COMPLETE"
	victory_prize_label.text = "₡%d  /  PRIZE AWARDED" % prize
	cancel_button.hide()
	victory_overlay.show()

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
	weapon_status_label.text = "WEAPON  %d/%d  |  %s" % [current_ammo, magazine_size, status]
	weapon_progress.value = progress * 100.0

func _update_race_status() -> void:
	if player_car.durability <= 0.0:
		status_label.text = "VEHICLE DISABLED  /  CANCEL TO GARAGE"
		return
	status_label.text = "RACE IN PROGRESS  |  ARMOR %d/%d" % [
		roundi(player_car.durability),
		roundi(player_car.max_durability)
	]
