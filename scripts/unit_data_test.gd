extends Node2D

# Tiny War - Unit data and damage check (Test Log tests 5 and 18)
# Run this scene (F6) and read the Output panel.

var passed_tests: int = 0
var failed_tests: int = 0


func _ready() -> void:
	var unit_data = load("res://scripts/unit_data.gd").new()
	var damage = load("res://scripts/damage.gd").new()

	print("===== UNIT DATA AND DAMAGE TEST =====")

	# Test 5: the Scope stats (Change Request 3 numbers)
	check("Tank HP is 70", unit_data.get_stats("tank")["hp"] == 70)
	check("Ranged range is 3", unit_data.get_stats("ranged")["range"] == 3)
	check("Melee cost is 100", unit_data.get_stats("melee")["cost"] == 100)
	print("Next line should be a red error: Unknown unit type: dragon")
	check("Unknown type gives an empty result", unit_data.get_stats("dragon").is_empty())

	# Test 18: damage triangle with ATK 25
	check("Melee vs Ranged = 37", damage.calculate_damage("melee", "ranged", 25) == 37)
	check("Melee vs Tank = 15", damage.calculate_damage("melee", "tank", 25) == 15)
	check("Melee vs Melee = 25", damage.calculate_damage("melee", "melee", 25) == 25)

	unit_data.free()
	damage.free()

	print("===== TEST RESULTS =====")
	print("PASSED: ", passed_tests)
	print("FAILED: ", failed_tests)
	print("===== TEST COMPLETE =====")


func check(test_name: String, condition: bool) -> void:
	if condition:
		passed_tests += 1
		print("PASS: ", test_name)
	else:
		failed_tests += 1
		print("FAIL: ", test_name)
