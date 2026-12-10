# main_menu.gs

extends Node


func _on_new_game_button_pressed() -> void:
	GameManager.start_new_game()
	get_tree().change_scene_to_file("res://Scenes/garage.tscn")

func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _ready():
	$CanvasLayer/Control/CenterContainer/MenuPanel/MenuMargin/MenuButtons/ContinueButton.disabled = true
