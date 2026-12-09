extends Node

const UNIT_STATS = {
	"melee": {"hp": 50, "atk": 25, "move": 2, "range": 1, "cost": 100},
	"ranged": {"hp": 35, "atk": 25, "move": 2, "range": 3, "cost": 120},
	"tank": {"hp": 70, "atk": 20, "move": 2, "range": 1, "cost": 150},
}

# to get units data
func get_stats(unit_type: String) -> Dictionary:
	if not UNIT_STATS.has(unit_type):
		push_error("Unknown unit type: " + unit_type) # a typo shows in the Output panel instead of failing silently
	return UNIT_STATS.get(unit_type, {}) # get() will look up unit_type, it nothing match, it return {} ~ empty Dic as fallback (because our return type is a Dictionary)
