extends SpawnPattern
class_name SpawnAllAdjacent

@export var include_diagonals: bool = false

func get_spawn_positions(source) -> Array[Vector3i]:
	var positions: Array[Vector3i] = []
	var source_pos = source.get_grid_position()
	
	# Cardinal directions
	var directions = [
		Vector3i.FORWARD, Vector3i.BACK,
		Vector3i.RIGHT, Vector3i.LEFT,
		Vector3i.UP, Vector3i.DOWN
	]
	
	# Add diagonals if requested (2D only for now)
	if include_diagonals:
		directions.append_array([
			Vector3i(1, 0, 1), Vector3i(-1, 0, 1),
			Vector3i(1, 0, -1), Vector3i(-1, 0, -1)
		])
	
	for dir in directions:
		positions.append(source_pos + dir)
	
	return positions
