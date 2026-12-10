extends Node

const TILES_OFFSETS = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]


# the 4 tiles next to a tile
func get_adjacent_tiles(tile_position: Vector2i) -> Array:
	var result = []
	for offset in TILES_OFFSETS:
		result.append(tile_position + offset)
	return result
