@icon("../icons/StateDialogue.svg")
extends State
##starts a dialogue from dialoguemanager.
class_name StateDialogue

@export var dialogue: DialogueResource ## the dialogue of reference.
@export var title = "" ## the title of the dialogue in the dialogue resource.
@export var pause := true ## pause the game when dialogue is on screen.

func enter():
	if dialogue:
		get_tree().paused = pause
		DialogueManager.show_dialogue_balloon(dialogue, title)
		await DialogueManager.dialogue_ended
		get_tree().paused = false
		complete()
