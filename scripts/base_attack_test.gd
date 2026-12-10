extends Node2D

var base_attack = preload("res://scripts/base_attack.gd").new()
var base_position := Vector2i(2, 2)
var passed_tests := 0
var failed_tests := 0


# a base only hurts enemies right next to it
func _ready() -> void:
	print("===== BASE ATTACK TEST =====")
	check("Enemy above", damage_at(Vector2i(2, 1), true) == 10)
	check("Enemy below", damage_at(Vector2i(2, 3), true) == 10)
	check("Enemy left", damage_at(Vector2i(1, 2), true) == 10)
	check("Enemy right", damage_at(Vector2i(3, 2), true) == 10)
	check("Diagonal enemy", damage_at(Vector2i(3, 3), true) == 0)
	check("Friendly unit", damage_at(Vector2i(3, 2), false) == 0)
	check("Distant enemy", damage_at(Vector2i(6, 2), true) == 0)
	check("Outside grid", damage_at(Vector2i(-1, 2), true) == 0)
	print("PASSED: ", passed_tests, "  FAILED: ", failed_tests)


# damage the base would do to a unit on this tile
func damage_at(unit_position: Vector2i, is_enemy: bool) -> int:
	return base_attack.get_base_attack_damage(base_position, unit_position, is_enemy)


# print PASS or FAIL and count it
func check(test_name: String, passed: bool) -> void:
	if passed:
		passed_tests += 1
		print("PASS: ", test_name)
	else:
		failed_tests += 1
		print("FAIL: ", test_name)
