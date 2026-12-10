extends Node

signal phase_changed(player, phase)
signal player_changed(player)

const PHASES = ["Income", "Command", "End"]

var current_player = 1
var current_phase_index = 0
var match_started = false


# name of the current phase
func get_current_phase():
	return PHASES[current_phase_index]


# start the match with the player who won the coin flip
func start_match(starting_player):
	if match_started or starting_player not in [1, 2]:
		return
	current_player = starting_player
	current_phase_index = 0
	match_started = true
	player_changed.emit(current_player)
	phase_changed.emit(current_player, get_current_phase())


# go to the next phase, after "End" it is the other player's turn
func advance_phase():
	if not match_started:
		return
	if current_phase_index == PHASES.size() - 1:
		current_phase_index = 0
		current_player = 3 - current_player
		player_changed.emit(current_player)
	else:
		current_phase_index += 1
	phase_changed.emit(current_player, get_current_phase())


# back to the beginning for a new match
func reset() -> void:
	current_player = 1
	current_phase_index = 0
	match_started = false
