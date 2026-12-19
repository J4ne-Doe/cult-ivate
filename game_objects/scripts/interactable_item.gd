extends StaticBody2D
class_name InteractableItem

@export var price = 0 #Zero = free
@export var price_scaling = 0
@export var display_name = "Shovel"
@export_multiline var description = "AAAAA"
@export var icon : Texture2D
@export var sprite : Texture2D

@onready var collision = $Area2D
@onready var game_manager = get_tree().get_first_node_in_group("game_manager")

func _ready():
	$Sprite2D.texture = sprite

func _physics_process(_delta):
	
	
	if (collision.has_overlapping_areas()):
		$Sprite2D.frame = 1

		#buy
		if (Input.is_action_just_pressed("Interact")):
			if (price > 0 and Global.player_money < price): return
			Global.current_item = display_name
			Global.current_item_icon = icon
			Global.player_money -= price
			price += price_scaling
	else:
		$Sprite2D.frame = 0
