extends Node

@export var plant_tiles : TileMapLayer
@export var floor_tiles : TileMapLayer
@export var plant_details_ui : Control
@onready var game_manager = get_tree().get_first_node_in_group("game_manager")

@export var inventory : Control


#used for player due to inventory management
func player_place_plant(plant_id, pos):
	if (!inventory.has_plant(plant_id)): return
	if (place_plant(plant_id, plant_tiles.local_to_map(pos))):
		inventory.remove_plant(plant_id, 1)

func player_compost_plant(pos):
	var tile_pos = plant_tiles.local_to_map(pos)

	if (tile_has_plant(tile_pos)):
		var plant = get_plant_from_pos(tile_pos)
		if (!plant.has_mutations): return
		var result = plant.mutate(true)
		if (!result): return
		Global.current_item = ""
		Global.current_item_icon = null
		

func player_remove_plant(pos):
	var tile_pos = plant_tiles.local_to_map(pos)

	if (tile_has_plant(tile_pos)):
		var plant = get_plant_from_pos(tile_pos)
		plant.on_shoveled()

		inventory.obtain_plant(plant.id, 1)
		plant_tiles.set_cell(tile_pos, -1)


func place_plant(plant_id, plant_cell_pos):
	if (!floor_tiles.get_cell_tile_data(plant_cell_pos).get_custom_data("plantable")): return
	if (tile_has_plant(plant_cell_pos)): return

	#Atlas coords is always zero due to scene collection tile map
	#Alternative tile is used for id, starting at 1
	plant_tiles.set_cell(plant_cell_pos, 1, Vector2.ZERO, plant_id)
	return true


func tile_has_plant(cell_pos):
	return plant_tiles.get_cell_source_id(cell_pos) != -1

func tile_has_adjacent_plant(plant_id, cell_pos):
	for cell in plant_tiles.get_surrounding_cells(cell_pos):
		if tile_has_plant(cell): return true
	return false


func get_plant_from_pos(cell_pos):
	for child in plant_tiles.get_children():
		if (cell_pos == plant_tiles.local_to_map(child.position)):
			return child
	
	return false


func manage_plant_details():
	var plant = get_plant_from_pos(
		plant_tiles.local_to_map(game_manager.player.global_position)
	)
	#if there IS a plant or inventory has plant
	if (plant):
		plant_details_ui.visible = true
		update_plant_details(plant)
		return

	if (game_manager.player.interact_area.has_overlapping_areas()):
		var collided = game_manager.player.interact_area.get_overlapping_areas()
		var obj = collided[0].get_parent()

		if (obj.get_script().get_global_name() != "InteractableItem"): return
		
		var description
		if (obj.price != 0):
			description = obj.description + "\n \n Current price: " + str(obj.price) + "\n Price scaling: " + str(obj.price_scaling)
		else: description = obj.description

		plant_details_ui.visible = true
		plant_details_ui.update_plant(obj.display_name, description, obj.icon)
		plant_details_ui.current_details.visible = false
		return

	plant_details_ui.visible = false
	plant_details_ui.current_details.visible = true


func update_plant_details(plant):
	plant_details_ui.update_plant(plant.display_name, plant.desc, plant.icon_texture)
	update_plant_current(plant.final_earn_rate, plant.final_value)


func update_plant_current(rate, earn_amount):
	#for stuff to show current plant rate / earning with modifiers
	plant_details_ui.ui_current_rate.text = "Ticks / s: " + "%.2f" % (1 / rate)
	plant_details_ui.ui_current_value.text = "$ / tick: " + str(earn_amount)
