extends RefCounted

# Grid BFS for zombie pursuit. Scene-specific detection and combat remain in main.
static func next_step(tiles: Array, start: Vector2i, player: Vector2i, zombies: Array[Vector2i], map_w: int, map_h: int, floor_tile: int) -> Vector2i:
	var queue: Array[Vector2i] = [start]
	var previous: Dictionary = {start:Vector2i(-1,-1)}
	var goal := Vector2i(-1,-1)
	var directions: Array[Vector2i] = [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]
	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()
		if abs(current.x-player.x)+abs(current.y-player.y) == 1:
			goal = current
			break
		for direction in directions:
			var next: Vector2i = current+direction
			if next.x < 0 or next.y < 0 or next.x >= map_w or next.y >= map_h: continue
			if next == player or int(tiles[next.y][next.x]) != floor_tile or zombies.has(next) or previous.has(next): continue
			previous[next] = current
			queue.append(next)
	if goal == Vector2i(-1,-1) or goal == start: return start
	var cursor: Vector2i = goal
	while previous[cursor] != start:
		cursor = previous[cursor]
	return cursor
