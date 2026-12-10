extends Node2D

const STATES = {KEY_1: "healthy", KEY_2: "smoke", KEY_3: "fire", KEY_4: "destroyed"}

@onready var impact = $Impact
@onready var test_square = $TestSquare


# F = flash, 1 to 4 = base damage states
func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == KEY_F:
		impact.flash(test_square)
	elif STATES.has(event.keycode):
		impact.set_base_state(STATES[event.keycode])
		print("Base state: ", STATES[event.keycode])
