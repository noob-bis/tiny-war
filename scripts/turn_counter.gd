extends Node

signal turn_limit_reached

const MAX_TURNS = 40

var completed_turns: int = 0
var game_over: bool = false


# count a finished turn and tell the game at turn 40
func complete_turn() -> void:
	if game_over:
		return
	completed_turns += 1
	if completed_turns >= MAX_TURNS:
		game_over = true
		turn_limit_reached.emit()


# turns played so far
func get_completed_turns() -> int:
	return completed_turns


# true after turn 40
func has_reached_turn_limit() -> bool:
	return game_over


# start counting from zero
func reset_counter() -> void:
	completed_turns = 0
	game_over = false
