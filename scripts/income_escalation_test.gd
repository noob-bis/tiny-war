extends Node2D

var economy = preload("res://scripts/player_economy.gd").new()
var passed_tests := 0
var failed_tests := 0


# income starts at 60 and goes up by 10 every 5 turns
func _ready() -> void:
	add_child(economy)
	print("===== INCOME ESCALATION TEST =====")
	var expected = {1: 60, 5: 60, 6: 70, 10: 70, 11: 80, 15: 80, 16: 90,
		21: 100, 26: 110, 31: 120, 36: 130, 40: 130}
	for turn in expected:
		check("Turn %d gives %d coins" % [turn, expected[turn]], economy.get_income_for_turn(turn) == expected[turn])
	check("Turn 0 gives no income", economy.get_income_for_turn(0) == 0)
	check("Negative turn gives no income", economy.get_income_for_turn(-1) == 0)

	economy.give_passive_income(1, 1)
	check("Player 1 receives 60 coins on turn 1", economy.get_coins(1) == 260)
	economy.give_passive_income(1, 6)
	check("Player 1 receives 70 coins on turn 6", economy.get_coins(1) == 330)
	check("Player 2 balance stays at 200", economy.get_coins(2) == 200)
	economy.give_passive_income(2, 11)
	check("Player 2 receives 80 coins on turn 11", economy.get_coins(2) == 280)
	economy.give_passive_income(1, 0)
	check("Invalid turn does not add coins", economy.get_coins(1) == 330)

	economy.reset_economy()
	check("Player 1 resets to 200 coins", economy.get_coins(1) == 200)
	check("Player 2 resets to 200 coins", economy.get_coins(2) == 200)
	print("PASSED: ", passed_tests, "  FAILED: ", failed_tests)


# print PASS or FAIL and count it
func check(test_name: String, passed: bool) -> void:
	if passed:
		passed_tests += 1
		print("PASS: ", test_name)
	else:
		failed_tests += 1
		print("FAIL: ", test_name)
