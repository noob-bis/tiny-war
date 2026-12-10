extends Node


# true if the target is close enough (no diagonal)
func can_attack(attacker_position: Vector2i, target_position: Vector2i, attack_range: int) -> bool:
	if not GridUtils.is_cell_inside(attacker_position) or not GridUtils.is_cell_inside(target_position):
		return false
	var distance = abs(target_position.x - attacker_position.x) + abs(target_position.y - attacker_position.y)
	return distance > 0 and distance <= attack_range
