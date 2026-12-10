extends Node2D

const FRAME = preload("res://assets/UI Elements/UI Elements/Bars/SmallBar_Base.png")
const LEFT_END = Rect2(49, 22, 15, 19)
const MIDDLE = Rect2(128, 22, 64, 19)
const RIGHT_END = Rect2(256, 22, 15, 19)
const END_WIDTH = 15
const BAR_HEIGHT = 19
const SLOT_X = 10
const SLOT_Y = 8
const SLOT_HEIGHT = 3

const GREEN_COLOR = Color(0.35, 0.85, 0.35)
const YELLOW_COLOR = Color(1.0, 0.85, 0.2)
const RED_COLOR = Color(0.95, 0.25, 0.25)
const EMPTY_COLOR = Color(0.22, 0.19, 0.2)

var bar_width: int = 56
var current_hp: int = 100
var maximum_hp: int = 100


# change the HP and redraw
func set_hp(current: int, maximum: int) -> void:
	maximum_hp = max(0, maximum)
	current_hp = clampi(current, 0, maximum_hp)
	queue_redraw()


# draw the frame, then fill it with green, yellow or red
func _draw() -> void:
	draw_texture_rect_region(FRAME, Rect2(0, 0, END_WIDTH, BAR_HEIGHT), LEFT_END)
	draw_texture_rect_region(FRAME, Rect2(END_WIDTH, 0, bar_width - END_WIDTH * 2, BAR_HEIGHT), MIDDLE)
	draw_texture_rect_region(FRAME, Rect2(bar_width - END_WIDTH, 0, END_WIDTH, BAR_HEIGHT), RIGHT_END)

	var slot_width: float = bar_width - SLOT_X * 2
	draw_rect(Rect2(SLOT_X, SLOT_Y, slot_width, SLOT_HEIGHT), EMPTY_COLOR)
	if maximum_hp <= 0 or current_hp <= 0:
		return

	var ratio: float = float(current_hp) / float(maximum_hp)
	var color: Color = GREEN_COLOR
	if ratio <= 0.25:
		color = RED_COLOR
	elif ratio <= 0.5:
		color = YELLOW_COLOR
	draw_rect(Rect2(SLOT_X, SLOT_Y, slot_width * ratio, SLOT_HEIGHT), color)
