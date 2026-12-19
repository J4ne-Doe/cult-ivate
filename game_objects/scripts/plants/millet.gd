extends AbstractPlant

var millet_amt = 0

func on_tick():
	#override this
	var amt = 0

	for plant in plant_manager.plant_tiles.get_children():
		#millets id is 1
		if (plant.id == 1) and (plant.cur_stage == plant.stages):
			amt += 1
	
	millet_amt = amt

	#more earnings per plant, but slower per plant
	final_value = base_value + (millet_amt - 1) * 0.2
	earn_rate_multiplier = 1 + calculate_debuff()
	update_earn_rate((earn_rate + (millet_amt - 1) * 0.2) * earn_rate_multiplier)

	Global.player_money += final_value
	earn_popup.text = "$" + str(final_value)
