extends Node

const ARROW = preload("res://assets/UI Elements/UI Elements/Cursors/Cursor_01.png")
const HAND = preload("res://assets/UI Elements/UI Elements/Cursors/Cursor_02.png")
const FORBIDDEN = preload("res://assets/UI Elements/UI Elements/Cursors/Cursor_03.png")


# use our own mouse cursors (the last value is the click point)
func _ready() -> void:
	Input.set_custom_mouse_cursor(ARROW, Input.CURSOR_ARROW, Vector2(22, 17))
	Input.set_custom_mouse_cursor(HAND, Input.CURSOR_POINTING_HAND, Vector2(24, 17))
	Input.set_custom_mouse_cursor(FORBIDDEN, Input.CURSOR_FORBIDDEN, Vector2(32, 31))
