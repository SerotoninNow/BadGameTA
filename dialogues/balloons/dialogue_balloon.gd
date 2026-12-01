extends DialogueManagerExampleBalloon
## an extension of the basic dialogue balloon for use with dialogue manager.

## the container for the name label.
@onready var name_container: Panel = $Balloon/NameContainer

## apply any changes to the balloon given a new [dialogueline].
func apply_dialogue_line() -> void:
	super.apply_dialogue_line()
	name_container.visible = not dialogue_line.character.is_empty()
