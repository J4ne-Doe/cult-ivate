extends NinePatchRect

@export var current_plant : PackedScene
@export var amount : int
@export var is_item_slot = false

@onready var label = $Label 

func add_plant(plant : PackedScene, amt : int):
	current_plant = plant
	amount += amt

	var ins = plant.instantiate()

	$Sprite2D.texture = ins.icon_texture
	label.text = "x" + str(amount)

func rmv_plant(amt : int):
	if (amount < amt) : return
	amount -= amt

	if (amount == 0):
		current_plant = null
		$Sprite2D.texture = null
		label.text = ""
	else:
		label.text = "x" + str(amount)


func process_item_inventory():
	if (!is_item_slot): return
	$Sprite2D.texture = Global.current_item_icon

func _physics_process(_delta):
	process_item_inventory()
