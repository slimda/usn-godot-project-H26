# garage.gd

extends Node

var car_catalog: Array[CarDefinition] = []
var available_cars: Array[CarDefinition] = []
var browse_index := -1
var preview_definition: CarDefinition

@onready var car_name_label: Label = $CanvasLayer/Control/HBoxContainer/StatsPanel/CurrentStats/CarNameLabel
@onready var car_speed_label: Label = $CanvasLayer/Control/HBoxContainer/StatsPanel/CurrentStats/SpeedLabel
@onready var car_acceleration_label: Label = $CanvasLayer/Control/HBoxContainer/StatsPanel/CurrentStats/AccelerationLabel
@onready var car_handling_label: Label = $CanvasLayer/Control/HBoxContainer/StatsPanel/CurrentStats/HandlingLabel
@onready var car_armor_stat_label: Label = $CanvasLayer/Control/HBoxContainer/StatsPanel/CurrentStats/ArmorLabel
@onready var car_buy_button: Button = $CanvasLayer/Control/HBoxContainer/CarPanel/CarBuyContainer/CarBuyButton
@onready var car_previous_button: Button = $CanvasLayer/Control/HBoxContainer/CarPanel/CarBuyContainer/CarPreviousButton
@onready var car_next_button: Button = $CanvasLayer/Control/HBoxContainer/CarPanel/CarBuyContainer/CarNextButton


func _ready():
	$CanvasLayer/Control/MoneyLabel.text = "₡" + str(GameManager.money)
	
	$CanvasLayer/Control/HBoxContainer/StatsPanel/CurrentUpgrades/EngineLabel.text = "Engine: " + str(GameManager.current_car.engine_upgrades) + "/" + str(GameManager.current_car.definition.max_engine_upgrades)
	$CanvasLayer/Control/HBoxContainer/StatsPanel/CurrentUpgrades/TireLabel.text = "Tire: " + str(GameManager.current_car.tire_upgrades) + "/" + str(GameManager.current_car.definition.max_tire_upgrades)
	$CanvasLayer/Control/HBoxContainer/StatsPanel/CurrentUpgrades/ArmorLabel.text = "Armor: " + str(GameManager.current_car.armor_upgrades) + "/" + str(GameManager.current_car.definition.max_armor_upgrades)

	car_catalog = [
		CarDatabase.create_vagabond(),
		CarDatabase.create_dervish(),
		CarDatabase.create_sentinel(),
		CarDatabase.create_shrieker(),
		CarDatabase.create_wraith(),
		CarDatabase.create_deliverator(),
	]

	refresh_available_cars()
	update_ui()

func show_next_unowned_car() -> void:
	var current_rank := GameManager.current_car.definition.progression_rank

	for i in range(car_catalog.size()):
		if car_catalog[i].progression_rank > current_rank:
			browse_index = i
			preview_definition = car_catalog[i]
			car_buy_button.text = "Buy %s - ₡%d" % [
				preview_definition.car_name,
				preview_definition.purchase_price
			]
			return

	preview_definition = null
	browse_index = -1
	car_buy_button.text = "No higher-tier cars"
	car_buy_button.disabled = true

func _on_engine_buy_button_pressed() -> void:
	if GameManager.purchase_engine_upgrade():
		update_ui()

func _on_tire_buy_button_pressed() -> void:
	if GameManager.purchase_tire_upgrade():
		update_ui()

func _on_armor_buy_button_pressed() -> void:
	if GameManager.purchase_armor_upgrade():
		update_ui()

func update_ui():
	var car := GameManager.current_car

	car_name_label.text = car.definition.car_name
	car_speed_label.text = "Speed: " + str(car.get_speed())
	car_acceleration_label.text = "Acceleration: " + str(car.get_acceleration())
	car_handling_label.text = "Handling: " + str(car.get_handling())
	car_armor_stat_label.text = "Armor: " + str(car.get_armor())

	$CanvasLayer/Control/MoneyLabel.text = "₡" + str(GameManager.money)
	$CanvasLayer/Control/HBoxContainer/StatsPanel/CurrentUpgrades/EngineLabel.text = "Engine: " + str(GameManager.current_car.engine_upgrades) + "/" + str(GameManager.current_car.definition.max_engine_upgrades)
	$CanvasLayer/Control/HBoxContainer/StatsPanel/CurrentUpgrades/TireLabel.text = "Tire: " + str(GameManager.current_car.tire_upgrades) + "/" + str(GameManager.current_car.definition.max_tire_upgrades)
	$CanvasLayer/Control/HBoxContainer/StatsPanel/CurrentUpgrades/ArmorLabel.text = "Armor: " + str(GameManager.current_car.armor_upgrades) + "/" + str(GameManager.current_car.definition.max_armor_upgrades)

func _on_start_race_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_race.tscn")

func _on_quit_to_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func refresh_available_cars() -> void:
	available_cars.clear()
	var current_rank := GameManager.current_car.definition.progression_rank

	for definition in car_catalog:
		if definition.progression_rank > current_rank:
			available_cars.append(definition)

	browse_index = 0
	update_car_preview()

func update_car_preview() -> void:
	if available_cars.is_empty():
		preview_definition = null
		car_buy_button.text = "No higher-tier cars"
		car_buy_button.disabled = true
		car_previous_button.disabled = true
		car_next_button.disabled = true
		return

	preview_definition = available_cars[browse_index]
	car_buy_button.text = "Buy %s - ₡%d" % [
		preview_definition.car_name, preview_definition.purchase_price
	]

	var can_browse := available_cars.size() > 1
	car_previous_button.disabled = not can_browse
	car_next_button.disabled = not can_browse

func _on_car_next_button_pressed() -> void:
	if available_cars.is_empty():
		return
	
	browse_index = (browse_index + 1) % available_cars.size()
	update_car_preview()

func _on_car_previous_button_pressed() -> void:
	if available_cars.is_empty():
		return
	
	if browse_index == 0:
		browse_index = available_cars.size() - 1
	else: 
		browse_index -= 1
	
	update_car_preview()


func _on_car_buy_button_pressed() -> void:
	if preview_definition == null:
		return
	
	if GameManager.purchase_car(preview_definition):
		update_ui()
		refresh_available_cars()
