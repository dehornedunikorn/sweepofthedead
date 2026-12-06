extends RefCounted

# Human-readable live operating figures for each bunker subsystem.
# Rates are per in-game minute and mirror the bunker simulation coefficients.
static func operational_summary(key: String, bunker: Dictionary, system: Dictionary) -> String:
	var condition := clampf(float(system.get("condition",100.0))/100.0,0.0,1.0)
	var level_multiplier := 1.0+0.2*(int(system.get("level",1))-1)
	var failed := bool(system.get("failed",false))
	match key:
		"storage":
			var efficiency := condition*level_multiplier
			if failed: efficiency = 0.1
			return "Elelemfogyas: %.2f / perc" % [0.003/maxf(0.1,efficiency)*60.0]
		"water":
			var efficiency := maxf(0.1,condition)*level_multiplier
			if failed: efficiency = 0.1
			var net_rate := (-0.004/maxf(0.1,efficiency)+0.0015*efficiency)*60.0
			return "Vizmerleg: "+("+" if net_rate >= 0.0 else "")+str(snappedf(net_rate,0.01))+" / perc"
		"power":
			var production := 0.0 if failed else 0.002*condition*(1.0+0.25*(int(system.get("level",1))-1))
			var net_power := (production-0.0015)*60.0
			return "Energiaegyenleg: "+("+" if net_power >= 0.0 else "")+str(snappedf(net_power,0.01))+" / perc"
		"air":
			var efficiency := condition*level_multiplier
			var loss := 0.025 if failed else (0.001/maxf(0.1,efficiency) if float(bunker.get("power",0.0)) > 0.0 else 0.018)
			return "Levegovesztes: %.2f / perc" % [loss*60.0]
		"sanitation":
			var efficiency := condition*level_multiplier
			if failed: efficiency = 0.1
			return "Szaniter terheles: %.2f / perc" % [0.002/maxf(0.1,efficiency)*60.0]
	return "Nincs uzemeltetesi adat."


static func condition_state(system: Dictionary) -> String:
	if bool(system.get("failed",false)): return "MEGHIBASODOTT"
	var condition := float(system.get("condition",100.0))
	if condition <= 25.0: return "KRITIKUS KARBANTARTAS"
	if condition <= 55.0: return "KARBANTARTAS ESEDEKES"
	return "UZEMKEPES"
