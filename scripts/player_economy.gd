extends Node

signal coins_changed(player_number: int, new_balance: int)

const STARTING_COINS = 200
const PASSIVE_INCOME = 60
const INCOME_INCREASE = 10
const TURNS_PER_INCREASE = 5

var player_coins = {1: STARTING_COINS, 2: STARTING_COINS}


# only player 1 and 2 exist
func is_valid_player(player_number: int) -> bool:
	return player_number == 1 or player_number == 2


# coins a player has now
func get_coins(player_number: int) -> int:
	if not is_valid_player(player_number):
		return 0
	return player_coins[player_number]


# income goes up a bit every 5 turns
func get_income_for_turn(turn_number: int) -> int:
	if turn_number < 1:
		return 0
	return PASSIVE_INCOME + (turn_number - 1) / TURNS_PER_INCREASE * INCOME_INCREASE


# give the income of this turn
func give_passive_income(player_number: int, turn_number: int = 1) -> void:
	add_coins(player_number, get_income_for_turn(turn_number))


# pay for something, returns false if there are not enough coins
func spend_coins(player_number: int, amount: int) -> bool:
	if not is_valid_player(player_number) or amount <= 0 or player_coins[player_number] < amount:
		return false
	player_coins[player_number] -= amount
	coins_changed.emit(player_number, player_coins[player_number])
	return true


# give coins to a player
func add_coins(player_number: int, amount: int) -> void:
	if not is_valid_player(player_number) or amount <= 0:
		return
	player_coins[player_number] += amount
	coins_changed.emit(player_number, player_coins[player_number])


# both players back to the starting coins
func reset_economy() -> void:
	for player_number in player_coins:
		player_coins[player_number] = STARTING_COINS
		coins_changed.emit(player_number, STARTING_COINS)


# a kill gives a quarter of the unit's cost
func get_kill_bonus(unit_type: String) -> int:
	return int(UnitData.get_stats(unit_type).get("cost", 0) * 0.25)
