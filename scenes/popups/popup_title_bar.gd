@tool
extends PanelContainer
## the top of a pop-up: a raised grey frame with a navy title bar. stretches to any width.

@export var title := "Pop-up": ## the text in the bar. it's cut with "..." if it doesn't fit.
	set(value):
		title = value
		if is_node_ready():
			$Label.text = value

func _ready() -> void:
	$Label.text = title
