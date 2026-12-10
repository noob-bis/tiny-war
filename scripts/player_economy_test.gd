extends Node2D

var economy = preload("res://scripts/player_economy.gd").new()
var signal_count := 0
var passed_tests := 0
var failed_tests := 0


# coins, income, reset and kill bonus
func _ready() -> void:
	add_child(economy)
	economy.coins_changed.connect(_on_coins_changed)
	print("===== PLAYER ECONOMY TEST =====")
	check("Player 1 starts with 200 coins", economy.get_coins(1) == 200)
	check("Player 2 starts with 200 coins", economy.get_coins(2) == 200)

	economy.give_passive_income(1)
	check("Player 1 receives 60 coins", economy.get_coins(1) == 260)
	check("Player 2 balance stays at 200", economy.get_coins(2) == 200)
	economy.give_passive_income(2)
	check("Player 2 receives 60 coins", economy.get_coins(2) == 260)
	economy.give_passive_income(1)
	check("Player 1 receives income again", economy.get_coins(1) == 320)
	check("Player balances are independent", economy.get_coins(1) == 320 and economy.get_coins(2) == 260)

	check("Invalid player number rejected", not economy.is_valid_player(3))
	economy.give_passive_income(3)
	check("Invalid player receives no coins", economy.get_coins(3) == 0)
	check("Income signals emitted correctly", signal_count == 3)

	economy.reset_economy()
	check("Player 1 resets to 200", economy.get_coins(1) == 200)
	check("Player 2 resets to 200", economy.get_coins(2) == 200)
	check("Reset signals emitted correctly", signal_count == 5)

	print("===== KILL BONUS TEST =====")
	check("Melee kill bonus is 25", economy.get_kill_bonus("melee") == 25)
	check("Ranged kill bonus is 30", economy.get_kill_bonus("ranged") == 30)
	check("Tank kill bonus is 37", economy.get_kill_bonus("tank") == 37)
	print("Next line should be a red error: Unknown unit type: wrong")
	check("Invalid unit returns 0", economy.get_kill_bonus("wrong") == 0)
	check("Kill bonus does not change player balances", economy.get_coins(1) == 200 and economy.get_coins(2) == 200)
	print("PASSED: ", passed_tests, "  FAILED: ", failed_tests)


# count balance updates
func _on_coins_changed(_player_number: int, _new_balance: int) -> void:
	signal_count += 1


# print PASS or FAIL and count it
func check(test_name: String, passed: bool) -> void:
	if passed:
		passed_tests += 1
		print("PASS: ", test_name)
	else:
		failed_tests += 1
		print("FAIL: ", test_name)
