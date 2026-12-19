extends Node
@export var inventory_ui : Control
@export var plant_details_ui : Control

@export var player : CharacterBody2D
@export var compost : Node2D
@export var dialogue_manager : Node
@export var plant_manager : Node
@export var story_manager : Node

@export var quotas : Array[int]

var state = states.GAME

@onready var tile_source = plant_manager.plant_tiles.tile_set.get_source(1)

enum states {GAME = 0, CUTSCENE = 1, DIALOGUE = 2, DIALOGUE_TYPING = 3}


func _physics_process(_delta):
	manage_inventory()

	if (state != states.GAME):
		plant_details_ui.visible = false
		return

	plant_manager.manage_plant_details()


	if (Input.is_action_just_pressed("One")): player.inventory.obtain_plant(1, 1)
	if (Input.is_action_just_pressed("Two")): player.inventory.obtain_plant(2, 1)
	if (Input.is_action_just_pressed("Three")): story_manager.start_dialogue("first_passing")
	if (Input.is_action_just_pressed("Four")): Global.player_money = 300 

func manage_inventory():
	if (state != states.GAME):
		inventory_ui.visible = false
		return

	if Input.is_action_pressed("Shift"):
		inventory_ui.selected_space_id = -1
		return
	if Input.is_action_just_released("Shift"):
		inventory_ui.selected_space_id = 0

	if Input.is_action_just_pressed("UILeft"):
			inventory_ui.selected_space_id = max(inventory_ui.selected_space_id - 1, 0)
	if Input.is_action_just_pressed("UIRight"):
			inventory_ui.selected_space_id = min(inventory_ui.selected_space_id + 1, 3)
