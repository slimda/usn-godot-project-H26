# race.gd

extends Node

@onready var status_label = $CanvasLayer/Control/VBoxContainer/RacestatusLabel
@onready var start_button = $CanvasLayer/Control/VBoxContainer/StartRaceButton
@onready var end_button = $CanvasLayer/Control/VBoxContainer/EndRaceButton
@onready var return_button = $CanvasLayer/Control/VBoxContainer/ReturnToGarageButton

func _ready():
	status_label.text = "Race not started"
	end_button.visible = false
	return_button.visible = false

func _on_start_race_button_pressed() -> void:
	status_label.text = "Race in progress"
	start_button.visible = false
	end_button.visible = true

func _on_end_race_button_pressed() -> void:
	var prize: int = GameManager.EASY_RACE
	GameManager.award_race_prize(prize)
	status_label.text = "Race finished, Prize of ₡" + str(prize) + " awarded"
	end_button.visible = false
	return_button.visible = true

func _on_return_to_garage_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/garage.tscn")
