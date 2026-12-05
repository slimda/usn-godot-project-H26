# main_menu.gs

extends Node


func _on_new_game_button_pressed() -> void:
	GameManager.start_new_game()
	get_tree().change_scene_to_file("res://Scenes/garage.tscn")

#func _on_continuebutton_pressed() -> void:
#	GameManager.load_save()
#	get_tree().change_scene_to_file("res://Scenes/garage.tscn")

func _on_settings_button_pressed() -> void:
	print("Options clicked")
	# Audio
	# Music
	# Video
	# Controls

func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _ready():
	$CanvasLayer/Control/CenterContainer/MenuPanel/VBoxContainer/Continuebutton.disabled = true
