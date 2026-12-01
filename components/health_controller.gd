@icon("res://icons/HealthController.svg")
extends Node2D
## controls the hp of an entity or any object, draw an health bar and decide what to do when hp reach 0.
class_name HealthController

@export_group("Health")
@export var max_hp := 20 ## if an health_bar is set, this is the value that corresponds to the health_bar completely full.
@export var recovery_time := 1.0 ## the waiting time before changing the hp again.
@export var immortal := false ## avoids reducing hp.
@export var health_bar: PackedScene ## a packedscene that displays the hp.
@export_group("States")
@export var on_hp_increase: State ## state to enable when hp increase.
@export var on_hp_decrease: State ## state to enable when hp decrease.
@export var on_hp_0: State ## state to enable when hp reach 0.

var hp_bar: HpBar ## the health_bar instance.

@onready var hp := max_hp:
	set(new_hp):
		hp = new_hp
		hp_changed.emit(hp)

signal hp_changed(value) ## emitted when hp change.

func _ready():
	_init_health_bar()

func _init_health_bar():
	if health_bar and Const.HAZARDS_ENABLED:
		hp_bar = health_bar.instantiate()
		hp_bar.init_hud(self)
		add_child(hp_bar)

func change_hp(value, from = ""):
	if value < 0 and not Const.HAZARDS_ENABLED:
		return
	var new_hp = hp + value
	if immortal and new_hp < hp:
		return
	recover()
	if new_hp < 0:
		new_hp = 0
	elif new_hp > max_hp:
		new_hp = max_hp
	if new_hp < hp: # damaged
		print_rich("%s [color=red]damaged[/color] by %s! HP: %s" % [owner.name, from, new_hp])
		if on_hp_decrease:
			on_hp_decrease.enable()
	elif new_hp > hp: # recovered
		print_rich("%s [color=green]recovered[/color] by %s! HP: %s" % [owner.name, from, new_hp])
		if on_hp_increase:
			on_hp_increase.enable()
	hp = new_hp
	if hp == 0 and on_hp_0:
		on_hp_0.enable()

func recover():
	immortal = true
	await get_tree().create_timer(recovery_time).timeout
	immortal = false
