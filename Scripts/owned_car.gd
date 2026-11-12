# owned car

class_name OwnedCar
extends RefCounted

var definition : CarDefinition

var engine_upgrades := 0
var tire_upgrades := 0
var armor_upgrades := 0

func get_speed() -> float:
	return definition.base_speed + engine_upgrades * 10

func get_acceleration() -> float:
	return definition.base_acceleration + engine_upgrades * 1

func get_handling() -> float:
	return definition.base_handling + tire_upgrades * 1

func get_armor() -> float:
	return definition.base_armor + armor_upgrades * 25
