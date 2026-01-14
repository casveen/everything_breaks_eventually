extends Trap
class_name SpawnerTrap

# DEPRECATED: Use SpawnerAttribute instead!
# This is kept for reference. The new approach is:
# 1. Create a Trap with a SpawnerAttribute
# 2. Configure the SpawnerAttribute in the inspector
# 3. Use a TriggerAttribute to activate it

# Example setup in inspector:
# Trap:
#   attributes:
#     - TriggerAttribute (trigger_mode = OnContact)
#     - SpawnerAttribute:
#         spawn_scene = [your packed scene]
#         spawned_movement = [movement resource]
#         spawned_attributes = [array of attributes]
#         spawn_pattern = [SpawnAdjacent or other pattern]
#         spawn_once = true

# Old code below for reference:
# @export var spawn: PackedScene
# @export var spawnedAttributes: Array[Attribute]
# @export var spawnedMovement: Movement
# 
# func activate():
#     super.activate()
#     # Spawning now handled by SpawnerAttribute
