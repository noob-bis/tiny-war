extends Node2D

const NO_TILE = Vector2i(-1, -1)
const CURSOR_TEXTURE = preload("res://assets/UI Elements/UI Elements/Cursors/Cursor_04.png")

var hovered_tile := NO_TILE

@onready var game_flow = $"../GameFlow"


# draw above the game
func _ready() -> void:
	z_index = 11


# follow the tile under the mouse
func _process(_delta: float) -> void:
	var tile = Vector2i((get_local_mouse_position() / GridUtils.TILE_SIZE).floor())
	if not GridUtils.is_cell_inside(tile):
		tile = NO_TILE
	if tile != hovered_tile:
		hovered_tile = tile
		queue_redraw()
	update_cursor()


# hand when you can click, forbidden when the unit cannot do anything there
func update_cursor() -> void:
	var shape = Input.CURSOR_ARROW
	if game_flow.is_my_unit(hovered_tile):
		shape = Input.CURSOR_POINTING_HAND
	elif game_flow.selected_unit_index != -1 and hovered_tile != NO_TILE and hovered_tile not in game_flow.highlight_tiles():
		shape = Input.CURSOR_FORBIDDEN
	Input.set_default_cursor_shape(shape)


# outline the hovered tile
func _draw() -> void:
	if hovered_tile != NO_TILE:
		draw_texture_rect(CURSOR_TEXTURE, hover_rect(), false)


# one tile, or the whole base when the mouse is on a base
func hover_rect() -> Rect2:
	var tile_size = Vector2(GridUtils.TILE_SIZE, GridUtils.TILE_SIZE)
	for player in game_flow.BASE_POSITIONS:
		if hovered_tile in game_flow.base_tiles(player):
			return Rect2(GridUtils.cell_to_pixel(game_flow.BASE_POSITIONS[player]), tile_size * 2)
	return Rect2(GridUtils.cell_to_pixel(hovered_tile), tile_size)
