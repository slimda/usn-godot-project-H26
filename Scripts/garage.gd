# garage.gd

extends Node

const CAR_SCENE = preload("res://Scenes/car.tscn")

var car_catalog: Array[CarDefinition] = []
var available_cars: Array[CarDefinition] = []
var browse_index := -1
var preview_definition: CarDefinition
var preview_car: RallyCar

@onready var money_label: Label = $CanvasLayer/Control/TopBar/MoneyLabel
@onready var car_name_label: Label = $CanvasLayer/Control/MainLayout/StatsPanel/StatsContent/CurrentStats/CarNameLabel
@onready var car_speed_label: Label = $CanvasLayer/Control/MainLayout/StatsPanel/StatsContent/CurrentStats/SpeedLabel
@onready var car_acceleration_label: Label = $CanvasLayer/Control/MainLayout/StatsPanel/StatsContent/CurrentStats/AccelerationLabel
@onready var car_handling_label: Label = $CanvasLayer/Control/MainLayout/StatsPanel/StatsContent/CurrentStats/HandlingLabel
@onready var car_armor_stat_label: Label = $CanvasLayer/Control/MainLayout/StatsPanel/StatsContent/CurrentStats/ArmorLabel
@onready var car_buy_button: Button = $CanvasLayer/Control/MainLayout/ConfigPanel/ConfigContent/CarSelection/CarBuyButton
@onready var car_previous_button: Button = $CanvasLayer/Control/MainLayout/ConfigPanel/ConfigContent/CarSelection/CarPreviousButton
@onready var car_next_button: Button = $CanvasLayer/Control/MainLayout/ConfigPanel/ConfigContent/CarSelection/CarNextButton
@onready var start_race_button: Button = $CanvasLayer/Control/MainLayout/ConfigPanel/ConfigContent/StartRaceButton
@onready var race_selection_overlay: Control = $CanvasLayer/Control/RaceSelectionOverlay
@onready var easy_race_button: Button = $CanvasLayer/Control/RaceSelectionOverlay/CenterContainer/RaceSelectionPanel/RaceSelectionContent/EasyRaceButton
@onready var medium_race_button: Button = $CanvasLayer/Control/RaceSelectionOverlay/CenterContainer/RaceSelectionPanel/RaceSelectionContent/MediumRaceButton
@onready var hard_race_button: Button = $CanvasLayer/Control/RaceSelectionOverlay/CenterContainer/RaceSelectionPanel/RaceSelectionContent/HardRaceButton
@onready var cancel_race_selection_button: Button = $CanvasLayer/Control/RaceSelectionOverlay/CenterContainer/RaceSelectionPanel/RaceSelectionContent/CancelRaceSelectionButton
@onready var color_swatches: HBoxContainer = $CanvasLayer/Control/MainLayout/ConfigPanel/ConfigContent/ColorSwatches
@onready var preview_root: Node3D = $CanvasLayer/Control/MainLayout/PreviewPanel/PreviewContent/PreviewViewportContainer/SubViewport/PreviewWorld/PreviewCarRoot
@onready var preview_camera: Camera3D = $CanvasLayer/Control/MainLayout/PreviewPanel/PreviewContent/PreviewViewportContainer/SubViewport/PreviewWorld/Camera3D


