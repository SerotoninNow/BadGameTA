extends Node

var start_screen: NodePath = "res://scenes/menus/start_screen.tscn"

func _ready():
	if not OS.is_debug_build():
		set_process_unhandled_key_input(false)
		print("DEBUGGER DISABLED.")
		return

func _unhandled_key_input(event: InputEvent):
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_F1:
				DataManager.save_game()
			KEY_F2:
				var current_level = Globals.get_current_level()
				SceneManager.swap_scenes(start_screen, get_tree().root, current_level, Const.TRANSITION.FADE_TO_BLACK)
			KEY_CTRL:
				_set_player_ghost()
			KEY_TAB:
				_toggle_screen_view()
			KEY_0:
				_reset_player_velocity()
			KEY_3:
				_restore_player_health()

## disables/enables players collisionshape2d, allowing them to pass through anything.
func _set_player_ghost():
	for player in Globals.get_players():
		var coll: CollisionShape2D = player.get_node_or_null("CollisionShape2D")
		if coll:
			coll.disabled = !coll.disabled

func _toggle_screen_view():
	for player: PlayerEntity in Globals.get_players():
		player.visible = !player.visible
		if player.health_controller.hp_bar:
			player.health_controller.hp_bar.visible = player.visible

## fully restore players health.
func _restore_player_health():
	for player: PlayerEntity in Globals.get_players():
		player.health_controller.change_hp(player.health_controller.max_hp - player.health_controller.hp)

## set players velocity to zero.
func _reset_player_velocity():
	for player in Globals.get_players():
		player.velocity = Vector2.ZERO
