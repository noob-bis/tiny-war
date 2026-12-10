extends Node2D

var checker = preload("res://scripts/attack_range.gd").new()
var passed_tests := 0
var failed_tests := 0


# melee and tank reach 1 tile, ranged reaches 3
func _ready() -> void:
	print("===== ATTACK RANGE TEST =====")
	var start = Vector2i(2, 2)
	check("Melee 1 tile", checker.can_attack(start, Vector2i(3, 2), 1))
	check("Melee 2 tiles", not checker.can_attack(start, Vector2i(4, 2), 1))
	check("Ranged 3 tiles", checker.can_attack(start, Vector2i(5, 2), 3))
	check("Ranged 4 tiles", not checker.can_attack(start, Vector2i(6, 2), 3))
	check("Tank 1 tile", checker.can_attack(start, Vector2i(3, 2), 1))
	check("Tank 2 tiles", not checker.can_attack(start, Vector2i(4, 2), 1))
	check("Outside grid", not checker.can_attack(Vector2i(0, 0), Vector2i(-1, 0), 3))
	print("PASSED: ", passed_tests, "  FAILED: ", failed_tests)


# print PASS or FAIL and count it
func check(test_name: String, passed: bool) -> void:
	if passed:
		passed_tests += 1
		print("PASS: ", test_name)
	else:
		failed_tests += 1
		print("FAIL: ", test_name)
