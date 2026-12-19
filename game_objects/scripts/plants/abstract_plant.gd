extends Node2D
class_name AbstractPlant

var rng = RandomNumberGenerator.new()

@onready var earn_popup = get_node("Earn")
@onready var sprite = get_node("Sprite2D")
@onready var timer = get_node("Timer")

@export var id = 1 #SET TO TILESET ID 
@export var stages = 3 #Start at zero
@export var growth_rate : float
@export var earn_rate : float
@export var earn_rate_multiplier = 1 #bigger = slower
@export var base_value : float 

@export var weed_debuff_multiplier = 1

@export var display_name : String
@export_multiline var desc : String
@export var icon_texture : Texture2D

@export var has_mutations = false
@export var mutation_chances : PackedFloat32Array #0th is always "no mutation"
@export var mutate_when_next_to : Array[String]
@export var mutation_plant_scene_paths : Array[String]

@onready var plant_manager = get_tree().get_first_node_in_group("plant_manager")
@onready var game_manager = get_tree().get_first_node_in_group("game_manager")

var cur_stage = 0
var mutation_plant_requirements : Array[Node2D]
var mutation_plant_instances : Array[Node2D]
var final_earn_rate = 0
var final_value = 0.5

func _ready():
	initialization()
	growth_tick()

func _physics_process(_delta):
	passive_effects()
	if (plant_manager.plant_tiles.local_to_map(game_manager.player.global_position) == plant_manager.plant_tiles.local_to_map(global_position)):
		sprite.frame_coords.y = 1
	else:
		sprite.frame_coords.y = 0


func initialization():
	final_earn_rate = earn_rate * earn_rate_multiplier
	final_value = base_value
	earn_popup.text = "$" + str(base_value)
	earn_popup.modulate = Color(1, 1, 1, 0)
	sprite.frame = 0

	animation_sway()

	if has_mutations:
		for i in range(mutation_plant_scene_paths.size()):
			mutation_plant_instances.append(load(mutation_plant_scene_paths[i]).instantiate())
		for i in range(mutate_when_next_to.size()):
			mutation_plant_requirements.append(load(mutate_when_next_to[i]).instantiate())


func growth_tick():
	if (game_manager.state == game_manager.states.DIALOGUE):
		return

	timer.wait_time = growth_rate
	timer.start()
	await timer.timeout	
	if (cur_stage >= stages):
		tick()
		on_grown()
	else:
		cur_stage += 1
		growth_tick()
	sprite.frame_coords.x = cur_stage


func tick():
	var mutated = false

	timer.wait_time = final_earn_rate
	timer.start()
	await timer.timeout

	if (has_mutations):
		mutate(false)
	animation_earn()
	on_tick()

	tick()

func passive_effects():
	pass

func on_shoveled():
	pass

func on_growth_tick():
	#override this
	pass

func on_grown():
	pass

func on_tick():
	#override this
	Global.player_money += base_value
	pass

func update_earn_rate(value):
	final_earn_rate = value
	timer.wait_time = final_earn_rate
	timer.start()

func calculate_debuff():
	var debuff = 0
	var cells = plant_manager.plant_tiles.get_surrounding_cells(plant_manager.plant_tiles.local_to_map(position))
	for cell in cells:
		var plant = plant_manager.get_plant_from_pos(cell)
		if (!plant): continue
		if (plant.weed_debuff_multiplier != 1):
			debuff += plant.weed_debuff_multiplier
	
	return debuff


func mutate(forced):
	if (!mutation_chances): return false
	if (mutate_when_next_to):
		for plant in mutation_plant_requirements:
			if !plant_manager.tile_has_adjacent_plant(plant.id, plant_manager.plant_tiles.local_to_map(position)):
				return false

	var plant_index = rng.rand_weighted(mutation_chances)
	var cells = plant_manager.plant_tiles.get_surrounding_cells(plant_manager.plant_tiles.local_to_map(position))
	#Really really shitty but it gets the job done
	var selected_cell = cells[rng.randi_range(0, cells.size() - 1)]
	var available_cells = 0
	for cell in cells:
		if (plant_manager.tile_has_plant(cell)): continue
		available_cells += 1
	
	if (available_cells == 0): return false

	while plant_manager.tile_has_plant(selected_cell):
		selected_cell = cells[rng.randi_range(0, cells.size() - 1)]

	#Incredibly evil and fucked up
	if (plant_index == 0 and !forced): return false
	var plant = mutation_plant_instances[plant_index - 1]
	plant_manager.place_plant(plant.id, selected_cell)
	
	return true


func animation_earn():
	var tween = get_tree().create_tween().bind_node(self)
	tween.set_trans(Tween.TRANS_QUART)
	tween.tween_property(sprite, "scale", Vector2(1.1, 0.9), 0.5)
	tween.parallel().tween_property(earn_popup, "modulate", Color(1, 1, 1, 1), 0.5)
	tween.parallel().tween_property(earn_popup, "offset_transform_position", Vector2(0, -10), 0.5)

	tween.tween_property(sprite, "scale", Vector2(1, 1), 0.5).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(earn_popup, "modulate", Color(1, 1, 1, 0), 0.5)
	tween.tween_property(earn_popup, "offset_transform_position", Vector2(0, 0), 0.01)

func animation_sway():
	var tween = get_tree().create_tween().bind_node(self)
	tween.set_loops()
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(sprite, "rotation", deg_to_rad(rng.randf_range(2, 4) * -1), rng.randf_range(2, 2.4))
	tween.tween_property(sprite, "rotation", deg_to_rad(rng.randf_range(2, 4)), rng.randf_range(2, 2.4))

	
