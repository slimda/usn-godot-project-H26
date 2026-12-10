# game manager

extends Node

const UPGRADE_COST := 10000
const EASY_RACE := 10000
const MEDIUM_RACE := 25000
const HARD_RACE := 150000

var money = 9000

var current_car : OwnedCar

var current_race = 1
var total_score = 0

var race_length = 4

func start_new_game():
	reset_campaign()

func reset_campaign():
	money = 9000
	
	current_car = OwnedCar.new()
	current_car.definition = CarDatabase.create_vagabond()
	
	current_race = 1
	total_score = 0

func award_race_prize() -> int:
	current_race += 1
	if current_race <= 2:
		race_length = 4
		money += EASY_RACE
		return EASY_RACE
	elif current_race <= 5:
		race_length = 7
		money += MEDIUM_RACE
		return MEDIUM_RACE
	elif current_race > 5:
		race_length = 10+(current_race-3)
		money += HARD_RACE*(current_race-4)
		return HARD_RACE*(current_race-4)
	return 0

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
