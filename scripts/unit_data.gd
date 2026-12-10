extends Node

const UNIT_STATS = {
	"melee": {"hp": 50, "atk": 25, "move": 2, "range": 1, "cost": 100},
	"ranged": {"hp": 35, "atk": 25, "move": 2, "range": 3, "cost": 120},
	"tank": {"hp": 70, "atk": 20, "move": 2, "range": 1, "cost": 150},
}


# stats of a unit type, empty if the name is wrong
func get_stats(unit_type: String) -> Dictionary:
	if not UNIT_STATS.has(unit_type):
		push_error("Unknown unit type: " + unit_type)
	return UNIT_STATS.get(unit_type, {})
