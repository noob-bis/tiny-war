extends Node

# the type on the left is strong against the type on the right
const COUNTERS = {"melee": "ranged", "ranged": "tank", "tank": "melee"}


# 1.5 when strong, 0.6 when weak, 1.0 otherwise
func get_modifier(attacker_type: String, target_type: String) -> float:
	if COUNTERS.get(attacker_type) == target_type:
		return 1.5
	if COUNTERS.get(target_type) == attacker_type:
		return 0.6
	return 1.0


# final damage, rounded down
func calculate_damage(attacker_type: String, target_type: String, atk: int) -> int:
	return floori(atk * get_modifier(attacker_type, target_type))
