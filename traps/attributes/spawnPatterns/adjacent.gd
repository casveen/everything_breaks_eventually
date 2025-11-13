extends SpawnPattern
class_name SpawnAdjacent

enum Direction {North, South, East, West, Up, Down, Random}

@export var direction: Direction = Direction.North
@export var distance: int = 1  # How many tiles away

func get_spawn_positions(source) -> Array[Vector3i]:
	var positions: Array[Vector3i] = []
	var source_pos = source.get_grid_position()
	
	var offset = _get_direction_offset()
	positions.append(source_pos + offset * distance)
	
	return positions

func _get_direction_offset() -> Vector3i:
	if direction == Direction.Random:
		var dirs = [
			Vector3i.FORWARD, Vector3i.BACK,
			Vector3i.RIGHT, Vector3i.LEFT,
			Vector3i.UP, Vector3i.DOWN
		]
		return dirs[randi() % dirs.size()]
	
	match direction:
		Direction.North: return Vector3i.FORWARD
		Direction.South: return Vector3i.BACK
		Direction.East: return Vector3i.RIGHT
		Direction.West: return Vector3i.LEFT
		Direction.Up: return Vector3i.UP
		Direction.Down: return Vector3i.DOWN
		_: return Vector3i.FORWARD
