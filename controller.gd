extends Node
enum State {Idle, Stepping, Moving, Interacting}

class ObjectRegistry:
	var objects = []
	var adventurers = []
	var non_adventurers = []
		
	func register(item, list) -> void:
		if item not in list:
			list.append(item)
			objects.append(item)

	func deregister(item, list) -> void:
		if item in list:
			list.erase(item)
			objects.erase(item)
			
	func register_adventurer(adventurer) -> void:
		register(adventurer, adventurers)

	func register_non_adventurer(non_adventurer) -> void:
		register(non_adventurer, non_adventurers)
		
	func deregister_adventurer(adventurer) -> void:
		deregister(adventurer, adventurers)

	func deregister_non_adventurer(non_adventurer) -> void:
		deregister(non_adventurer, non_adventurers)

var state
var objectRegistry

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	state=State.Idle
	objectRegistry = ObjectRegistry
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
