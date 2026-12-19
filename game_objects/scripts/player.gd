extends CharacterBody2D


@export var spd = 120
@export var plant_manager : Node
@export var inventory : Control
@export var display_name = "Jane"
@onready var game_manager = get_tree().get_first_node_in_group("game_manager")
@export var story_manager : Node

@onready var interact_area = $InteractArea

var is_forced_moving = false
var force_moving_goal = Vector2.ZERO

func _ready():
	$AnimationPlayer.play("bobbing")


func _physics_process(_delta):
	
	if (is_forced_moving):
		global_position = global_position.lerp(force_moving_goal, spd / 100 * _delta)
		$Sprite.play("walking_up")
		return

	var input_direction = Input.get_vector("Left", "Right", "Up", "Down")
	velocity = input_direction * spd 
	manage_animation(input_direction)
	if (game_manager.state == game_manager.states.DIALOGUE): return
	move_and_slide()

	if (Input.is_action_just_pressed("Interact")):
		#Hardcoded item slot
		if (inventory.selected_space_id == -1):
			if (Global.current_item == "Spade"): plant_manager.player_remove_plant(global_position)
			if (Global.current_item == "Compost"):
				plant_manager.player_compost_plant(global_position)
			return

		var cur_plant = inventory.get_selected_plant_id()
		if (cur_plant):
			plant_manager.player_place_plant(cur_plant, global_position)

func force_move(pos):
	is_forced_moving = true
	force_moving_goal = pos


func manage_animation(direction):
	if (game_manager.state == game_manager.states.DIALOGUE):
		$Sprite.animation = "idle"
		$Sprite.frame = 2
		return

	#YandereDev cosplay moment
	if (direction.y > 0.5):
		$Sprite.play("walking_down")
	elif (direction.y < -0.5):
		$Sprite.play("walking_up")
	elif (direction.x > 0.5):
		$Sprite.play("walking_right")
	elif(direction.x < -0.5):
		$Sprite.play("walking_left")
	else:
		$Sprite.play("idle")
