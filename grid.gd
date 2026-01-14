extends RefCounted
class_name Grid

# Dictionary of {Vector3i: Array[Object]} - multiple objects can occupy same tile
var tiles: Dictionary = {}
var bounds: Vector3i = Vector3i(8, 8, 8)  # Default, can be set per stage

func _init(grid_bounds: Vector3i = Vector3i(8, 8, 8)):
	bounds = grid_bounds

# ===== CORE OPERATIONS =====

func add_object(obj, pos: Vector3i) -> void:
	if not tiles.has(pos):
		tiles[pos] = []
	if obj not in tiles[pos]:
		tiles[pos].append(obj)

func remove_object(obj, pos: Vector3i) -> void:
	if tiles.has(pos):
		tiles[pos].erase(obj)
		if tiles[pos].is_empty():
			tiles.erase(pos)

func move_object(obj, from: Vector3i, to: Vector3i) -> void:
	remove_object(obj, from)
	add_object(obj, to)

# ===== QUERIES =====

func get_objects_at(pos: Vector3i) -> Array:
	"""Get all objects at a specific position"""
	return tiles.get(pos, []).duplicate()

func is_position_blocked(pos: Vector3i) -> bool:
	"""Check if position has any blocking objects"""
	if not tiles.has(pos):
		return false
	
	var objects = tiles[pos]
	for obj in objects:
		if obj.has_method("is_blocking") and obj.is_blocking():
			return true
	return false

func get_adjacent(pos: Vector3i, direction: Vector3i) -> Array:
	"""Get all objects in an adjacent tile"""
	return get_objects_at(pos + direction)

func get_all_adjacent(pos: Vector3i) -> Dictionary:
	"""Get all objects in all 6 adjacent tiles (3D)"""
	var adjacent = {}
	var directions = [
		Vector3i.RIGHT, Vector3i.LEFT,
		Vector3i.UP, Vector3i.DOWN,
		Vector3i.FORWARD, Vector3i.BACK
	]
	
	for dir in directions:
		var objects = get_adjacent(pos, dir)
		if not objects.is_empty():
			adjacent[dir] = objects
	
	return adjacent

func get_objects_in_line(start: Vector3i, direction: Vector3i, max_distance: int = -1) -> Array:
	"""Get all objects along a ray from start in direction"""
	var objects_in_line = []
	var current_pos = start + direction
	var distance = 0
	
	while is_within_bounds(current_pos):
		if max_distance > 0 and distance >= max_distance:
			break
		
		var objects = get_objects_at(current_pos)
		for obj in objects:
			objects_in_line.append({
				"object": obj,
				"position": current_pos,
				"distance": distance + 1
			})
		
		current_pos += direction
		distance += 1
	
	return objects_in_line

func get_first_blocking_in_line(start: Vector3i, direction: Vector3i, max_distance: int = -1) -> Dictionary:
	"""Find the first blocking object in a line, useful for movement planning"""
	var current_pos = start + direction
	var distance = 0
	
	while is_within_bounds(current_pos):
		if max_distance > 0 and distance >= max_distance:
			break
		
		if is_position_blocked(current_pos):
			var blocking_obj = null
			for obj in get_objects_at(current_pos):
				if obj.has_method("is_blocking") and obj.is_blocking():
					blocking_obj = obj
					break
			
			return {
				"blocked": true,
				"position": current_pos,
				"distance": distance + 1,
				"blocking_object": blocking_obj
			}
		
		current_pos += direction
		distance += 1
	
	return {"blocked": false}

# ===== HELPER METHODS =====

func is_within_bounds(pos: Vector3i) -> bool:
	"""Check if position is within grid bounds"""
	return (pos.x >= 0 and pos.x < bounds.x and
			pos.y >= 0 and pos.y < bounds.y and
			pos.z >= 0 and pos.z < bounds.z)

func world_to_grid(world_pos: Vector3) -> Vector3i:
	"""Convert world position to grid coordinates"""
	return Vector3i(
		roundi(world_pos.x),
		roundi(world_pos.y),
		roundi(world_pos.z)
	)

func grid_to_world(grid_pos: Vector3i) -> Vector3:
	"""Convert grid coordinates to world position"""
	return Vector3(grid_pos)

func get_all_occupied_positions() -> Array:
	"""Get list of all positions that have objects"""
	return tiles.keys()

func get_total_object_count() -> int:
	"""Count total objects on grid"""
	var count = 0
	for objects in tiles.values():
		count += objects.size()
	return count

func clear() -> void:
	"""Remove all objects from grid"""
	tiles.clear()
