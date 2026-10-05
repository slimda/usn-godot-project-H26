extends Node

func _ready():
	$CanvasLayer/Control/MoneyLabel.text = "₡" + str(GameManager.money)
	
	$CanvasLayer/Control/HBoxContainer/StatsPanel/VBoxContainer/EngineLabel.text = "Engine: " + str(GameManager.engine_level)
	$CanvasLayer/Control/HBoxContainer/StatsPanel/VBoxContainer/TireLabel.text = "Tire: " + str(GameManager.tire_level)
	$CanvasLayer/Control/HBoxContainer/StatsPanel/VBoxContainer/ArmorLabel.text = "Armor: " + str(GameManager.armor_level)
	$CanvasLayer/Control/HBoxContainer/StatsPanel/VBoxContainer/WeaponLabel.text = "Weapon: " + str(GameManager.weapon_level)

func _on_engine_buy_button_pressed() -> void:
	var cost = 2000
	if GameManager.money >= cost:
		GameManager.money -= cost
		GameManager.engine_level += 1
		update_ui()

func _on_tire_buy_button_pressed() -> void:
	var cost = 2000
	if GameManager.money >= cost:
		GameManager.money -= cost
		GameManager.tire_level += 1
		update_ui()

func _on_armor_buy_button_pressed() -> void:
	var cost = 2000
	if GameManager.money >= cost:
		GameManager.money -= cost
		GameManager.armor_level += 1
		update_ui()

func _on_weapon_buy_button_pressed() -> void:
	var cost = 2000
	if GameManager.money >= cost:
		GameManager.money -= cost
		GameManager.weapon_level += 1
		update_ui()

func update_ui():
	$CanvasLayer/Control/MoneyLabel.text = "₡" + str(GameManager.money)
	$CanvasLayer/Control/HBoxContainer/StatsPanel/VBoxContainer/EngineLabel.text = "Engine: " + str(GameManager.engine_level)
	$CanvasLayer/Control/HBoxContainer/StatsPanel/VBoxContainer/TireLabel.text = "Tire: " + str(GameManager.tire_level)
	$CanvasLayer/Control/HBoxContainer/StatsPanel/VBoxContainer/ArmorLabel.text = "Armor: " + str(GameManager.armor_level)
	$CanvasLayer/Control/HBoxContainer/StatsPanel/VBoxContainer/WeaponLabel.text = "Weapon: " + str(GameManager.weapon_level)

func _on_start_race_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/race.tscn")

func _on_quit_to_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
