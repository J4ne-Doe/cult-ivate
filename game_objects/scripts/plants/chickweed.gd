extends AbstractPlant

var weed_amt = 0

func on_tick():
	#override this
	var amt = 0
	for plant in plant_manager.plant_tiles.get_children():
		#crabweed id is 1
		if (plant.id == 2) and (plant.cur_stage == plant.stages):
			amt += 1
	
	weed_amt = amt
	final_value = base_value + max((weed_amt - 1) * 0.1, 0.2)
	update_earn_rate(earn_rate * earn_rate_multiplier)

	Global.player_money += final_value
	earn_popup.text = "$" + str(final_value)
