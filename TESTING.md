# Testing the Pyramid Planner System

## Quick Test Setup

### 1. Create a Test Scene

1. Create a new 3D scene in Godot
2. Add the following nodes:
   ```
   Node3D (root)
   ├── Controller
   ├── TestTrap1 (Node3D with testTrap.gd script)
   ├── TestTrap2 (Node3D with testTrap.gd script)
   └── Camera3D
   ```

### 2. Configure the Controller

- Attach `controller.gd` script to the Controller node
- The controller will automatically initialize with an 8x8x8 grid

### 3. Configure Input Map

Make sure you have an "action" input defined:
1. Go to Project → Project Settings → Input Map
2. Add an action called "action"
3. Bind it to the Enter/Return key

### 4. Configure TestTrap1 (Stationary Trigger)

In the inspector for TestTrap1:
- **Position**: Set to (0, 0, 0)
- **Script**: testTrap.gd
- **Movement**: Create new `NoMovement` resource
- **Attributes**: Add a new `TriggerAttribute`
  - **Trigger Mode**: Set to `Always` or `Immediate` for testing
  - **Triggered Objects**: Drag TestTrap2 into the array
  - **Trigger Once**: Uncheck for repeated testing
  - **Trigger On Adventurer Only**: Uncheck for testing

### 5. Configure TestTrap2 (Moving Target)

In the inspector for TestTrap2:
- **Position**: Set to (2, 0, 0)
- **Script**: testTrap.gd
- **Movement**: Create new `StepMovement` resource
  - **Direction**: North (or any direction)
  - **Steps**: 3
- **Step Execution**: Leave empty (will auto-create)
- **Attributes**: Leave empty for now

### 6. Test the System

1. Run the scene
2. Press **Enter** to start the turn
3. Watch the console output:
   - TestTrap1 should trigger TestTrap2
   - TestTrap2 should move 3 steps
   - System should return to Idle state

## Expected Behavior

### First Turn (Press Enter):
```
TestTrap1 planning...
TestTrap2 planning...
TestTrap1 moving from (0,0,0) to (0,0,0)
TestTrap2 moving from (2,0,0) to (2,0,1)
TestTrap2 planning... (loop back)
TestTrap2 moving from (2,0,1) to (2,0,2)
TestTrap2 planning... (loop back)
TestTrap2 moving from (2,0,2) to (2,0,3)
TestTrap1 interacting at (0,0,0)
TestTrap2 interacting at (2,0,3)
TestTrap1 triggered TestTrap2
Turn completed!
```

## Trigger Modes for Testing

### `OnContact` (Default)
- Only triggers when something touches it (shares same grid position)
- Good for pressure plates

### `Always`
- Triggers during every interaction phase
- Good for continuous effects

### `Immediate`
- Triggers once at the start of the first interaction phase
- Good for one-time setup triggers

### `Manual`
- Only triggers via code/external call
- Good for button-activated traps

## Testing Spawners

### Setup a Spawner Test:

**Scene structure:**
```
Node3D (root)
├── Controller
├── PressurePlate (Trap with testTrap.gd)
├── SpawnerTrap (Trap with testTrap.gd)
└── Camera3D
```

1. Create a **dart.tscn** scene:
   - Root node: Node3D with Trap script (or just make Trap the root)
   - Configure with Movement and Attributes as needed

2. Create **PressurePlate** (position 0,0,0):
   - Script: testTrap.gd
   - Movement: NoMovement
   - Attributes:
     - `TriggerAttribute`:
       - Trigger Mode: `Always` (for testing)
       - Trigger Once: Uncheck (to test multiple times)
       - **Triggered Objects**: Drag `SpawnerTrap` into the array!

3. Create **SpawnerTrap** (position 0,0,1):
   - Script: testTrap.gd
   - Movement: NoMovement
   - Attributes:
     - `SpawnerAttribute`:
       - Spawn Scene: dart.tscn
       - Spawned Movement: Create `StepMovement` (3 steps, North)
       - Spawn Pattern: Create `SpawnAdjacent` (Direction: East, Distance: 1)
       - Spawn Once: Check this!

4. Press **Enter** to test:
   - PressurePlate triggers during interaction phase
   - PressurePlate calls `SpawnerTrap.activate()`
   - SpawnerTrap's SpawnerAttribute spawns dart at position (1, 0, 1)
   - System automatically goes to Planning phase
   - Dart moves 3 steps north
   - Returns to Idle

### Alternative: Self-Triggering Spawner

You can also put both attributes on the same trap:

**SpawnerTrap**:
- Attributes:
  - `TriggerAttribute` (mode: Immediate, trigger_once: true)
  - `SpawnerAttribute` (...)

This will spawn once at the first interaction phase without needing a separate trigger!

### Spawn Patterns:

- **SpawnAtSource**: Spawns at spawner's position (default)
- **SpawnAdjacent**: 
  - `@export direction: Direction` (North/South/East/West/Up/Down/Random)
  - `@export distance: int` - tiles away
- **SpawnLine**: 
  - `@export direction: Vector3i` - spawn direction
  - `@export count: int` - number of objects
  - `@export spacing: int` - tiles between spawns
- **SpawnAllAdjacent**: 
  - `@export include_diagonals: bool` - spawn in all 6 (or 10) directions

## Debug Tips

1. **Check console output** - Each trap prints its state transitions
2. **Use breakpoints** in `_on_planning_start()` to step through
3. **Grid visualization** - Call `controller.grid.debug_print()` in console to see object positions
4. **Pending objects** - If system hangs, check `signal_barrier.get_pending_objects()`

## Common Issues

### Objects not moving
- Check that `movement.should_continue()` returns true
- Verify `action_completed` signal is emitted
- Check if destination is blocked

### Trigger not firing
- Verify `Trigger On Adventurer Only` is unchecked for testing
- Check that trigger mode is set correctly
- Make sure triggered objects have `activate()` method

### System stuck in state
- Signal barrier will timeout after 5 seconds
- Check console for "SignalBarrier timeout!" warnings
- Make sure all objects emit `action_completed`
