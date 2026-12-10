extends Node2D

var passed_tests := 0
var failed_tests := 0


# unit stats and the damage triangle (Test Log 5 and 18)
func _ready() -> void:
	var unit_data = load("res://scripts/unit_data.gd").new()
	var damage = load("res://scripts/damage.gd").new()
	print("===== UNIT DATA AND DAMAGE TEST =====")
	check("Tank HP is 70", unit_data.get_stats("tank")["hp"] == 70)
	check("Ranged range is 3", unit_data.get_stats("ranged")["range"] == 3)
	check("Melee cost is 100", unit_data.get_stats("melee")["cost"] == 100)
	print("Next line should be a red error: Unknown unit type: dragon")
	check("Unknown type gives an empty result", unit_data.get_stats("dragon").is_empty())
	check("Melee vs Ranged = 37", damage.calculate_damage("melee", "ranged", 25) == 37)
	check("Melee vs Tank = 15", damage.calculate_damage("melee", "tank", 25) == 15)
	check("Melee vs Melee = 25", damage.calculate_damage("melee", "melee", 25) == 25)
	unit_data.free()
	damage.free()
	print("PASSED: ", passed_tests, "  FAILED: ", failed_tests)


# print PASS or FAIL and count it
func check(test_name: String, passed: bool) -> void:
	if passed:
		passed_tests += 1
		print("PASS: ", test_name)
	else:
		failed_tests += 1
		print("FAIL: ", test_name)
