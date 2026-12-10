extends Node2D

var base = preload("res://scripts/base_destroy.gd").new()
var signal_count := 0
var passed_tests := 0
var failed_tests := 0


# the base goes healthy, smoke, fire, destroyed
func _ready() -> void:
	add_child(base)
	base.damage_state_changed.connect(_on_damage_state_changed)
	print("===== BASE DAMAGE STATE TEST =====")
	check("New base is healthy", base.get_damage_state() == "healthy")

	base.take_damage(10)
	check("50 HP is healthy", base.get_damage_state() == "healthy")
	check("No signal while healthy", signal_count == 0)

	base.take_damage(15)
	check("35 HP is smoke", base.get_damage_state() == "smoke")
	check("Smoke signal emitted once", signal_count == 1)

	base.take_damage(5)
	check("30 HP is smoke", base.get_damage_state() == "smoke")
	check("No extra smoke signal", signal_count == 1)

	base.take_damage(10)
	check("20 HP is fire", base.get_damage_state() == "fire")
	check("Fire signal emitted", signal_count == 2)

	base.take_damage(20)
	check("0 HP is destroyed", base.get_damage_state() == "destroyed")
	check("Destroyed signal emitted", signal_count == 3)

	base.take_damage(10)
	check("HP stays at zero", base.base_hp == 0)
	check("No extra state signal", signal_count == 3)
	print("PASSED: ", passed_tests, "  FAILED: ", failed_tests)


# count the state changes
func _on_damage_state_changed(_player_id: int, _state: String) -> void:
	signal_count += 1


# print PASS or FAIL and count it
func check(test_name: String, passed: bool) -> void:
	if passed:
		passed_tests += 1
		print("PASS: ", test_name)
	else:
		failed_tests += 1
		print("FAIL: ", test_name)
