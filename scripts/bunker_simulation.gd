extends RefCounted

# Isolated bunker economy and survival simulation. Mutates the supplied state
# dictionaries and returns survivor/game-state changes to the scene controller.
static func advance(bunker: Dictionary, systems: Dictionary, delta: float, health: int, rng: RandomNumberGenerator) -> Dictionary:
	var message := ""
	var game_over := false
	var power_system: Dictionary = systems["power"]
	var water_system: Dictionary = systems["water"]
	var air_system: Dictionary = systems["air"]
	var sanitation_system: Dictionary = systems["sanitation"]
	var storage_system: Dictionary = systems["storage"]
	var solar_output := 0.0 if bool(power_system.get("failed",false)) else 0.002 * (float(power_system["condition"])/100.0) * (1.0+0.25*(int(power_system["level"])-1))
	bunker["power"] = clampf(float(bunker["power"])+delta*solar_output-delta*0.0015,0.0,100.0)
	var storage_efficiency := maxf(0.1,float(storage_system["condition"])/100.0)*(1.0+0.2*(int(storage_system["level"])-1))
	if bool(storage_system.get("failed",false)): storage_efficiency = 0.1
	bunker["food"] = maxf(0.0,float(bunker["food"])-delta*0.003/storage_efficiency)
	var water_efficiency := maxf(0.1,float(water_system["condition"])/100.0)*(1.0+0.2*(int(water_system["level"])-1))
	if bool(water_system.get("failed",false)): water_efficiency = 0.1
	bunker["water"] = maxf(0.0,float(bunker["water"])-delta*0.004/water_efficiency+delta*0.0015*water_efficiency)
	var air_efficiency := maxf(0.1,float(air_system["condition"])/100.0)*(1.0+0.2*(int(air_system["level"])-1))
	var air_loss := 0.025 if bool(air_system.get("failed",false)) else (0.001/air_efficiency if float(bunker["power"]) > 0.0 else 0.018)
	bunker["air"] = maxf(0.0,float(bunker["air"])-delta*air_loss)
	var sanitation_efficiency := maxf(0.1,float(sanitation_system["condition"])/100.0)*(1.0+0.2*(int(sanitation_system["level"])-1))
	if bool(sanitation_system.get("failed",false)): sanitation_efficiency = 0.1
	bunker["sanitation"] = maxf(0.0,float(bunker["sanitation"])-delta*0.002/sanitation_efficiency)
	if float(bunker["power"]) <= 0.0:
		bunker["temperature"] = maxf(5.0,float(bunker["temperature"])-delta*0.01)
	else:
		bunker["temperature"] = move_toward(float(bunker["temperature"]),19.0,delta*0.003)
	if bool(sanitation_system.get("failed",false)) or float(sanitation_system["condition"]) < 40.0 or float(bunker["sanitation"]) <= 10.0:
		bunker["integrity"] = maxf(0.0,float(bunker["integrity"])-delta*0.008)
	if float(bunker["food"]) <= 0.0 or float(bunker["water"]) <= 0.0 or float(bunker["air"]) <= 10.0 or float(bunker["temperature"]) < 8.0:
		bunker["integrity"] = maxf(0.0,float(bunker["integrity"])-delta*0.025)
	var survival_stress := 0.0
	if float(bunker["food"]) <= 0.0: survival_stress += 0.012
	if float(bunker["water"]) <= 0.0: survival_stress += 0.025
	if float(bunker["air"]) <= 10.0: survival_stress += 0.018
	if float(bunker["temperature"]) < 8.0: survival_stress += 0.012
	if survival_stress > 0.0 and health > 0:
		var accumulated_damage := maxf(0.0,float(bunker.get("survival_damage",0.0)))+delta*survival_stress
		var whole_damage := int(floor(accumulated_damage))
		bunker["survival_damage"] = accumulated_damage-float(whole_damage)
		if whole_damage > 0:
			health = maxi(0,health-whole_damage)
		if health <= 0:
			game_over = true
			message = "A tulero korulmenyek miatt a tulelo eletveszelybe kerult."
	for key in systems.keys():
		var system: Dictionary = systems[key]
		var wear := delta*0.0007
		if key == "power" and float(bunker["power"]) <= 10.0: wear *= 1.5
		system["condition"] = maxf(0.0,float(system["condition"])-wear)
		if float(system["condition"]) <= 20.0 and not bool(system.get("failed",false)) and rng.randf() < delta*0.00005:
			system["failed"] = true
			message = str(system["name"])+" meghibasodott! A rendszer teljesitmenye csokkent, javitas szukseges."
		systems[key] = system
	return {"health":health,"game_over":game_over,"message":message}
