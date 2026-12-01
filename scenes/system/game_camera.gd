## handle main camera movement and target following.  
class_name GameCamera
extends Camera2D

@export var target_manager: TargetManager

func _ready() -> void:
	_enable_smoothing(false)
	target_manager.target_reached.connect(_init_camera)

func _physics_process(_delta: float) -> void:
	_follow_target()

##internal - when transitioning between levels, the camera will be activated upon completing the transfer.
func _init_camera():
	_enable_smoothing(true)

func _enable_smoothing(value):
	position_smoothing_enabled = value
		
##internal - manages camera tracking of the assigned target.
func _follow_target():
	if target_manager:
		global_position = target_manager.get_target_position()
