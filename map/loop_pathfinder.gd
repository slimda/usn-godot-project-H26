extends RefCounted
## Searches in tile placements to create a loop

var variants: Array[Dictionary] = []
var max_states: int = 20000

func add_scene(scene: PackedScene) -> void:
	variants.append_array(variants_for_scene(scene))

func variants_for_scene(scene: PackedScene) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var instance := scene.instantiate()
	var tile := instance as MapTile
	if tile == null:
		instance.free()
		return result
	if tile.data == null or tile.data.scene_connections.size() != 2:
		push_warning("Loop generation requires two connectors: " + scene.resource_path)
		tile.free()
		return result
	for turn in 4:
		for entry in 2:
			var input: connector = tile.data.scene_connections[entry]
			var output: connector = tile.data.scene_connections[1 - entry]
			result.append({
				"scene": scene, "turns": turn,
				"input_position": tile.get_connector_position(input),
				"input_direction": tile.get_connector_direction(input),
				"output_position": tile.get_connector_position(output),
				"output_direction": tile.get_connector_direction(output),
				"cells": tile.get_grid_positions(),
			})
		tile.rotate_clockwise()
	tile.free()
	return result

func connects(a: connector, b: connector) -> bool:
	return a.position + a.direction == b.position and a.direction == -b.direction

func placement(variant: Dictionary, tip: connector) -> Dictionary:
	var location: Vector2i = tip.position + tip.direction - variant.input_position
	var cells: Array[Vector2i] = []
	for cell: Vector2i in variant.cells:
		cells.append(cell + location)
	return {"variant": variant, "location": location, "cells": cells,
		"tip": connector.new(location + variant.output_position, variant.output_direction)}

func find_route(tip: connector, goal: connector, occupied: Dictionary) -> Dictionary:
	if connects(tip, goal):
		return {"found": true, "steps": []}
	if occupied.has(tip.position + tip.direction) or occupied.has(goal.position + goal.direction):
		return {"found": false, "steps": []}
	# Leave some room around the map for turns.
	var low := goal.position.min(tip.position)
	var high := goal.position.max(tip.position)
	var margin := 4
	for variant in variants:
		for cell: Vector2i in variant.cells:
			margin = maxi(margin, 2 * (absi(cell.x) + absi(cell.y) + 1))
	for cell: Vector2i in occupied:
		low = low.min(cell)
		high = high.max(cell)
	low -= Vector2i(margin, margin)
	high += Vector2i(margin, margin)
	var queue: Array[Dictionary] = [{"tip": tip, "parent": -1, "cells": []}]
	var visited := {_key(tip): true}
	var head := 0
	while head < queue.size() and queue.size() < max_states:
		var current: connector = queue[head].tip
		for variant in variants:
			if variant.input_direction != -current.direction:
				continue
			var step := placement(variant, current)
			var next: connector = step.tip
			if visited.has(_key(next)):
				continue
			var available := true
			for cell: Vector2i in step.cells:
				if cell.x < low.x or cell.y < low.y or cell.x > high.x or cell.y > high.y or occupied.has(cell):
					available = false
					break
				var ancestor := head
				while ancestor >= 0:
					if cell in queue[ancestor].cells:
						available = false
						break
					ancestor = queue[ancestor].parent
				if not available:
					break
			if not available:
				continue
			step["parent"] = head
			queue.append(step)
			visited[_key(next)] = true
			if connects(next, goal):
				var steps: Array[Dictionary] = []
				var index := queue.size() - 1
				while queue[index].parent >= 0:
					steps.push_front(queue[index])
					index = queue[index].parent
				return {"found": true, "steps": steps}
			if queue.size() >= max_states:
				break
		head += 1
	return {"found": false, "steps": []}

func _key(port: connector) -> Vector4i:
	return Vector4i(port.position.x, port.position.y, port.direction.x, port.direction.y)
