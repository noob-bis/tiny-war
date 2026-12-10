extends Node2D

var counter = preload("res://scripts/turn_counter.gd").new()
var signal_count := 0
var passed_tests := 0
var failed_tests := 0


# the match stops counting at turn 40
func _ready() -> void:
	counter.turn_limit_reached.connect(_on_turn_limit_reached)
	print("===== TURN COUNTER TEST =====")
	check("Starts at 0", counter.get_completed_turns() == 0)
	counter.complete_turn()
	check("First turn counted", counter.get_completed_turns() == 1)

	for i in 38:
		counter.complete_turn()
	check("39 turns counted", counter.get_completed_turns() == 39)
	check("Game still active at 39", not counter.has_reached_turn_limit())

	counter.complete_turn()
	check("Stops at 40", counter.get_completed_turns() == 40)
	check("Game over at 40", counter.has_reached_turn_limit())
	check("Signal emitted once", signal_count == 1)

	counter.complete_turn()
	check("Cannot exceed 40", counter.get_completed_turns() == 40)
	check("No duplicate signal", signal_count == 1)

	counter.reset_counter()
	check("Reset returns to 0", counter.get_completed_turns() == 0)
	check("Reset clears game over", not counter.has_reached_turn_limit())
	print("PASSED: ", passed_tests, "  FAILED: ", failed_tests)


# count the limit signal
func _on_turn_limit_reached() -> void:
	signal_count += 1


# print PASS or FAIL and count it
func check(test_name: String, passed: bool) -> void:
	if passed:
		passed_tests += 1
		print("PASS: ", test_name)
	else:
		failed_tests += 1
		print("FAIL: ", test_name)
