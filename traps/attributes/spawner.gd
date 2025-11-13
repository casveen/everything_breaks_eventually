extends Attribute
class_name SpawnerAttribute

@export var spawn_scene: PackedScene  # The scene to spawn
@export var spawned_attributes: Array[Attribute]  # Attributes to give spawned object
@export var spawned_movement: Movement  # Movement to give spawned object
@export var spawn_pattern: SpawnPattern  # How/where to spawn
@export var spawn_once: bool = true

var has_spawned: bool = false

func interact(source, target) -> void:
	# Spawn during interaction phase
	# Note: target can be null if triggered via activate()
	_try_spawn(source)

func manual_trigger(source) -> void:
	"""Called when parent trap is activated"""
	_try_spawn(source)

func _try_spawn(source) -> void:
	print("    [SpawnerAttribute] %s attempting to spawn" % source.name)
	
	if spawn_once and has_spawned:
		print("      -> Already spawned (spawn_once = true)")
		return
	
	if not spawn_scene:
		push_warning("SpawnerAttribute on '%s' has no spawn_scene set!" % source.name)
		return
	
	# Get spawn positions from pattern
	var spawn_positions = []
	if spawn_pattern:
		spawn_positions = spawn_pattern.get_spawn_positions(source)
		print("      -> Spawn pattern: %s, positions: %d" % [spawn_pattern.get_script().get_global_name(), spawn_positions.size()])
	else:
		# Default: spawn at source position
		spawn_positions = [source.get_grid_position()]
		print("      -> No spawn pattern, using source position")
	
	# Spawn at each position
	for grid_pos in spawn_positions:
		print("      -> Spawning at %s" % grid_pos)
		_spawn_at_position(source, grid_pos)
	
	has_spawned = true

func _spawn_at_position(source, grid_pos: Vector3i) -> void:
	var controller = source.controller
	
	# Check if position is available
	if controller.grid.is_position_blocked(grid_pos):
		print("        ✗ Can't spawn at %s - blocked!" % grid_pos)
		return
	
	# Instantiate the scene
	var instance = spawn_scene.instantiate()
	print("        ✓ Instantiated scene")
	
	# Find the Trap node (could be root or child)
	var trap_node = null
	if instance is Trap:
		trap_node = instance
		print("        ✓ Instance is Trap (root node)")
	else:
		trap_node = instance.find_child("*", true, false) as Trap
		if not trap_node:
			trap_node = instance.get_node_or_null("Trap")
		if trap_node:
			print("        ✓ Found Trap child node")
	
	if not trap_node:
		push_error("SpawnerAttribute: Spawned scene must have a Trap node!")
		instance.queue_free()
		return
	
	# Configure the spawned trap
	if spawned_movement:
		trap_node.movement = spawned_movement.duplicate()
		print("        ✓ Assigned movement: %s" % spawned_movement.get_script().get_global_name())
	if not spawned_attributes.is_empty():
		trap_node.attributes = spawned_attributes.duplicate()
		print("        ✓ Assigned %d attributes" % spawned_attributes.size())
	
	# Set world position
	var world_pos = controller.grid.grid_to_world(grid_pos)
	instance.global_position = world_pos
	print("        ✓ Set position: %s" % world_pos)
	
	# Add to scene tree
	source.get_tree().current_scene.add_child(instance)
	print("        ✓ Added to scene tree as '%s'" % instance.name)
	
	# Trigger movement phase so spawned object can act
	controller.trigger_movement_from_interaction()

func reset() -> void:
	has_spawned = false
