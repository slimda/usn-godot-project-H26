class_name MapTile
extends Node3D

@export var data: SceneData

var quarter_turns: int = 0

func rotate_grid_vector(value: Vector2i) -> Vector2i:
	var result := value

	for turn in quarter_turns:
		result = Vector2i(-result.y, result.x)

	return result


func rotate_clockwise() -> void:
	quarter_turns = (quarter_turns + 1) % 4

	# This sign matches Vector2i(-y, x).
	rotation_degrees.y = quarter_turns * -90.0


func get_connector_position(connection: connector) -> Vector2i:
	return rotate_grid_vector(connection.position)


func get_connector_direction(connection: connector) -> Vector2i:
	return rotate_grid_vector(connection.direction)


func get_grid_positions() -> Array[Vector2i]:
	var result: Array[Vector2i] = []

	for grid_position in data.scene_grid:
		result.append(rotate_grid_vector(grid_position))

	return result


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
