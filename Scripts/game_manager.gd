# game manager

extends Node

const UPGRADE_COST := 10000
const EASY_RACE := 5000
const MEDIUM_RACE := 15000
const HARD_RACE := 45000

enum RaceDifficulty { EASY, MEDIUM, HARD }

const EASY_TRACK_TILES := 4
const MEDIUM_TRACK_TILES := 7
const HARD_TRACK_TILES := 14

var money = 9000

var current_car : OwnedCar
var selected_race_difficulty: int = RaceDifficulty.EASY

var current_race = 1
var total_score = 0

func start_new_game():
	reset_campaign()

func reset_campaign():
	money = 9000
	
	current_car = OwnedCar.new()
	current_car.definition = CarDatabase.create_vagabond()
	selected_race_difficulty = RaceDifficulty.EASY
	
	current_race = 1
	total_score = 0

func get_track_tile_count() -> int:
	match selected_race_difficulty:
		RaceDifficulty.EASY:
			return EASY_TRACK_TILES + current_race
		RaceDifficulty.MEDIUM:
			return MEDIUM_TRACK_TILES + current_race
		RaceDifficulty.HARD:
			return HARD_TRACK_TILES + current_race
	push_error("Unknown race difficulty: %d" % selected_race_difficulty)
	return EASY_TRACK_TILES

func award_race_prize(amount) -> void:
	money += amount + (current_race*3000)
	current_race += 1

func purchase_engine_upgrade() -> bool:
	var car := current_car
	if car == null or car.engine_upgrades >= car.definition.max_engine_upgrades:
		return false
	if money < UPGRADE_COST:
		return false
	
	money -= UPGRADE_COST
	car.engine_upgrades += 1
	return true

func purchase_tire_upgrade() -> bool:
	var car := current_car
	if car == null or car.tire_upgrades >= car.definition.max_tire_upgrades:
		return false
	if money < UPGRADE_COST:
		return false
	
	money -= UPGRADE_COST
	car.tire_upgrades += 1
	return true

func purchase_armor_upgrade() -> bool:
	var car := current_car
	if car == null or car.armor_upgrades >= car.definition.max_armor_upgrades:
		return false
	if money < UPGRADE_COST:
		return false
	
	money -= UPGRADE_COST
	car.armor_upgrades += 1
	return true

func purchase_car(definition: CarDefinition) -> bool:
	if current_car == null or definition == null:
		return false
	if definition.progression_rank <= current_car.definition.progression_rank:
		return false
	if money < definition.purchase_price:
		return false
	
	money -= definition.purchase_price

	var replacement := OwnedCar.new()
	replacement.definition = definition
	current_car = replacement
	return true
