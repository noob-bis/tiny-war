extends Node2D

signal tile_clicked(tile)


# line up with the board
func _ready() -> void:
	position = get_parent().get_node("BattleGrid").position


# send the clicked tile when a player is allowed to act
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var tile = Vector2i((get_local_mouse_position() / GridUtils.TILE_SIZE).floor())
		if GridUtils.is_cell_inside(tile) and TurnManager.get_current_phase() == "Command":
			tile_clicked.emit(tile)
