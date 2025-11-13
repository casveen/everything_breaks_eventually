extends SpawnPattern
class_name SpawnAtSource

# Spawns at the spawner's position

func get_spawn_positions(source) -> Array[Vector3i]:
	var positions: Array[Vector3i] = []
	positions.append(source.get_grid_position())
	return positions
