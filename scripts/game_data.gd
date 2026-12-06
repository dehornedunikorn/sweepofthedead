extends RefCounted

# Shared immutable content definitions used by the bunker and expedition screens.
const BUNKER_ROOM_POSITIONS := [Vector2i(4,3),Vector2i(8,3),Vector2i(12,3),Vector2i(5,8),Vector2i(11,8)]
const BUNKER_ROOM_KEYS := ["storage", "water", "power", "sanitation", "air"]

const LOCATIONS := [
	{"name":"Varosi gyogyszertar", "danger":1, "loot":"Gyogyszer", "objective":"medicine", "medicine":3, "scrap":0, "food":0, "water":0},
	{"name":"Barkacsaruhaz", "danger":2, "loot":"Alkatresz", "objective":"scrap", "medicine":0, "scrap":5, "food":0, "water":0},
	{"name":"Elelmiszerbolt", "danger":2, "loot":"Elelem", "objective":"food", "medicine":0, "scrap":0, "food":5, "water":2},
	{"name":"Autoszerelo muhely", "danger":3, "loot":"Alkatresz", "objective":"scrap", "medicine":0, "scrap":7, "food":0, "water":0},
	{"name":"Vizmu telep", "danger":4, "loot":"Viz", "objective":"water", "medicine":0, "scrap":2, "food":0, "water":6},
	{"name":"Benzinkut", "danger":4, "loot":"Vegyes", "objective":"water", "required_kills":2, "medicine":0, "scrap":3, "food":2, "water":1},
	{"name":"Elektronikai bolt", "danger":3, "loot":"Elektronika", "objective":"electronics", "required_kills":1, "medicine":0, "scrap":2, "electronics":4, "food":0, "water":0}
]
