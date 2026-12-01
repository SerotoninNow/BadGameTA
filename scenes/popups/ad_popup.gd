extends CanvasLayer
## shows fake ads when popuptrigger is triggered. the game is paused until they're all closed.
## available everywhere as adpopup, to show one at any time: [code]adpopup.open()[/code]

signal closed ## emitted when the last ad is closed.

const AD_WINDOW := preload("res://scenes/popups/ad_window.tscn")
const MAX_ADS := 5 ## how many ads can be open at once.

## the ads to choose from: image, title of the window, and how much the image is enlarged.
const ADS := [
	[preload("res://ui/ads/wide/delish_burger.png"), "HUNGRY? Of course you are!", 2],
	[preload("res://ui/ads/wide/dug_energy.png"), "Grandma drinks DUG. Do you?", 2],
	[preload("res://ui/ads/wide/elite_card.png"), "You are pre-approved!!!", 2],
	[preload("res://ui/ads/wide/get_tested.png"), "Important Message", 2],
	[preload("res://ui/ads/wide/health_pills.png"), "Doctors hate this pie", 2],
	[preload("res://ui/ads/wide/hypno.png"), "Look closer...", 2],
	[preload("res://ui/ads/wide/pizza_time.png"), "Why bake? Order a pizza!", 2],
	[preload("res://ui/ads/wide/pok_wok.png"), "Hot noodles in your area", 2],
	[preload("res://ui/ads/wide/smile.png"), "Smile! You've won!", 2],
	[preload("res://ui/ads/wide/sport.png"), "Too much pie?", 2],
	[preload("res://ui/ads/wide/stronger_and_better.png"), "Upgrade your arms today", 2],
	[preload("res://ui/ads/wide/the_future.png"), "Your oven is out of date", 2],
	[preload("res://ui/ads/square/delish_burger.png"), "HUNGRY? Of course you are!", 3],
	[preload("res://ui/ads/square/dug_energy.png"), "Grandma drinks DUG. Do you?", 3],
	[preload("res://ui/ads/square/elite_card.png"), "You are pre-approved!!!", 3],
	[preload("res://ui/ads/square/get_tested.png"), "Important Message", 3],
	[preload("res://ui/ads/square/health_pills.png"), "Doctors hate this pie", 3],
	[preload("res://ui/ads/square/hypno.png"), "Look closer...", 3],
	[preload("res://ui/ads/square/pizza_time.png"), "Why bake? Order a pizza!", 3],
	[preload("res://ui/ads/square/pok_wok.png"), "Hot noodles in your area", 3],
	[preload("res://ui/ads/square/smile.png"), "Smile! You've won!", 3],
	[preload("res://ui/ads/square/sport.png"), "Too much pie?", 3],
	[preload("res://ui/ads/square/stronger_and_better.png"), "Upgrade your arms today", 3],
	[preload("res://ui/ads/square/the_future.png"), "Your oven is out of date", 3],
	[preload("res://ui/ads/square/wins_gym.png"), "Win at winning!", 3],
]

var _was_paused := false
var _last_ad := -1
var _open_ads := 0

func _ready() -> void:
	hide()
	PopupTrigger.triggered.connect(func(_button): open())

func open() -> void:
	if _open_ads == 0:
		_was_paused = get_tree().paused
		get_tree().paused = true
		_add_ad()
		show()

func _add_ad() -> void:
	if _open_ads >= MAX_ADS:
		return
	_open_ads += 1
	var ad_window := AD_WINDOW.instantiate()
	ad_window.missed.connect(_add_ad) # clicking next to the x opens one more ad on top.
	ad_window.closed.connect(_on_ad_closed)
	add_child(ad_window)
	ad_window.show_ad.callv(_pick_ad())

func _on_ad_closed() -> void:
	_open_ads -= 1
	if _open_ads == 0:
		hide()
		get_tree().paused = _was_paused or ConfirmBox.visible
		closed.emit()

## keyboard and gamepad can't reach what's behind.
func _input(event: InputEvent) -> void:
	if visible and not event is InputEventMouse:
		get_viewport().set_input_as_handled()

## picks a random ad, never the same twice in a row.
func _pick_ad() -> Array:
	var i := randi() % ADS.size()
	if i == _last_ad:
		i = (i + 1 + randi() % (ADS.size() - 1)) % ADS.size()
	_last_ad = i
	return ADS[i]
