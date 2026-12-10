extends Node

const DIRECTIONS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]


# how many tiles this unit type can move
func get_movement_range(unit_type: String) -> int:
	return int(UnitData.get_stats(unit_type).get("move", 0))


# shortest path from start to goal (BFS), empty if the unit cannot get there
func find_path(start: Vector2i, goal: Vector2i, blocked: Array, max_steps: int) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	if not GridUtils.is_cell_inside(start) or goal in blocked or max_steps <= 0:
		return path

	var queue: Array[Vector2i] = [start]
	var steps = {start: 0}
	var came_from = {}
	var index = 0
	while index < queue.size():
		var current = queue[index]
		index += 1
		if current == goal:
			break
		if steps[current] >= max_steps:
			continue
		for direction in DIRECTIONS:
			var next = current + direction
			if GridUtils.is_cell_inside(next) and next not in blocked and not steps.has(next):
				steps[next] = steps[current] + 1
				came_from[next] = current
				queue.append(next)

	if not came_from.has(goal):
		return path
	var tile = goal
	while tile != start:
		path.push_front(tile)
		tile = came_from[tile]
	return path
