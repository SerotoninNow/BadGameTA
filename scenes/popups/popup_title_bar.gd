@tool
extends PanelContainer
## The top of a pop-up: a raised grey frame with a navy title bar. Stretches to any width.

@export var title := "Pop-up": ## The text in the bar. It's cut with "..." if it doesn't fit.
	set(value):
		title = value
		if is_node_ready():
			$Label.text = value

func _ready() -> void:
	$Label.text = title
