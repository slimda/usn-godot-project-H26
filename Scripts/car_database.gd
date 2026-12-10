# car_database.gd

class_name CarDatabase

static func _color_choices() -> Array[Color]:
	return [
		Color("e53935"),
		Color("1565c0"),
		Color("fdd835"),
		Color("43a047"),
		Color("f5f5f5"),
		Color("212121"),
	]

static func create_vagabond() -> CarDefinition:
	var car = CarDefinition.new()
	
	car.car_name = "Vagabond"

	car.purchase_price = 100
	car.progression_rank = 1
	
	car.base_speed = 100
	car.base_acceleration = 10
	car.base_handling = 10
	car.base_armor = 100
	car.model_scene_path = "res://assets/Free Low Poly Vehicles Pack by Rgsdev/Sedan/Sedan.fbx"
	car.model_scale = 1.07
	car.body_color_material_name = "body grey"
	car.color_choices = _color_choices()
	car.max_engine_upgrades = 1
	car.max_tire_upgrades = 2
	car.max_armor_upgrades = 1

	car.weapon_type = CarDefinition.WeaponType.SMALL_GUN
	
	return car

static func create_dervish() -> CarDefinition:
	var car = CarDefinition.new()
	
	car.car_name = "Dervish"
	
	car.purchase_price = 10000
	car.progression_rank = 2

	car.base_speed = 110
	car.base_acceleration = 11
	car.base_handling = 10.5
	car.base_armor = 110
	car.model_scene_path = "res://assets/Free Low Poly Vehicles Pack by Rgsdev/Taxi/Taxi.fbx"
	car.model_scale = 1.07
	car.body_color_material_name = "body yellow"
	car.color_choices = _color_choices()
	car.max_engine_upgrades = 2
	car.max_tire_upgrades = 2
	car.max_armor_upgrades = 2

	car.weapon_type = CarDefinition.WeaponType.MEDIUM_GUN
	
	return car

static func create_sentinel() -> CarDefinition:
	var car = CarDefinition.new()
	
	car.car_name = "Sentinel"
	
	car.purchase_price = 50000
	car.progression_rank = 3

	car.base_speed = 120
	car.base_acceleration = 11.5
	car.base_handling = 11.5
	car.base_armor = 120
	car.model_scene_path = "res://assets/Free Low Poly Vehicles Pack by Rgsdev/Muscle/Muscle.fbx"
	car.model_scale = 0.925
	car.body_color_material_name = "body light yellow"
	car.color_choices = _color_choices()
	car.max_engine_upgrades = 2
	car.max_tire_upgrades = 3
	car.max_armor_upgrades = 2

	car.weapon_type = CarDefinition.WeaponType.LARGE_GUN
	
	return car

static func create_shrieker() -> CarDefinition:
	var car = CarDefinition.new()
	
	car.car_name = "Shrieker"
	
	car.purchase_price = 250000
	car.progression_rank = 4

	car.base_speed = 135
	car.base_acceleration = 12.5
	car.base_handling = 12.5
	car.base_armor = 130
	car.model_scene_path = "res://assets/Free Low Poly Vehicles Pack by Rgsdev/Police Muscle/Police Muscle.fbx"
	car.model_scale = 0.925
	car.body_color_material_name = "body white"
	car.color_choices = _color_choices()
	car.max_engine_upgrades = 3
	car.max_tire_upgrades = 3
	car.max_armor_upgrades = 3

	car.weapon_type = CarDefinition.WeaponType.MACHINE_GUN
	
	return car

static func create_wraith() -> CarDefinition:
	var car = CarDefinition.new()
	
	car.car_name = "Wraith"
	
	car.purchase_price = 1000000
	car.progression_rank = 5

	car.base_speed = 150
	car.base_acceleration = 13.5
	car.base_handling = 14
	car.base_armor = 140
	car.model_scene_path = "res://assets/Free Low Poly Vehicles Pack by Rgsdev/Roadster/Roadster.fbx"
	car.model_scale = 0.978
	car.body_color_material_name = "body blue"
	car.color_choices = _color_choices()
	car.max_engine_upgrades = 3
	car.max_tire_upgrades = 4
	car.max_armor_upgrades = 3

	car.weapon_type = CarDefinition.WeaponType.DOUBLE_MACHINE_GUN
	
	return car

static func create_deliverator() -> CarDefinition:
	var car = CarDefinition.new()
	
	car.car_name = "Deliverator"
	
	car.purchase_price = 10000000
	car.progression_rank = 6

	car.base_speed = 165
	car.base_acceleration = 15
	car.base_handling = 15
	car.base_armor = 160
	car.model_scene_path = "res://assets/Free Low Poly Vehicles Pack by Rgsdev/Sports/Sports.fbx"
	car.model_scale = 0.978
	car.body_color_material_name = "body red"
	car.color_choices = _color_choices()
	car.max_engine_upgrades = 4
	car.max_tire_upgrades = 4
	car.max_armor_upgrades = 4

	car.weapon_type = CarDefinition.WeaponType.CHAINGUN
	
	return car
