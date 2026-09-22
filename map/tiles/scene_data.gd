class_name SceneData
extends Resource

## which grids the tile will occupy
@export var scene_grid: Array[Vector2i]
## the location and direction of the tile connections
@export var scene_connections: Array[connector]

## if the tile should block decoration layer generation.
@export var blocking_decoration: bool = true
## will bypass blocking decoration state and allow decoration on marked tiles.
@export var allowed_decoration: Array[Vector2i]
