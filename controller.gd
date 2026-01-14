extends Node
class_name Controller

signal planning_start
signal movement_start
signal interact_start
signal state_completed  # Emitted when all registered objects finish their actions

enum State {Idle, PlanningMovement, Moving, Interacting}

@export var debug_mode: bool = true  # Toggle debugging output

var state: State
var object_registry: ObjectRegistry
var signal_barrier: SignalBarrier
var timeout_timer: Timer
var grid: Grid
var movement_triggered_by_interaction: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	state = State.Idle
	object_registry = ObjectRegistry.new()
	signal_barrier = SignalBarrier.new()
	grid = Grid.new(Vector3i(8, 8, 8))  # Default size, can be changed per stage
	
	# Create timeout timer
	timeout_timer = Timer.new()
	timeout_timer.one_shot = true
	add_child(timeout_timer)
	
	if debug_mode:
		print("=== Controller Ready ===")
		print("Grid bounds: %s" % grid.bounds)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event):
	if event.is_action_pressed("action") and state == State.Idle:
		if debug_mode:
			print("\n=== INPUT: Starting new turn ===")
		start_planning_phase()

# ===== PLANNING PHASE =====
func start_planning_phase() -> void:
	state = State.PlanningMovement
	
	var active_planners = object_registry.get_objects_that_can_move()
	
	if debug_mode:
		print("\n--- PLANNING PHASE ---")
		print("Total registered objects: %d" % object_registry.get_all_objects().size())
		print("Objects that can move: %d" % active_planners.size())
		for obj in active_planners:
			print("  - %s at %s" % [obj.name, obj.get_grid_position()])
	
	if active_planners.is_empty():
		if debug_mode:
			print("No objects can move, skipping to interaction")
		start_interaction_phase()
		return
	
	signal_barrier.setup(active_planners, _on_planning_phase_complete)
	timeout_timer.start(signal_barrier.timeout)
	timeout_timer.timeout.connect(signal_barrier._on_timeout, CONNECT_ONE_SHOT)
	
	planning_start.emit()

func _on_planning_phase_complete() -> void:
	timeout_timer.stop()
	signal_barrier.reset()
	
	if debug_mode:
		print("Planning phase complete")
	
	start_movement_phase()

# ===== MOVEMENT PHASE =====
func start_movement_phase() -> void:
	state = State.Moving
	
	var active_movers = object_registry.get_objects_that_can_move()
	
	if debug_mode:
		print("\n--- MOVEMENT PHASE ---")
		print("Objects moving: %d" % active_movers.size())
		for obj in active_movers:
			if obj.has_method("get_grid_position"):
				print("  - %s at %s" % [obj.name, obj.get_grid_position()])
	
	signal_barrier.setup(active_movers, _on_movement_phase_complete)
	timeout_timer.start(signal_barrier.timeout)
	timeout_timer.timeout.connect(signal_barrier._on_timeout, CONNECT_ONE_SHOT)
	
	movement_start.emit()

func _on_movement_phase_complete() -> void:
	timeout_timer.stop()
	signal_barrier.reset()
	
	# Check if any objects can still move (loop back to planning)
	var still_moving = object_registry.get_objects_that_can_move().size()
	
	if debug_mode:
		print("Movement phase complete. Objects still wanting to move: %d" % still_moving)
	
	if still_moving > 0:
		start_planning_phase()
	else:
		start_interaction_phase()

# ===== INTERACTION PHASE =====
func start_interaction_phase() -> void:
	state = State.Interacting
	movement_triggered_by_interaction = false
	
	var all_objects = object_registry.get_all_objects()
	
	if debug_mode:
		print("\n--- INTERACTION PHASE ---")
		print("Objects interacting: %d" % all_objects.size())
		for obj in all_objects:
			if obj.has_method("get_grid_position"):
				var pos = obj.get_grid_position()
				var objects_at_pos = grid.get_objects_at(pos)
				print("  - %s at %s (with %d other objects)" % [obj.name, pos, objects_at_pos.size() - 1])
	
	signal_barrier.setup(all_objects, _on_interaction_phase_complete)
	timeout_timer.start(signal_barrier.timeout)
	timeout_timer.timeout.connect(signal_barrier._on_timeout, CONNECT_ONE_SHOT)
	
	interact_start.emit()

func _on_interaction_phase_complete() -> void:
	timeout_timer.stop()
	signal_barrier.reset()
	
	# Check if interactions triggered movement
	var triggered = movement_triggered_by_interaction
	var can_move = object_registry.get_objects_that_can_move().size()
	
	if debug_mode:
		print("Interaction phase complete")
		print("  - Movement triggered by interaction: %s" % triggered)
		print("  - Objects that can move: %d" % can_move)
	
	if triggered or can_move > 0:
		if debug_mode:
			print("  -> Continuing to planning phase (cascading event)")
		start_planning_phase()  # Skip Idle, go straight to planning!
	else:
		state = State.Idle
		state_completed.emit()
		if debug_mode:
			print("\n=== TURN COMPLETED - Back to Idle ===\n")

# ===== HELPER FUNCTIONS =====
func on_object_completed(obj) -> void:
	# Called by objects when they finish their action
	if debug_mode:
		var pending = signal_barrier.get_pending_objects()
		print("  ✓ %s completed (pending: %d)" % [obj.name, pending.size()])
	signal_barrier.mark_completed(obj)

func trigger_movement_from_interaction() -> void:
	# Called by objects during interaction to signal movement should continue
	if debug_mode:
		print("  ! Movement triggered from interaction")
	movement_triggered_by_interaction = true

func register(obj) -> void:
	if obj.has_method("is_adventurer") and obj.is_adventurer():
		object_registry.register_adventurer(obj)
	else:
		object_registry.register_non_adventurer(obj)
	
	# Register object position on grid
	var grid_pos = grid.world_to_grid(obj.global_position)
	grid.add_object(obj, grid_pos)
	
	if debug_mode:
		print("Registered: %s at grid position %s" % [obj.name, grid_pos])
		if obj.has_method("get") and obj.get("attributes"):
			print("  - Attributes: %d" % obj.attributes.size())
			for attr in obj.attributes:
				print("    * %s" % attr.get_script().get_global_name())
		if obj.has_method("get") and obj.get("movement"):
			print("  - Movement: %s" % obj.movement.get_script().get_global_name())
	
	planning_start.connect(obj._on_planning_start)
	movement_start.connect(obj._on_movement_start)
	interact_start.connect(obj._on_interaction_start)
	
	# Connect object's completion signal to controller
	if obj.has_signal("action_completed"):
		obj.action_completed.connect(on_object_completed.bind(obj))

func deregister(obj) -> void:
	object_registry.deregister(obj)
	
	# Remove from grid
	if obj.has_method("get_grid_position"):
		grid.remove_object(obj, obj.get_grid_position())
	
	# Disconnect signals
	if planning_start.is_connected(obj._on_planning_start):
		planning_start.disconnect(obj._on_planning_start)
	if movement_start.is_connected(obj._on_movement_start):
		movement_start.disconnect(obj._on_movement_start)
	if interact_start.is_connected(obj._on_interaction_start):
		interact_start.disconnect(obj._on_interaction_start)
	if obj.has_signal("action_completed") and obj.action_completed.is_connected(on_object_completed):
		obj.action_completed.disconnect(on_object_completed)
