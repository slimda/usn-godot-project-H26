extends Node3D

const SPAWN_FOLDER := "res://map/tiles/roads"
const START_SCENE := preload("res://map/tiles/StartTile.tscn")
const LoopPathfinder = preload("res://map/loop_pathfinder.gd")

var spawnable_scenes: Array[PackedScene] = []
var grid: Array[Vector2i] = []
var open_connectors: Array[connector] = []
var placed_tiles: Array[MapTile] = []
var _occupied: Dictionary = {}
var _pathfinder := LoopPathfinder.new()
var _return_route: Array = []

## Tiles to place randomly, including the start. Closing tiles are added afterward.
@export_range(0, 1000) var gen_amount: int = 7

func _ready() -> void:
	if gen_amount <= 0:
		return
	_load_scenes_recursive(SPAWN_FOLDER)
	for scene in spawnable_scenes:
		_pathfinder.add_scene(scene)
	# Try again if we run out of room before reaching gen_amount.
	for attempt in 16:
		if not _place_start():
			push_error("No starting tile has a buildable loop with the available tiles.")
			return
		for n in range(1, gen_amount):
			if _spawn_random_scene() == null:
				break
		if placed_tiles.size() >= gen_amount:
			_close_loop()
			return
		if attempt == 15:
			push_warning("Random growth reached only %d of %d tiles after 16 attempts; closing the loop." % [placed_tiles.size(), gen_amount])
			_close_loop()
			return
		_clear_layout()

func _clear_layout() -> void:
	for tile in placed_tiles:
		tile.free()
	placed_tiles.clear()
	grid.clear()
	_occupied.clear()
	open_connectors.clear()
	_return_route.clear()

func _place_start() -> bool:
	var choices := _pathfinder.variants_for_scene(START_SCENE)
	choices.shuffle()
	for variant in choices:
		var first := connector.new(variant.input_position, variant.input_direction)
		var tip := connector.new(variant.output_position, variant.output_direction)
		var occupied: Dictionary = {}
		for cell: Vector2i in variant.cells:
			occupied[cell] = true
		var route := _pathfinder.find_route(tip, first, occupied)
		if not route.found:
			continue
		_commit({"variant": variant, "location": Vector2i.ZERO, "cells": variant.cells, "tip": tip})
		open_connectors.assign([first, tip])
		_return_route = route.steps
		return true
	return false

func _spawn_random_scene() -> Node:
	if open_connectors.size() != 2:
		return null
	# Try tiles in random order, with either connector as the entrance.
	# Check that we can get back to the start, but leave that path unused for now.
	var choices := _pathfinder.variants.duplicate()
	choices.shuffle()
	var tip: connector = open_connectors[1]
	for variant in choices:
		if variant.input_direction != -tip.direction:
			continue
		var step := _pathfinder.placement(variant, tip)
		var occupied := _occupied.duplicate()
		var available := true
		for cell: Vector2i in step.cells:
			if occupied.has(cell):
				available = false
				break
			occupied[cell] = true
		if not available:
			continue
		# Keep the loop open until we reach gen_amount.
		if _pathfinder.connects(step.tip, open_connectors[0]):
			continue
		var route := _pathfinder.find_route(step.tip, open_connectors[0], occupied)
		if not route.found:
			continue
		var tile := _commit(step)
		open_connectors[1] = step.tip
		_return_route = route.steps
		return tile
	return null

func _close_loop() -> void:
	# Use the return path saved after placing the last tile.
	for step: Dictionary in _return_route:
		_commit(step)
		open_connectors[1] = step.tip
	if _pathfinder.connects(open_connectors[1], open_connectors[0]):
		open_connectors.clear()
	_return_route.clear()

func _commit(step: Dictionary) -> MapTile:
	var tile := (step.variant.scene as PackedScene).instantiate() as MapTile
	for turn in step.variant.turns:
		tile.rotate_clockwise()
	var location: Vector2i = step.location
	tile.position = Vector3(location.x, 0, location.y)
	add_child(tile)
	placed_tiles.append(tile)
	for cell: Vector2i in step.cells:
		grid.append(cell)
		_occupied[cell] = true
	return tile

## dynamically load scenes at runtime. this is for generating a map from tiles.
func _load_scenes_recursive(folder: String) -> void:
	for file_name in ResourceLoader.list_directory(folder):
		var path := folder.path_join(file_name)
		if file_name.ends_with("/"): # go into subfolders.
			_load_scenes_recursive(path)
			continue
		if file_name.get_extension().to_lower() not in ["tscn", "scn"]: # is a scene.
			continue
		#if path == SPAWN_FOLDER.path_join("Master_Tile.tscn"): # avoid the empty base scene.
			#continue
		#if path == SPAWN_FOLDER.path_join("StartTile.tscn"): # avoid reusing the start tile.
			#continue
		var scene := ResourceLoader.load(path, "PackedScene") as PackedScene
		if scene:
			spawnable_scenes.append(scene)
