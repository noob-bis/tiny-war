extends Node2D

var movement = preload("res://scripts/movement_range.gd").new()
var passed_tests := 0
var failed_tests := 0


# paths go around units and never move diagonally
func _ready() -> void:
	add_child(movement)
	print("===== FIND PATH TEST =====")
	var start = Vector2i(2, 2)
	var goal = Vector2i(5, 2)

	var straight: Array[Vector2i] = [Vector2i(3, 2), Vector2i(4, 2), Vector2i(5, 2)]
	check("Straight path uses 3 steps", movement.find_path(start, goal, [], 3) == straight)
	check("Maximum 2 steps rejects distant goal", movement.find_path(start, goal, [], 2).is_empty())

	var around = movement.find_path(start, goal, [Vector2i(3, 2)], 5)
	check("Finds a 5-step path around a unit",
		around.size() == 5 and not around.has(Vector2i(3, 2)) and around.back() == goal)

	check("Blocked destination returns empty path", movement.find_path(start, goal, [goal], 5).is_empty())
	check("Outside-grid destination returns empty path", movement.find_path(start, Vector2i(12, 2), [], 20).is_empty())
	check("Diagonal destination cannot be reached in 1 step", movement.find_path(start, Vector2i(3, 3), [], 1).is_empty())

	var corner = movement.find_path(start, Vector2i(3, 3), [], 2)
	check("Diagonal destination requires 2 steps", corner.size() == 2 and corner.back() == Vector2i(3, 3))
	check("Same start and goal returns empty path", movement.find_path(start, start, [], 3).is_empty())
	print("PASSED: ", passed_tests, "  FAILED: ", failed_tests)


# print PASS or FAIL and count it
func check(test_name: String, passed: bool) -> void:
	if passed:
		passed_tests += 1
		print("PASS: ", test_name)
	else:
		failed_tests += 1
		print("FAIL: ", test_name)
