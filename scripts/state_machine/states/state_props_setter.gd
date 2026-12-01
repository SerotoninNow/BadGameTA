## a state that automatically sets properties on a target node when entering or exiting.  
## properties can be set directly on a specified node or through a parameter key in the statemachine.
class_name StatePropsSetter
extends State

@export_category("Set Properties")

## the node on which properties will be set.  
## if assigned, this takes priority over `state_machine_key`.
@export var node: Node:
	set(value):
		node = value

## the key to retrieve a target node from the statemachine's parameters.  
@export var state_machine_key: String:
	set(value):
		state_machine_key = value

## properties to set on the target node when entering the state.  
## the dictionary keys represent property names, and the values are the values to assign.
@export var on_enter: Dictionary[String, Variant]

## properties to set on the target node when exiting the state.  
## the dictionary keys represent property names, and the values are the values to assign.
@export var on_exit: Dictionary[String, Variant]

func enter():
	var set_props_on = _get_node()
	if not set_props_on:
		return
	for prop in on_enter:
		set_props_on.set.call_deferred(prop, on_enter[prop])
	complete()

func exit():
	var set_props_on = _get_node()
	if not set_props_on:
		return
	for prop in on_exit:
		set_props_on.set.call_deferred(prop, on_exit[prop])

## retrieves the node to apply property changes to.  
## returns `node` if set, otherwise attempts to find it using `state_machine_key` in the statemachine.  
func _get_node():
	var set_props_on = null
	if node:
		set_props_on = node
	elif state_machine.params.has(state_machine_key):
		set_props_on = state_machine.params[state_machine_key]
	else:
		push_warning("Node '%s' not found in %s" % [state_machine_key, get_path()])
	return set_props_on
