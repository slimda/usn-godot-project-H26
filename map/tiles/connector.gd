class_name connector
extends Resource

## The grid that the connector is located in
@export var position: Vector2i
## The direction the connection is going
@export var direction: Vector2i
## has this been used?
@export var occupied: bool

func _init(position: Vector2i = Vector2i.ZERO, direction: Vector2i = Vector2i.ZERO, occupied: bool = false) -> void:
	self.position = position
	self.direction = direction
	self.occupied = occupied
