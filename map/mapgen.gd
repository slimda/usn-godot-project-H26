extends Node3D

const SPAWN_FOLDER := "res://map/tiles"

var spawnable_scenes: Array[PackedScene] = []

var grid : Array[Vector2i]
var open_connectors : Array[connector]
var placed_tiles : Array[MapTile]

@export var gen_amount: int

const donut : PackedScene = preload("res://map/donut.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_load_scenes_recursive(SPAWN_FOLDER)
	
	for n in gen_amount:
		_spawn_random_scene()
		
func _spawn_random_scene() -> Node:
	if spawnable_scenes.is_empty():
		return null
	var scene: PackedScene = spawnable_scenes.pick_random()
	var instance := scene.instantiate() as MapTile # cast as MapTile so we know it's values/functions.
	if grid.is_empty():
		_place_tile(instance ,Vector2i(0,0), true)
	else:
		var con : connector = open_connectors.pop_back()
		var placement : Vector2i
		# get 
		var thiscon : connector = instance.data.scene_connections[0]
		var safety := 0
		while instance.get_connector_direction(thiscon) != -con.direction:
			instance.rotate_clockwise()
			safety+=1
			if safety >= 4:
				return null
		# correct the position of the tile to the con
		placement = con.position + con.direction - instance.get_connector_position(thiscon)
		
		_place_tile(instance,placement)
	
	for i in instance.data.scene_connections: # mostly for debug right now.
		var posx := i.position.x + i.direction.x
		var posz := i.position.y + i.direction.y
		var this_donut := donut.instantiate() as Node3D
		this_donut.position = Vector3i(posx,0,posz)
		instance.add_child(this_donut)
	return instance

func _place_tile(tile : MapTile, location : Vector2i, root : bool = false) -> bool:
	# grid availability logic
	var tileSize : Array[Vector2i] = tile.get_grid_positions()
	for i in tileSize.size():
		tileSize[i] += location
	if root or _is_tile_available(tileSize, grid):
		# place tile logic
		tile.position = Vector3i(location.x, 0, location.y)
		add_child(tile)
		placed_tiles.append(tile)
		grid.append_array(tileSize)
		#for i in tile.data.scene_connections.size():
			#tile.data.scene_connections[i] = 
		
		if root:
			open_connectors.append_array(tile.data.scene_connections)
		else:
			var cons : Array[connector]
			var skipFirst : bool = true
			for connect in tile.data.scene_connections:
				if skipFirst:
					skipFirst = false
					continue
				var i : connector = connector.new(
					location + tile.get_connector_position(connect),
					tile.get_connector_direction(connect),
					false
				)
				cons.append(i)
				
			open_connectors.append_array(cons)
		return true
	else: return false

func _is_tile_available(a: Array, b: Array) -> bool:
	for value in a:
		if value in b:
			return false
	return true

## dynamically load scenes at runtime. this is for generating a map from tiles.
func _load_scenes_recursive(folder: String) -> void:
	for file_name in ResourceLoader.list_directory(folder):
		var path := folder.path_join(file_name)
		if file_name.ends_with("/"): # go into subfolders.
			_load_scenes_recursive(path)
			continue
		if file_name.get_extension().to_lower() not in ["tscn","scn"]: # is a scene.
			continue
		if path == SPAWN_FOLDER.path_join("Master_Tile.tscn"): # avoid the empty base scene.
			continue
		var scene := ResourceLoader.load(path, "PackedScene") as PackedScene
		if scene:
			spawnable_scenes.append(scene)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
