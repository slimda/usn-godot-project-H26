extends Node

var money = 10000

var engine_level = 1
var tire_level = 1
var armor_level = 1
var weapon_level = 1

var current_race = 1
var total_score = 0

func start_new_game():
	reset_campaign()

func reset_campaign():
	money = 10000
	
	engine_level = 1
	tire_level = 1
	armor_level = 1
	weapon_level = 1
	
	current_race = 1
	total_score = 0
