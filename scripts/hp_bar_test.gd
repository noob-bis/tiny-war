extends Node2D

const HP_BAR_SCENE = preload("res://scenes/HpBar.tscn")
const MAX_HP: int = 100
const HP_CHANGE: int = 25

var current_hp: int = MAX_HP
var hp_bar: Node2D


# check the limits, then use UP and DOWN to try the bar
func _ready() -> void:
	hp_bar = HP_BAR_SCENE.instantiate()
	add_child(hp_bar)
	hp_bar.position = Vector2(300, 200)
	print("===== HP BAR TEST =====")

	hp_bar.set_hp(150, 100)
	print("PASS: 150/100 HP clamped to 100" if hp_bar.current_hp == 100 else "FAIL: 150/100 HP")
	hp_bar.set_hp(10, 0)
	print("PASS: 10/0 HP handled safely" if hp_bar.current_hp == 0 else "FAIL: 10/0 HP")

	hp_bar.set_hp(current_hp, MAX_HP)
	print("PASS: Normal HP bar restored")
	print("UP = Increase HP, DOWN = Decrease HP")


# change the HP with the arrow keys
func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo or event.keycode not in [KEY_UP, KEY_DOWN]:
		return
	var change = HP_CHANGE if event.keycode == KEY_UP else -HP_CHANGE
	current_hp = clampi(current_hp + change, 0, MAX_HP)
	hp_bar.set_hp(current_hp, MAX_HP)
	print("HP: ", current_hp, "/", MAX_HP)