func _ready():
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
	_update_color_swatches()
	_refresh_vehicle_preview()
	easy_race_button.pressed.connect(_on_easy_race_button_pressed)
	medium_race_button.pressed.connect(_on_medium_race_button_pressed)
	hard_race_button.pressed.connect(_on_hard_race_button_pressed)
	cancel_race_selection_button.pressed.connect(_on_cancel_race_selection_button_pressed)
	preview_camera.position = Vector3(4.2, 1.8, 0.0)
	preview_camera.look_at(Vector3(0.0, 0.55, 0.0), Vector3.UP)
	preview_camera.current = true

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
	
	var stats := $CanvasLayer/Control/MainLayout/StatsPanel/StatsContent
	stats.get_node("EngineBuyButton").text = "UPGRADE ENGINE  /  ₡%d" % (GameManager.UPGRADE_COST )
	stats.get_node("TireBuyButton").text = "UPGRADE TIRES  /  ₡%d" % (GameManager.UPGRADE_COST )
	stats.get_node("ArmorBuyButton").text = "UPGRADE ARMOR  /  ₡%d" % (GameManager.UPGRADE_COST )
	
	car_name_label.text = car.definition.car_name
	car_speed_label.text = "TOP SPEED        %d" % roundi(car.get_speed())
	car_acceleration_label.text = "ACCELERATION     %d" % roundi(car.get_acceleration())
	car_handling_label.text = "HANDLING         %d" % roundi(car.get_handling())
	car_armor_stat_label.text = "ARMOR            %d" % roundi(car.get_armor())
	money_label.text = "CREDITS   ₡%d" % GameManager.money
	$CanvasLayer/Control/MainLayout/StatsPanel/StatsContent/EngineLabel.text = "ENGINE      %d / %d" % [
		car.engine_upgrades, car.definition.max_engine_upgrades
	]
	$CanvasLayer/Control/MainLayout/StatsPanel/StatsContent/TireLabel.text = "TIRES       %d / %d" % [
		car.tire_upgrades, car.definition.max_tire_upgrades
	]
	$CanvasLayer/Control/MainLayout/StatsPanel/StatsContent/ArmorUpgradeLabel.text = "ARMOR       %d / %d" % [
		car.armor_upgrades, car.definition.max_armor_upgrades
	]

func _on_start_race_button_pressed() -> void:
	race_selection_overlay.show()
	easy_race_button.grab_focus()

func _on_easy_race_button_pressed() -> void:
	_start_race(GameManager.RaceDifficulty.EASY)

func _on_medium_race_button_pressed() -> void:
	_start_race(GameManager.RaceDifficulty.MEDIUM)

func _on_hard_race_button_pressed() -> void:
	_start_race(GameManager.RaceDifficulty.HARD)

func _start_race(difficulty: int) -> void:
	GameManager.selected_race_difficulty = difficulty
	get_tree().change_scene_to_file("res://Scenes/main_race.tscn")

func _on_cancel_race_selection_button_pressed() -> void:
	race_selection_overlay.hide()
	start_race_button.grab_focus()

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
		refresh_available_cars()
		update_ui()
		_update_color_swatches()
		_refresh_vehicle_preview()

func _on_color_swatch_pressed(color_index: int) -> void:
	if not GameManager.current_car.set_color(color_index):
		return
	_update_color_swatches()
	_refresh_vehicle_preview()

func _update_color_swatches() -> void:
	for child in color_swatches.get_children():
		child.queue_free()

	var car := GameManager.current_car
	for color_index in range(car.definition.color_choices.size()):
		var color: Color = car.definition.color_choices[color_index]
		var swatch := Button.new()
		swatch.custom_minimum_size = Vector2(40, 40)
		swatch.tooltip_text = "Paint option %d" % (color_index + 1)
		swatch.add_theme_stylebox_override(
			"normal",
			_create_swatch_style(color, color_index == car.selected_color_index)
		)
		swatch.add_theme_stylebox_override(
			"hover",
			_create_swatch_style(color, true)
		)
		swatch.pressed.connect(_on_color_swatch_pressed.bind(color_index))
		color_swatches.add_child(swatch)

func _create_swatch_style(color: Color, selected: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 7
	style.corner_radius_top_right = 7
	style.corner_radius_bottom_left = 7
	style.corner_radius_bottom_right = 7
	style.border_width_left = 2 if selected else 1
	style.border_width_top = 2 if selected else 1
	style.border_width_right = 2 if selected else 1
	style.border_width_bottom = 2 if selected else 1
	style.border_color = Color(0.35, 0.95, 0.86, 1) if selected else Color(0.25, 0.4, 0.48, 1)
	return style

func _refresh_vehicle_preview() -> void:
	if is_instance_valid(preview_car):
		preview_root.remove_child(preview_car)
		preview_car.queue_free()

	preview_car = CAR_SCENE.instantiate() as RallyCar
	preview_root.add_child(preview_car)
	preview_car.configure(GameManager.current_car)
	preview_car.set_physics_process(false)
