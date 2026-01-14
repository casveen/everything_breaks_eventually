# Pyramid Planner - Architecture Documentation

## Overview
Turn-based 3D grid game where objects (adventurers, traps) move and interact in synchronized phases controlled by a central Controller using signal barriers.

## State Machine Flow
```
Idle → Planning → Moving → (loop Planning/Moving) → Interacting → (Idle or Planning)
```

**States:**
- **Idle**: Wait for player input
- **Planning**: Objects decide next move (Movement resource checks grid, plans destination)
- **Moving**: Objects execute one step (Step resource animates movement)
- **Loop**: Planning ↔ Moving until `can_continue_moving()` returns false
- **Interacting**: Objects interact with co-located objects on grid
- **Branch**: Interactions can trigger movement → skip Idle, go to Planning

## Signal Barrier Pattern
Synchronizes async object actions (like Java's CyclicBarrier):
1. Controller: `signal_barrier.setup(objects, callback)`
2. Controller emits state signal (e.g., `planning_start`)
3. Objects work → emit `action_completed`
4. Barrier tracks completion in Dictionary
5. When ALL complete → fires callback to next state
6. 5s timeout protection prevents stuck states

## Object Registry
Maintains typed lists: `objects`, `adventurers`, `non_adventurers`

**Required interface (enforced via assertions):**
- `can_continue_moving() -> bool`
- `action_completed` signal
- `_on_planning_start()`, `_on_movement_start()`, `_on_interaction_start()`

## Movement System
Objects use two resources:

**Movement Resource** = WHEN to stop (condition)
- `NoMovement`: Never moves
- `StepMovement`: Move exactly N steps (`@export steps: int`)
- `UntilMovement`: Move until condition (`@export condition: Collision/Distance/TargetReached`)
- Methods: `should_continue(obj) -> bool`, `plan_next_destination(obj, grid_pos) -> Vector3i`, `stop_moving(obj)`, `on_step_completed(obj)`
- All have `@export direction: Direction` (North/South/East/West/Up/Down)

**StepExecution Resource** = HOW to execute one step (animation)
- `@export animation_speed: float`, `@export tween_duration: float`
- Methods: `execute_step(obj, destination)`, emits `step_completed` signal
- Uses Godot Tween for smooth movement

## Grid System
Centralized 3D grid in Controller for spatial queries and collision detection.

**Storage:** `Dictionary {Vector3i: Array[Object]}` - multiple objects per tile (stacking allowed)

**Key Methods:**
- `add_object(obj, pos)`, `remove_object(obj, pos)`, `move_object(obj, from, to)`
- `get_objects_at(pos) -> Array` - get all objects at position
- `is_position_blocked(pos) -> bool` - checks if any object has `is_blocking()` = true
- `get_objects_in_line(start, direction, max_dist) -> Array` - ray cast
- `get_first_blocking_in_line(start, direction) -> Dictionary` - for collision checks
- `world_to_grid(Vector3) -> Vector3i`, `grid_to_world(Vector3i) -> Vector3`

**Collision:** Objects with `is_blocking() -> bool` method block movement (e.g., walls)

**Registration:** Controller adds objects to grid on `register()`, updates on movement

## Interaction System
Objects have `@export attributes: Array[Attribute]` resources:
- `ContactDamageAttribute`: `@export damage: int` - calls `target.take_damage(damage, source)`
- `FlammableAttribute`: `@export combustible: bool`, `@export spread_fire: bool` - calls `target.ignite()`
- `PoisonousAttribute`: `@export poison_damage: int`, `@export poison_duration: int` - calls `target.apply_poison()`
- `TriggerAttribute`: 
  - `@export triggered_objects: Array[NodePath]` - objects to activate
  - `@export trigger_mode: TriggerMode` - OnContact/Always/Immediate/Manual
  - `@export trigger_once: bool` - only trigger once
  - `@export trigger_on_adventurer_only: bool` - only activate for adventurers
  - Calls `obj.activate()` and `controller.trigger_movement_from_interaction()`
- `SpawnerAttribute`:
  - `@export spawn_scene: PackedScene` - scene to spawn
  - `@export spawned_movement: Movement` - movement for spawned object
  - `@export spawned_attributes: Array[Attribute]` - attributes for spawned object
  - `@export spawn_pattern: SpawnPattern` - where to spawn (AtSource/Adjacent/Line/AllAdjacent)
  - `@export spawn_once: bool` - only spawn once
  - Spawns during interaction phase, triggers movement phase for spawned objects

**Cascading Events:** `TriggerAttribute` and `SpawnerAttribute` automatically trigger movement phase for chain reactions

**Spawn Patterns:** Resources define spawn locations (AtSource, Adjacent, Line, AllAdjacent) with configurable options

## Object Implementation Example
```gdscript
extends Node3D
class_name Trap

signal action_completed

@export var attributes: Array[Attribute]
@export var movement: Movement = NoMovement.new()
@export var step_execution: StepExecution
@export var is_blocking_object: bool = false

var current_grid_pos: Vector3i
var destination: Vector3i
var controller: Controller

func _ready():
    controller = get_tree().current_scene.find_child("Controller")
    await controller._ready
    controller.register(self)
    current_grid_pos = controller.grid.world_to_grid(global_position)
    destination = current_grid_pos
    if not step_execution:
        step_execution = StepExecution.new()

func is_blocking() -> bool:
    return is_blocking_object

func can_continue_moving() -> bool:
    return movement.should_continue(self)

func get_grid_position() -> Vector3i:
    return current_grid_pos

func _on_planning_start() -> void:
    if can_continue_moving():
        var next_pos = movement.plan_next_destination(self, current_grid_pos)
        if not controller.grid.is_position_blocked(next_pos):
            destination = next_pos
        else:
            movement.stop_moving(self)
    action_completed.emit()

func _on_movement_start() -> void:
    if can_continue_moving() and destination != current_grid_pos:
        controller.grid.move_object(self, current_grid_pos, destination)
        step_execution.execute_step(self, controller.grid.grid_to_world(destination))
        await step_execution.step_completed
        current_grid_pos = destination
        if movement.has_method("on_step_completed"):
            movement.on_step_completed(self)
    action_completed.emit()

func _on_interaction_start() -> void:
    var objects_here = controller.grid.get_objects_at(current_grid_pos)
    for obj in objects_here:
        if obj != self:
            for attribute in attributes:
                attribute.interact(self, obj)
    action_completed.emit()
```

## Key Design Decisions

**Signal Barrier over Godot Groups:** Explicit type safety, timeout protection, easy debugging

**Separate Planning/Moving:** Planning = fast calculations, Moving = slow animations. Allows reaction to world state changes between steps.

**Centralized Grid:** Single source of truth for positions, easy spatial queries, supports stacking (multiple objects per tile)

**Modular Architecture:** SignalBarrier, ObjectRegistry, and Grid are separate reusable classes

## File Structure
```
controller.gd - Main state machine coordinator
signalBarrier.gd - Synchronization barrier (RefCounted)
objectRegistry.gd - Object tracking and type safety (RefCounted)
grid.gd - 3D spatial grid system (RefCounted)
traps/
  trap.gd - Base trap/object class
  movement/ - Movement condition resources
    movement.gd - Base movement class
    nomovement.gd - Never moves
    step.gd - Move N steps
    until.gd - Move until condition
    stepExecution.gd - Animation/tween execution
  attributes/ - Interaction behavior resources
    attribute.gd - Base attribute class
    contactDamage.gd - Deal damage on contact
    flammable.gd - Fire spreading
    poisonous.gd - Poison application
    trigger.gd - Activate other objects
adventurers/
  adventurer.tscn - Player characters
```

## Implementation Status
- ✅ State machine with Planning → Moving loop
- ✅ Signal barrier synchronization
- ✅ Object registry with type safety
- ✅ 3D Grid system with collision detection
- ✅ Movement resources: `NoMovement`, `StepMovement`, `UntilMovement`
- ✅ StepExecution resource for animation
- ✅ Attributes: `ContactDamage`, `Flammable`, `Poisonous`, `Trigger`
- ✅ Trap class fully integrated with architecture

## Future: Separate Adventurer Phases
Add `State.AdventurerMoving` and `State.AdventurerInteracting` to allow traps to move first, then adventurers react.
