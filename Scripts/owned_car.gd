# owned car

class_name OwnedCar
extends RefCounted

var definition : CarDefinition

var engine_upgrades := 0
var tire_upgrades := 0
var armor_upgrades := 0
var selected_color_index := 0

func get_speed() -> float:
	return definition.base_speed + engine_upgrades * 10

func get_acceleration() -> float:
	return definition.base_acceleration + engine_upgrades * 1

func get_handling() -> float:
	return definition.base_handling + tire_upgrades * 1

func get_grip() -> float:
	return clampf(1.0 + tire_upgrades * 0.1, 1.0, 1.4)

func set_color(index: int) -> bool:
	if definition == null or index < 0 or index >= definition.color_choices.size():
		return false
	selected_color_index = index
	return true

func get_color() -> Color:
	if definition == null or definition.color_choices.is_empty():
		return Color.WHITE
	var index := clampi(selected_color_index, 0, definition.color_choices.size() - 1)
	return definition.color_choices[index]

func get_armor() -> float:
	return definition.base_armor + armor_upgrades * 25
