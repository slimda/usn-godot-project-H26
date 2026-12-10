extends Node3D

signal checkpoint_reached(body: Node3D)

const SPAWN_FOLDER := "res://map/tiles/roads"
const START_SCENE := preload("res://map/tiles/StartTile.tscn")
const DECORATIONS := "res://map/tiles/decoration"
const LoopPathfinder = preload("res://map/loop_pathfinder.gd")

var spawnable_scenes: Array[PackedScene] = []
var spawnable_decoration_scenes: Array[PackedScene] = []

var grid: Array[Vector2i] = []
var waypoints := PackedVector3Array()
var open_connectors: Array[connector] = []
var placed_tiles: Array[MapTile] = []
var _occupied: Dictionary[Vector2i,bool] = {}
var _pathfinder := LoopPathfinder.new()
var _return_route: Array = []

var start_tile: MapTile

## Tiles to place randomly, including the start. Closing tiles are added afterward.
@export_range(0, 1000) var gen_amount: int = 7
@export_range(0, 16) var decoration_margin: int = 1

func _ready() -> void:
	gen_amount = GameManager.get_track_tile_count()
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
	waypoints.clear()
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
		start_tile = _commit({"variant": variant, "location": Vector2i.ZERO, "cells": variant.cells, "tip": tip})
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
	var first_closing_tile := true
	for step: Dictionary in _return_route:
		_commit(step)
		if first_closing_tile:
			_add_checkpoint(step.cells)
			first_closing_tile = false
		open_connectors[1] = step.tip
	if _pathfinder.connects(open_connectors[1], open_connectors[0]):
		open_connectors.clear()
	var last_waypoint_index := waypoints.size() - 1
	if waypoints.size() > 1 and waypoints[0].is_equal_approx(waypoints[last_waypoint_index]):
		waypoints.remove_at(waypoints.size() - 1)
	_return_route.clear()
	_decorate()

func _add_checkpoint(cells: Array) -> void:
	var area := Area3D.new()
	area.name = "Checkpoint"
	area.collision_layer = 0
	area.collision_mask = 1
	for cell: Vector2i in cells:
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.0, 1.0, 1.0)
		shape.shape = box
		shape.position = Vector3(cell.x, 0.5, cell.y)
		area.add_child(shape)
	add_child(area)
	area.body_entered.connect(_on_checkpoint_body_entered)

func _on_checkpoint_body_entered(body: Node3D) -> void:
	checkpoint_reached.emit(body)

func _decorate() -> void:
	spawnable_decoration_scenes.clear()
	_load_scenes_recursive_DECORATION(DECORATIONS)
	if spawnable_decoration_scenes.is_empty() or _occupied.is_empty():
		return
	var road_cells: Array[Vector2i] = []
	road_cells.assign(_occupied.keys())
	var low := road_cells[0]
	var high := low
	for cell in road_cells:
		low = low.min(cell)
		high = high.max(cell)
	var road_size := high - low + Vector2i.ONE
	var margin := Vector2i(decoration_margin, decoration_margin)
	var bounds := Rect2i(low - margin, road_size + margin * 2)
	var anchors: Array[Vector2i] = []
	for x in range(bounds.position.x, bounds.end.x):
		for y in range(bounds.position.y, bounds.end.y):
			var cell := Vector2i(x, y)
			if not _occupied.has(cell):
				anchors.append(cell)
	anchors.shuffle()
	var decorated: Dictionary[Vector2i, bool] = {}
	for anchor in anchors:
		if decorated.has(anchor):
			continue
		var scenes := spawnable_decoration_scenes.duplicate()
		scenes.shuffle()
		for scene in scenes:
			var instance := (scene as PackedScene).instantiate()
			var tile := instance as MapTile
			if tile == null or tile.data == null or tile.data.scene_grid.is_empty():
				instance.free()
				continue
			var turns := [0, 1, 2, 3]
			turns.shuffle()
			var placed := false
			for turn in turns:
				while tile.quarter_turns != turn:
					tile.rotate_clockwise()
				var cells := tile.get_grid_positions()
				var available := true
				for cell in cells:
					var world_cell := anchor + cell
					if not bounds.has_point(world_cell) or _occupied.has(world_cell) or decorated.has(world_cell):
						available = false
						break
				if not available:
					continue
				for cell in cells:
					decorated[anchor + cell] = true
				tile.position = Vector3(anchor.x, 0, anchor.y)
				add_child(tile)
				placed = true
				break
			if placed:
				break
			tile.free()

func _commit(step: Dictionary) -> MapTile:
	var tile := (step.variant.scene as PackedScene).instantiate() as MapTile
	for turn in step.variant.turns:
		tile.rotate_clockwise()
	var location: Vector2i = step.location
	tile.position = Vector3(location.x, 0, location.y)
	add_child(tile)
	placed_tiles.append(tile)
	var variant: Dictionary = step.variant
	var input_position: Vector2i = variant.input_position
	var output_position: Vector2i = variant.output_position
	var waypoint_start := to_global(Vector3(
		location.x + input_position.x,
		0.0,
		location.y + input_position.y
	))
	var waypoint_end := to_global(Vector3(
		location.x + output_position.x,
		0.0,
		location.y + output_position.y
	))
	_append_waypoint(waypoint_start)
	if not is_equal_approx(waypoint_start.x, waypoint_end.x):
		if not is_equal_approx(waypoint_start.z, waypoint_end.z):
			_append_waypoint((waypoint_start + waypoint_end) * 0.5)
	_append_waypoint(waypoint_end)
	for cell: Vector2i in step.cells:
		grid.append(cell)
		_occupied[cell] = true
	return tile

func _append_waypoint(point: Vector3) -> void:
	if waypoints.is_empty() or not waypoints[-1].is_equal_approx(point):
		waypoints.append(point)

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

func _load_scenes_recursive_DECORATION(folder: String) -> void:
	for file_name in ResourceLoader.list_directory(folder):
		var path := folder.path_join(file_name)
		if file_name.ends_with("/"): # go into subfolders.
			_load_scenes_recursive_DECORATION(path)
			continue
		if file_name.get_extension().to_lower() not in ["tscn", "scn"]: # is a scene.
			continue
		#if path == SPAWN_FOLDER.path_join("Master_Tile.tscn"): # avoid the empty base scene.
			#continue
		#if path == SPAWN_FOLDER.path_join("StartTile.tscn"): # avoid reusing the start tile.
			#continue
		var scene := ResourceLoader.load(path, "PackedScene") as PackedScene
		if scene:
			spawnable_decoration_scenes.append(scene)
