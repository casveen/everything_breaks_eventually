extends SpawnPattern
class_name SpawnLine

@export var direction: Vector3i = Vector3i.FORWARD
@export var count: int = 3  # Number of objects to spawn
@export var spacing: int = 1  # Tiles between spawns

func get_spawn_positions(source) -> Array[Vector3i]:
	var positions: Array[Vector3i] = []
	var source_pos = source.get_grid_position()
	
	for i in range(count):
		var offset = direction * spacing * (i + 1)
		positions.append(source_pos + offset)
	
	return positions
