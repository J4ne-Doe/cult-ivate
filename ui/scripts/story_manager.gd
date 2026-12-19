extends Node

@export var dialogues : Dictionary[String, DialogueChunk] = {}
@export var dialogue_ui : Control
@export var oko : CharacterBody2D
@onready var game_manager = get_tree().get_first_node_in_group("game_manager")
@export var camera : Node2D
@export var player : CharacterBody2D

@export var game_timer_ui : Control

var current_dialogue : DialogueChunk
var dialogue_progress

var current_ante : int = 0

func _ready():
	game_timer_ui.timer.timeout.connect(on_game_timer_timeout)


func start_dialogue(dialogue_name):
	oko.modulate = Color(1, 1, 1, 1)
	current_dialogue = dialogues[dialogue_name]
	dialogue_progress = 0
	dialogue_ui.visible = true

	var cur_string = current_dialogue.dialogue_lines[0]
	dialogue_ui.set_dialogue(cur_string.line, cur_string.character, cur_string.portrait)
	game_manager.state = game_manager.states.DIALOGUE


func _input(event):
	if (!game_manager.state == game_manager.states.DIALOGUE): return
	if (event.is_action_pressed("Interact")):
		if (Input.is_action_pressed("Shift")):
			finish_dialogue()

		if (dialogue_ui.tween and dialogue_ui.tween.is_running()):
			dialogue_ui.tween.kill()
			dialogue_ui.text_box.visible_ratio = 1
		elif (dialogue_progress < current_dialogue.dialogue_lines.size() - 1):
			next_dialogue()
		else:
			finish_dialogue()


func next_dialogue():
	dialogue_progress += 1
	var cur_string = current_dialogue.dialogue_lines[dialogue_progress]
	dialogue_ui.set_dialogue(cur_string.line, cur_string.character, cur_string.portrait)
	on_dialogue_next(dialogue_progress, dialogues.find_key(current_dialogue))


func finish_dialogue():
	oko.modulate = Color(1, 1, 1, 0)
	dialogue_ui.visible = false
	game_manager.inventory_ui.visible = true
	game_manager.state = game_manager.states.GAME
	player.is_forced_moving = false
	
	manage_story_events(dialogues.find_key(current_dialogue))


func on_dialogue_next(index, dialogue_name):
	#Oko taking piece of ur leg kekw
	if (dialogue_name == "first_passing"):
		if (index == 9): player.force_move(Vector2(240, 130))
		if (index == 10): camera.shake(10, 15, 0.95)
		if (index == 17): unlock_secondary_garden()


func manage_story_events(dialogue_name : String):
	#Main processing for lore / set game
	#I should learn how to read from json but like who even wants to do that anyways
	#hastag piratesoftwaremaxxing
	if (dialogue_name == "introduction"):
		#MMMPHHHHGHHH im so HARD CODING my plants rn (haha get it cuz its hardcoded)
		#2 millets from oko
		game_manager.inventory_ui.obtain_plant(1, 2)
		game_timer_ui.start_timer(180)
		current_ante = 0
		
	if (dialogue_name == "first_checkup"):
		if (Global.player_money < game_manager.quotas[current_ante]): start_dialogue("death")
		else: start_dialogue("first_passing")
	
	if (dialogue_name == "death"):
		Global.reset_game(get_tree())
	
	if (dialogue_name == "first_passing"):
		game_timer_ui.start_timer(240)
		current_ante = 1
		player.spd *= 0.75


func on_game_timer_timeout():
	game_timer_ui.visible = false

	if (current_ante == 0):
		start_dialogue("first_checkup")
	if (current_ante == 1):
		start_dialogue("first_checkup")

func unlock_secondary_garden():
	game_manager.plant_manager.floor_tiles.set_pattern(
		Vector2i(14, 8),
		game_manager.plant_manager.floor_tiles.tile_set.get_pattern(0)
	)
