# garage.gd

extends Node

var car_catalog: Array[CarDefinition] = []
var available_cars: Array[CarDefinition] = []
var browse_index := -1
var preview_definition: CarDefinition
var browsing_for_purchase := false

@onready var car_name_label: Label = $CanvasLayer/Control/HBoxContainer/StatsPanel/StatsContent/CurrentStats/CarNameLabel
@onready var car_speed_label: Label = $CanvasLayer/Control/HBoxContainer/StatsPanel/StatsContent/CurrentStats/SpeedLabel
@onready var car_acceleration_label: Label = $CanvasLayer/Control/HBoxContainer/StatsPanel/StatsContent/CurrentStats/AccelerationLabel
@onready var car_handling_label: Label = $CanvasLayer/Control/HBoxContainer/StatsPanel/StatsContent/CurrentStats/HandlingLabel
@onready var car_armor_stat_label: Label = $CanvasLayer/Control/HBoxContainer/StatsPanel/StatsContent/CurrentStats/ArmorLabel
@onready var engine_upgrade_label: Label = $CanvasLayer/Control/HBoxContainer/StatsPanel/StatsContent/CurrentUpgrades/EngineLabel
@onready var tire_upgrade_label: Label = $CanvasLayer/Control/HBoxContainer/StatsPanel/StatsContent/CurrentUpgrades/TireLabel
@onready var armor_upgrade_label: Label = $CanvasLayer/Control/HBoxContainer/StatsPanel/StatsContent/CurrentUpgrades/ArmorLabel
@onready var car_buy_button: Button = $CanvasLayer/Control/HBoxContainer/CarPanel/CarContent/CarBuyContainer/CarBuyButton
@onready var car_previous_button: Button = $CanvasLayer/Control/HBoxContainer/CarPanel/CarContent/CarBuyContainer/CarPreviousButton
@onready var car_next_button: Button = $CanvasLayer/Control/HBoxContainer/CarPanel/CarContent/CarBuyContainer/CarNextButton
@onready var preview_world: Node3D = $CanvasLayer/Control/HBoxContainer/CarPanel/CarContent/PreviewContainer/SubViewport/PreviewWorld
@onready var preview_container: Control = $CanvasLayer/Control/HBoxContainer/CarPanel/CarContent/PreviewContainer
@onready var color_label: Label = $CanvasLayer/Control/HBoxContainer/CarPanel/CarContent/ColorPickerRow/ColorLabel
@onready var color_swatch: ColorRect = $CanvasLayer/Control/HBoxContainer/CarPanel/CarContent/ColorPickerRow/ColorSwatch

var preview_car: RallyCar
var preview_color_index := 0
var rotating_preview := false

const PREVIEW_DRAG_SENSITIVITY := 0.01


func _ready():
	car_catalog = [
		CarDatabase.create_vagabond(),
		CarDatabase.create_dervish(),
		CarDatabase.create_sentinel(),
		CarDatabase.create_shrieker(),
		CarDatabase.create_wraith(),
		CarDatabase.create_deliverator(),
	]

	var preview_instance := preload("res://Scenes/car.tscn").instantiate()
	preview_car = preview_instance as RallyCar
	if preview_car == null:
		push_error("The garage preview scene must contain a RallyCar.")
		preview_instance.free()
		return
	preview_world.add_child(preview_car)
	preview_color_index = GameManager.current_car.selected_color_index

	refresh_available_cars()
	update_ui()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse_button.pressed:
			rotating_preview = preview_container.get_global_rect().has_point(mouse_button.position)
		else:
			rotating_preview = false
	elif event is InputEventMouseMotion and rotating_preview and preview_car != null:
		var mouse_motion := event as InputEventMouseMotion
		preview_car.rotate_y(-mouse_motion.relative.x * PREVIEW_DRAG_SENSITIVITY)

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
	engine_upgrade_label.text = "Engine: " + str(car.engine_upgrades) + "/" + str(car.definition.max_engine_upgrades)
	tire_upgrade_label.text = "Tires: " + str(car.tire_upgrades) + "/" + str(car.definition.max_tire_upgrades)
	armor_upgrade_label.text = "Armor: " + str(car.armor_upgrades) + "/" + str(car.definition.max_armor_upgrades)

func _on_start_race_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/race.tscn")

func _on_quit_to_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func refresh_available_cars() -> void:
	available_cars.clear()
	var current_rank := GameManager.current_car.definition.progression_rank

	for definition in car_catalog:
		if definition.progression_rank > current_rank:
			available_cars.append(definition)

	browse_index = 0
	browsing_for_purchase = false
	update_car_preview()

func update_car_preview() -> void:
	if available_cars.is_empty():
		preview_definition = null
		car_buy_button.text = "No cars to browse"
		car_buy_button.disabled = true
		car_previous_button.disabled = true
		car_next_button.disabled = true
		_update_model_preview()
		return

	car_buy_button.disabled = false
	if browsing_for_purchase:
		browse_index = wrapi(browse_index, 0, available_cars.size())
		preview_definition = available_cars[browse_index]
		car_buy_button.text = "Buy %s - ₡%d" % [
			preview_definition.car_name, preview_definition.purchase_price
		]
	else:
		preview_definition = null
		car_buy_button.text = "Browse Cars"

	car_previous_button.disabled = false
	car_next_button.disabled = false
	_update_model_preview()

func _update_model_preview() -> void:
	var car_to_preview := GameManager.current_car
	if preview_definition != null:
		car_to_preview = OwnedCar.new()
		car_to_preview.definition = preview_definition
		if not preview_definition.color_choices.is_empty():
			preview_color_index = wrapi(preview_color_index, 0, preview_definition.color_choices.size())
			car_to_preview.set_color(preview_color_index)
	else:
		preview_color_index = car_to_preview.selected_color_index

	color_label.text = "Paint %d / %d" % [
		preview_color_index + 1,
		car_to_preview.definition.color_choices.size()
	]
	color_swatch.color = car_to_preview.get_color()
	preview_car.configure(car_to_preview)

func _change_preview_color(direction: int) -> void:
	var definition := preview_definition if preview_definition != null else GameManager.current_car.definition
	if definition.color_choices.is_empty():
		return

	preview_color_index = wrapi(
		preview_color_index + direction,
		0,
		definition.color_choices.size()
	)
	if preview_definition == null:
		GameManager.current_car.set_color(preview_color_index)
	_update_model_preview()

func _on_color_previous_button_pressed() -> void:
	_change_preview_color(-1)

func _on_color_next_button_pressed() -> void:
	_change_preview_color(1)

func _on_car_next_button_pressed() -> void:
	if available_cars.is_empty():
		return

	if browsing_for_purchase:
		browse_index = (browse_index + 1) % available_cars.size()
	else:
		browsing_for_purchase = true
		browse_index = 0
	update_car_preview()

func _on_car_previous_button_pressed() -> void:
	if available_cars.is_empty():
		return

	if not browsing_for_purchase:
		browsing_for_purchase = true
		browse_index = available_cars.size() - 1
	elif browse_index == 0:
		browsing_for_purchase = false
	else: 
		browse_index -= 1
	update_car_preview()


func _on_car_buy_button_pressed() -> void:
	if not browsing_for_purchase:
		if not available_cars.is_empty():
			browsing_for_purchase = true
			browse_index = 0
			update_car_preview()
		return

	if preview_definition == null:
		return
	
	if GameManager.purchase_car(preview_definition):
		GameManager.current_car.set_color(preview_color_index)
		update_ui()
		refresh_available_cars()
