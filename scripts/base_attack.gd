extends Node

const BASE_DAMAGE = 10


# true if the unit is right next to the base (no diagonal)
func is_adjacent(base_position: Vector2i, unit_position: Vector2i) -> bool:
	if not GridUtils.is_cell_inside(base_position) or not GridUtils.is_cell_inside(unit_position):
		return false
	var difference = unit_position - base_position
	return abs(difference.x) + abs(difference.y) == 1


# damage the base does to this unit
func get_base_attack_damage(base_position: Vector2i, unit_position: Vector2i, is_enemy: bool) -> int:
	if is_enemy and is_adjacent(base_position, unit_position):
		return BASE_DAMAGE
	return 0
