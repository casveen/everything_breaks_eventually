extends Resource
class_name SpawnPattern

# Base class for spawn patterns - determines WHERE objects spawn

# Returns array of Vector3i grid positions to spawn at
func get_spawn_positions(source) -> Array[Vector3i]:
	var positions: Array[Vector3i] = []
	positions.append(source.get_grid_position())
	return positions
