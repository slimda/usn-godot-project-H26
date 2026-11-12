# car_definition.gd

class_name CarDefinition
extends Resource

enum WeaponType {
	SMALL_GUN,
	MEDIUM_GUN,
	LARGE_GUN,
	MACHINE_GUN,
	DOUBLE_MACHINE_GUN,
	CHAINGUN
}

var car_name : String

var purchase_price : int
var progression_rank : int

var base_speed : float
var base_acceleration : float
var base_handling : float
var base_armor : float

var model_scene_path: String
var model_scale := 1.0
var body_color_material_name: String
var color_choices: Array[Color] = []

var max_engine_upgrades : int
var max_tire_upgrades : int
var max_armor_upgrades : int

var weapon_type : WeaponType
