extends Node

@export var player_money : float = 0
@export var current_item : String
@export var current_item_icon : Texture2D

func reset_game(root):
	player_money = 0
	root.reload_current_scene()
