extends Attribute
class_name FlammableAttribute

@export var combustible: bool = false
@export var spread_fire: bool = true

var is_on_fire: bool = false

func interact(source, target) -> void:
	# If source is on fire and target is flammable
	if source.has_method("is_burning") and source.is_burning():
		if target.has_method("ignite"):
			target.ignite()
			print("%s caught fire from %s" % [target.name, source.name])
	
	# If this object is on fire, it might trigger other effects
	if is_on_fire and spread_fire:
		if target.has_method("ignite"):
			target.ignite()

func ignite() -> void:
	is_on_fire = true

func extinguish() -> void:
	is_on_fire = false
