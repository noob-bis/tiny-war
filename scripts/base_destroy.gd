extends Node2D

signal base_destroyed(player_id: int)
signal damage_state_changed(player_id: int, state: String)

const MAX_BASE_HP = 60
const SMOKE_HP = 40
const FIRE_HP = 20

@export var player_id: int = 1

var base_hp: int = MAX_BASE_HP


# how damaged the base looks
func get_damage_state() -> String:
	if base_hp <= 0:
		return "destroyed"
	if base_hp <= FIRE_HP:
		return "fire"
	if base_hp <= SMOKE_HP:
		return "smoke"
	return "healthy"


# lose HP and report if the base changes or dies
func take_damage(damage: int) -> void:
	if base_hp <= 0 or damage <= 0:
		return
	var old_state = get_damage_state()
	base_hp = max(0, base_hp - damage)

	if get_damage_state() != old_state:
		damage_state_changed.emit(player_id, get_damage_state())
	if base_hp <= 0:
		base_destroyed.emit(player_id)
