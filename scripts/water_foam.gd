extends Node2D

const FOAM_SCENE = preload("res://scenes/foam.tscn")

@onready var ground: TileMapLayer = $"../Ground"


# put foam under the tiles at the edge of the island
func _ready() -> void:
	for cell in ground.get_used_cells():
		if is_edge(cell):
			var foam = FOAM_SCENE.instantiate()
			add_child(foam)
			foam.position = ground.map_to_local(cell)


# true if one side of the tile is water
func is_edge(cell: Vector2i) -> bool:
	for next in ground.get_surrounding_cells(cell):
		if ground.get_cell_source_id(next) == -1:
			return true
	return false
