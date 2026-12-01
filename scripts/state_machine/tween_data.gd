class_name TweenData
extends Resource

@export var curve: Curve = null ## the curve to use.
@export var duration := 1.0 ## the duration of the tween.
@export var delay := 0.0 ## the delay before starting the tween.
@export var property := "" ## the property to animate.
@export var start_value := "" ## the start value of the property. if not set, the current value of the property will be used.
@export var end_value := "" ## the end value of the property.
@export var reset_value_at_end := true ## if true, the property will be reset to its initial value at the end of the tween.
@export var disabled := false ## if true, the tween will not be applied.

var init_value
var target_value
