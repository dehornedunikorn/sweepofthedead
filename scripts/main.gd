extends Node2D

# BUNKER SURVIVAL — isometric survival game prototype.
# Original raster sprite atlas is stored in assets/bunker_atlas.png.

const MAP_W := 16
const MAP_H := 12
const TILE_W := 64.0
const TILE_H := 32.0
const SAVE_PATH := "user://bunker_survival_save.json"
const LootGenerator = preload("res://scripts/loot_generator.gd")
const BunkerSimulation = preload("res://scripts/bunker_simulation.gd")
const ZombieAI = preload("res://scripts/zombie_ai.gd")
const GameData = preload("res://scripts/game_data.gd")
const BunkerSystems = preload("res://scripts/bunker_systems.gd")
const CombatRules = preload("res://scripts/combat_rules.gd")
const ART_ATLAS: Texture2D = preload("res://assets/bunker_atlas.png")

enum Tile { FLOOR, WALL, RUBBLE, LOOT, EXIT }
enum Mode { MENU, EXPEDITION, BUNKER, DIRECTORY }

var tiles: Array = []
var player := Vector2i(2, 8)
var zombies: Array[Vector2i] = []
var zombie_hp: Dictionary = {}
var zombie_kind: Dictionary = {}
var mission_loot_count := 0
var mission_target_item := "medicine"
var mission_start_amount := 0
var mission_target_amount := 1
var mission_kills := 0
var mission_kill_target := 0
const MISSION_LOOT_TARGET := 1
var loot: Dictionary = {}
var inventory := {"food": 2, "water": 2, "scrap": 0, "medicine": 0, "electronics": 0, "ammo": 5}
var bunker := {"food": 24.0, "water": 30.0, "sanitation": 92.0, "power": 80.0, "air": 95.0, "temperature": 19.0, "integrity": 100.0, "survival_damage": 0.0}
var mode := Mode.MENU
var ap := 2
var turn_number := 1
var health := 100
var max_health := 100
var survivor_level := 1
var survivor_xp := 0
var survivor_perks := {"scavenger":0,"quiet":0,"medic":0}
var pending_perk_points := 0
var selected_location := 0
var planned_path: Array[Vector2i] = []
var noise_level := 0.0
var is_crouching := false
var message := "Kattints egy szomszedos mezore vagy hasznald a WASD-t."
var camera_offset := Vector2.ZERO
var zoom_level := 1.0
var pointer_down := false
var pointer_start := Vector2.ZERO
var pointer_last := Vector2.ZERO
var moved_pointer := false
var rng := RandomNumberGenerator.new()
var selected_bunker_room := 0
var craft_menu_open := false
var bunker_player := Vector2i(3,8)
var bunker_tiles: Array = []
var bunker_move_path: Array[Vector2i] = []
var bunker_move_timer := 0.0
const BUNKER_ROOM_POSITIONS := GameData.BUNKER_ROOM_POSITIONS
var game_over := false
var bunker_systems := {
	"power": {"name":"Energiarendszer", "condition":82.0, "failed":false, "level":1, "room":"Gepeszet", "description":"Napelemek es akkumulatortelep; az aramellatas alapja."},
	"water": {"name":"Vizkezeles", "condition":76.0, "failed":false, "level":1, "room":"Vizmu", "description":"Szures es ujrahasznositas; a vizkeszlet fogyasat csokkenti."},
	"air": {"name":"Levegoszuro", "condition":88.0, "failed":false, "level":1, "room":"Legtechnika", "description":"Levegotisztitas; aram nelkul gyorsan romlik a levego."},
	"sanitation": {"name":"Szaniter rendszer", "condition":91.0, "failed":false, "level":1, "room":"Lakoter", "description":"Higienia es szennyviz; rossz allapotban a bunker serul."},
	"storage": {"name":"Raktar", "condition":100.0, "failed":false, "level":1, "room":"Raktar", "description":"Elelmiszer tarolasa; jobb allapotban lassabban fogynak a keszletek."}
}
const BUNKER_ROOM_KEYS := GameData.BUNKER_ROOM_KEYS

const LOCATIONS := GameData.LOCATIONS

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rng.randomize()
	camera_offset = Vector2(get_viewport_rect().size.x * 0.5 - 190.0, 105.0)
	_build_map()
	_build_bunker_map()
	queue_redraw()

func _build_map() -> void:
	tiles.clear()
	zombie_hp.clear()
	zombie_kind.clear()
	for y in range(MAP_H):
		var row: Array = []
		for x in range(MAP_W):
			var t := Tile.FLOOR
			if x == 0 or y == 0 or x == MAP_W - 1 or y == MAP_H - 1:
				t = Tile.WALL
			elif (x == 5 and y > 1 and y < 9) or (y == 4 and x > 8 and x < 14):
				t = Tile.WALL
			elif (x == 9 and y == 8) or (x == 10 and y == 8) or (x == 11 and y == 8):
				t = Tile.RUBBLE
			row.append(t)
		tiles.append(row)
	tiles[8][6] = Tile.LOOT
	tiles[2][12] = Tile.LOOT
	tiles[10][13] = Tile.EXIT
	loot = {"6,8":{"scrap":2}, "12,2":{"ammo":3}}
	zombies = [Vector2i(10, 2), Vector2i(12, 9), Vector2i(3, 3)]

func _build_bunker_map() -> void:
	bunker_tiles.clear()
	for y in range(MAP_H):
		var row: Array = []
		for x in range(MAP_W):
			var wall := x < 1 or y < 1 or x >= MAP_W-1 or y >= MAP_H-1
			if x == 7 and y >= 2 and y <= 5 and y != 4: wall = true
			if x == 10 and y >= 2 and y <= 5 and y != 4: wall = true
			if y == 6 and x >= 2 and x <= 13 and x != 5 and x != 8 and x != 11: wall = true
			if x == 8 and y >= 7 and y <= 9 and y != 8: wall = true
			row.append(Tile.WALL if wall else Tile.FLOOR)
		bunker_tiles.append(row)
	bunker_player = Vector2i(3,8)
	bunker_move_path.clear()
	bunker_move_timer = 0.0

func _apply_location_layout(location_index: int) -> void:
	for y in range(MAP_H):
		for x in range(MAP_W):
			if int(tiles[y][x]) == Tile.LOOT:
				tiles[y][x] = Tile.FLOOR
	loot.clear()
	var walls: Array[Vector2i] = []
	var rubble: Array[Vector2i] = []
	match location_index:
		0:
			walls = [Vector2i(8,2),Vector2i(8,3),Vector2i(8,4),Vector2i(10,5),Vector2i(11,5)]
			rubble = [Vector2i(9,7)]
		1:
			walls = [Vector2i(8,2),Vector2i(9,2),Vector2i(10,2),Vector2i(12,4),Vector2i(12,5)]
			rubble = [Vector2i(7,6),Vector2i(8,6)]
		2:
			walls = [Vector2i(8,5),Vector2i(9,5),Vector2i(10,5),Vector2i(11,5)]
			rubble = [Vector2i(7,3),Vector2i(12,8)]
		3:
			walls = [Vector2i(8,3),Vector2i(9,3),Vector2i(10,3),Vector2i(11,3),Vector2i(11,4)]
			rubble = [Vector2i(7,7),Vector2i(8,7)]
		4:
			walls = [Vector2i(8,3),Vector2i(9,3),Vector2i(10,3),Vector2i(11,3),Vector2i(12,3)]
			rubble = [Vector2i(7,6),Vector2i(8,6),Vector2i(9,6)]
		5:
			walls = [Vector2i(8,5),Vector2i(9,5),Vector2i(10,5),Vector2i(11,5),Vector2i(12,5)]
			rubble = [Vector2i(8,7),Vector2i(9,7)]
		6:
			walls = [Vector2i(8,2),Vector2i(8,3),Vector2i(8,4),Vector2i(10,6),Vector2i(11,6)]
			rubble = [Vector2i(9,8),Vector2i(10,8)]
	for cell in walls:
		if _inside(cell) and cell != Vector2i(13,10): tiles[cell.y][cell.x] = Tile.WALL
	for cell in rubble:
		if _inside(cell) and int(tiles[cell.y][cell.x]) == Tile.FLOOR: tiles[cell.y][cell.x] = Tile.RUBBLE

func _location_cache_position(location_index: int) -> Vector2i:
	match location_index:
		0: return Vector2i(3,3)
		1: return Vector2i(8,8)
		2: return Vector2i(6,7)
		3: return Vector2i(12,8)
		4: return Vector2i(12,4)
		5: return Vector2i(8,9)
		6: return Vector2i(10,9)
	return Vector2i(6,8)

func _draw() -> void:
	if game_over:
		_draw_game_over()
		return
	if mode == Mode.MENU:
		_draw_menu()
		return
	if mode == Mode.EXPEDITION:
		_draw_expedition()
	elif mode == Mode.BUNKER:
		_draw_bunker()
	else:
		_draw_directory()
	_draw_hud()
	if pending_perk_points > 0: _draw_perk_menu()

func _draw_game_over() -> void:
	var size := get_viewport_rect().size
	var panel_width := minf(380.0,size.x-24.0)
	var panel := Rect2((size.x-panel_width)*0.5,size.y*0.5-105.0,panel_width,210.0)
	draw_rect(Rect2(Vector2.ZERO,size),Color("#101513"))
	draw_rect(panel,Color("#29332d"))
	draw_rect(panel.grow(-6.0),Color("#b9a982"),false,2.0)
	draw_string(ThemeDB.fallback_font,Vector2(0,size.y*0.5-45),"A MENEDÉK ELVESZETT",HORIZONTAL_ALIGNMENT_CENTER,size.x,clampf(size.x*0.065,22.0,34.0),Color("#d28b72"))
	draw_string(ThemeDB.fallback_font,Vector2(0,size.y*0.5-12),"A túlélő nem élte túl a bunker összeomlását.",HORIZONTAL_ALIGNMENT_CENTER,size.x,clampf(panel_width*0.036,10.0,14.0),Color("#e1d7b8"))
	var button_width := minf(230.0,panel_width-48.0)
	var button := Rect2((size.x-button_width)*0.5,size.y*0.5+28.0,button_width,44.0)
	draw_rect(button,Color("#53664f"))
	draw_rect(button,Color("#d4c49a"),false,2.0)
	draw_string(ThemeDB.fallback_font,Vector2(button.position.x,button.position.y+28),"ÚJ JÁTÉK",HORIZONTAL_ALIGNMENT_CENTER,button.size.x,17,Color.WHITE)

func _perk_menu_rect() -> Rect2:
	var size := get_viewport_rect().size
	var width := minf(420.0,size.x-24.0)
	var height := 238.0
	return Rect2((size.x-width)*0.5,(size.y-height)*0.5,width,height)

func _perk_button_rect(index: int) -> Rect2:
	var panel := _perk_menu_rect()
	return Rect2(panel.position+Vector2(16.0,58.0+float(index)*54.0),Vector2(panel.size.x-32.0,46.0))

func _draw_perk_menu() -> void:
	var size := get_viewport_rect().size
	var panel := _perk_menu_rect()
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.0,0.0,0.0,0.68))
	draw_rect(panel,Color("#d6c9a6"))
	draw_rect(panel.grow(-6.0),Color("#29332d"))
	draw_string(ThemeDB.fallback_font,panel.position+Vector2(18,30),"TULELOI KEPESSEG VALASZTASA",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("#eee5ce"))
	draw_string(ThemeDB.fallback_font,panel.position+Vector2(18,47),"Fennmarado pontok: "+str(pending_perk_points),HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#c4c9b8"))
	var labels := ["GYUJTOGETO  /  +1 ALKATRESZ ZSAKMANYKOR", "CSENDES  /  CSOKKENTI A MOZGAS ES A LOVES ZAJAT", "MENTO  /  +10 ELET A GYOGYITASHOZ"]
	var colors := [Color("#53664f"),Color("#496477"),Color("#665a43")]
	for i in range(3):
		var button := _perk_button_rect(i)
		draw_rect(button,colors[i])
		draw_rect(button,Color("#b9b08f"),false,1.0)
		draw_string(ThemeDB.fallback_font,button.position+Vector2(10,28),labels[i],HORIZONTAL_ALIGNMENT_LEFT,-1,clampf(button.size.x*0.034,9.0,13.0),Color.WHITE)

func _choose_perk(index: int) -> void:
	if pending_perk_points <= 0: return
	match index:
		0:
			survivor_perks["scavenger"] = int(survivor_perks.get("scavenger",0))+1
			message = "Gyujtogeto kepesseg erosodott: extra alkatresz minden megfelelo zsakmanynal."
		1:
			survivor_perks["quiet"] = int(survivor_perks.get("quiet",0))+1
			message = "Csendes kepesseg erosodott: a mozgas es a lovesek kisebb zajt keltenek."
		2:
			survivor_perks["medic"] = int(survivor_perks.get("medic",0))+1
			message = "Mento kepesseg erosodott: az elsosegely hatasosabb."
		_:
			return
	pending_perk_points -= 1
	queue_redraw()

func _draw_menu() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO,size),Color("#17211f"))
	for i in range(7):
		var y := 70+i*78
		draw_line(Vector2(0,y),Vector2(size.x,y+35),Color("#293833"),2.0)
	var icon_size := minf(150.0,size.x*0.28)
	draw_texture_rect_region(ART_ATLAS,Rect2(Vector2(size.x*0.5-icon_size-16,size.y*0.11),Vector2(icon_size,icon_size)),Rect2(0,0,64,64))
	draw_texture_rect_region(ART_ATLAS,Rect2(Vector2(size.x*0.5+16,size.y*0.11),Vector2(icon_size,icon_size)),Rect2(64,0,64,64),Color("#a8b29a"))
	draw_string(ThemeDB.fallback_font,Vector2(0,size.y*0.39),"BUNKER",HORIZONTAL_ALIGNMENT_CENTER,size.x,clampf(size.x*0.12,30.0,48.0),Color("#e2d5b5"))
	draw_string(ThemeDB.fallback_font,Vector2(0,size.y*0.47),"SURVIVAL",HORIZONTAL_ALIGNMENT_CENTER,size.x,clampf(size.x*0.12,30.0,48.0),Color("#a7b49b"))
	draw_string(ThemeDB.fallback_font,Vector2(0,size.y*0.52),"A menedek csak addig menedek, amig mukodik.",HORIZONTAL_ALIGNMENT_CENTER,size.x,clampf(size.x*0.04,11.0,16.0),Color("#c1c6b6"))
	var button_width := minf(300.0,size.x-40.0)
	var button_x := (size.x-button_width)*0.5
	var new_y := size.y*0.61
	var continue_y := size.y*0.75
	draw_rect(Rect2(button_x,new_y,button_width,48),Color("#53664f"))
	draw_rect(Rect2(button_x,new_y,button_width,48),Color("#c7c29c"),false,2.0)
	draw_string(ThemeDB.fallback_font,Vector2(button_x,new_y+31),"UJ JATEK",HORIZONTAL_ALIGNMENT_CENTER,button_width,18,Color.WHITE)
	draw_rect(Rect2(button_x,continue_y,button_width,48),Color("#4c5750"))
	draw_rect(Rect2(button_x,continue_y,button_width,48),Color("#9aa58f"),false,2.0)
	draw_string(ThemeDB.fallback_font,Vector2(button_x,continue_y+31),"FOLYTATAS",HORIZONTAL_ALIGNMENT_CENTER,button_width,18,Color.WHITE)
	draw_string(ThemeDB.fallback_font,Vector2(0,size.y-20),"IZOMETRIKUS TULELOJATEK  |  EGYEDUL A VILAG ELLEN",HORIZONTAL_ALIGNMENT_CENTER,size.x,11,Color("#8d998d"))
	draw_string(ThemeDB.fallback_font,Vector2(0,size.y-4),message,HORIZONTAL_ALIGNMENT_CENTER,size.x,10,Color("#c1b18d"))

func _new_game() -> void:
	game_over = false
	inventory = {"food":2,"water":2,"scrap":0,"medicine":0,"electronics":0,"ammo":5}
	bunker = {"food":24.0,"water":30.0,"sanitation":92.0,"power":80.0,"air":95.0,"temperature":19.0,"integrity":100.0,"survival_damage":0.0}
	bunker_systems = {
		"power":{"name":"Energiarendszer","condition":82.0,"level":1,"room":"Gepeszet","description":"Napelemek es akkumulatortelep; az aramellatas alapja."},
		"water":{"name":"Vizkezeles","condition":76.0,"level":1,"room":"Vizmu","description":"Szures es ujrahasznositas; a vizkeszlet fogyasat csokkenti."},
		"air":{"name":"Levegoszuro","condition":88.0,"level":1,"room":"Legtechnika","description":"Levegotisztitas; aram nelkul gyorsan romlik a levego."},
		"sanitation":{"name":"Szaniter rendszer","condition":91.0,"level":1,"room":"Lakoter","description":"Higienia es szennyviz; rossz allapotban a bunker serul."},
		"storage":{"name":"Raktar","condition":100.0,"level":1,"room":"Raktar","description":"Elelmiszer tarolasa; jobb allapotban lassabban fogynak a keszletek."}
	}
	health = 100
	max_health = 100
	survivor_level = 1
	survivor_xp = 0
	survivor_perks = {"scavenger":0,"quiet":0,"medic":0}
	pending_perk_points = 0
	ap = 2
	turn_number = 1
	selected_location = 0
	selected_bunker_room = 0
	mission_loot_count = 0
	mission_target_item = "medicine"
	mission_start_amount = 0
	mission_target_amount = 1
	mission_kills = 0
	mission_kill_target = 0
	noise_level = 0.0
	is_crouching = false
	planned_path.clear()
	zoom_level = 1.0
	camera_offset = Vector2(get_viewport_rect().size.x*0.5-190.0,105.0)
	zombies.clear()
	zombie_hp.clear()
	_build_map()
	zombies.clear()
	zombie_hp.clear()
	zombie_kind.clear()
	_build_bunker_map()
	mode = Mode.BUNKER
	message = "TUTORIAL: Kattints a helyisegekre a bejarashoz. Valassz gepet, majd javitsd vagy fejleszd az also panelen."
	queue_redraw()

func _draw_expedition() -> void:
	draw_rect(Rect2(0,78,get_viewport_rect().size.x,get_viewport_rect().size.y-142),Color("#202a27"))
	for y in range(MAP_H):
		for x in range(MAP_W):
			var cell := Vector2i(x,y)
			var center := _cell_to_screen(cell)
			var tile_type: int = tiles[y][x]
			draw_texture_rect_region(ART_ATLAS,Rect2(center+Vector2(-32,-16)*zoom_level,Vector2(64,32)*zoom_level),Rect2(192,0,64,64))
			if tile_type == Tile.WALL:
				draw_texture_rect_region(ART_ATLAS,Rect2(center+Vector2(-32,-54)*zoom_level,Vector2(64,64)*zoom_level),Rect2(0,64,64,64))
			elif tile_type == Tile.RUBBLE:
				draw_texture_rect_region(ART_ATLAS,Rect2(center+Vector2(-26,-42)*zoom_level,Vector2(52,52)*zoom_level),Rect2(64,192,64,64))
			elif tile_type == Tile.LOOT and loot.has(_key(cell)):
				draw_circle(center+Vector2(0,-8)*zoom_level,24*zoom_level,Color(0.95,0.72,0.34,0.12))
				draw_texture_rect_region(ART_ATLAS,Rect2(center+Vector2(-22,-42)*zoom_level,Vector2(44,44)*zoom_level),Rect2(128,0,64,64))
			elif tile_type == Tile.EXIT:
				draw_texture_rect_region(ART_ATLAS,Rect2(center+Vector2(-28,-48)*zoom_level,Vector2(56,56)*zoom_level),Rect2(192,192,64,64))
	var light_center := _cell_to_screen(player)+Vector2(0,-12)*zoom_level
	draw_circle(light_center,150*zoom_level,Color(0.93,0.82,0.58,0.035))
	draw_circle(light_center,82*zoom_level,Color(0.93,0.82,0.58,0.045))
	for z in zombies:
		_draw_actor(z,Color("#a64e43"),"Z")
	_draw_actor(player,Color("#d2c28b"),"P")
	if not planned_path.is_empty():
		var points := PackedVector2Array([_cell_to_screen(player)])
		for cell in planned_path: points.append(_cell_to_screen(cell))
		if points.size() > 1: draw_polyline(points,Color("#d7c58c"),2.0)

func _draw_actor(cell: Vector2i, color: Color, mark: String) -> void:
	var p := _cell_to_screen(cell)
	var source := Rect2(0,0,64,64) if mark == "P" else Rect2(64,0,64,64)
	var kind := int(zombie_kind.get(_key(cell),0))
	var tint := Color.WHITE if mark == "P" else (Color("#bd7650") if kind == 2 else (Color("#a8b88b") if kind == 1 else Color("#87977e")))
	var bob := sin(float(Time.get_ticks_msec())*0.004+float(cell.x))*1.3
	draw_circle(p+Vector2(0,3)*zoom_level,10*zoom_level,Color(0.0,0.0,0.0,0.30))
	draw_texture_rect_region(ART_ATLAS,Rect2(p+Vector2(-29,-57+bob)*zoom_level,Vector2(58,66)*zoom_level),source,tint)
	if mark == "Z" and kind == 2:
		draw_rect(Rect2(p.x-16,p.y-63,32,4),Color("#252a25"))
		draw_rect(Rect2(p.x-16,p.y-63,32.0*float(zombie_hp.get(_key(cell),1))/3.0,4),Color("#c46b50"))

func _draw_bunker() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(0,78,size.x,size.y-142),Color("#202a27"))
	for y in range(MAP_H):
		for x in range(MAP_W):
			if int(bunker_tiles[y][x]) == Tile.WALL: continue
			var center := _cell_to_screen(Vector2i(x,y))
			var floor_tint := Color("#d0d0bd") if (x+y)%2==0 else Color("#aeb9a7")
			draw_texture_rect_region(ART_ATLAS,Rect2(center+Vector2(-32,-16),Vector2(64,32)),Rect2(192,0,64,64),floor_tint)
	for y in range(MAP_H):
		for x in range(MAP_W):
			if int(bunker_tiles[y][x]) != Tile.WALL: continue
			var center := _cell_to_screen(Vector2i(x,y))
			draw_texture_rect_region(ART_ATLAS,Rect2(center+Vector2(-32,-52),Vector2(64,64)),Rect2(0,64,64,64))
	for i in range(BUNKER_ROOM_POSITIONS.size()):
		var cell: Vector2i = BUNKER_ROOM_POSITIONS[i]
		var center := _cell_to_screen(cell)
		var src := Rect2(192,64,64,64)
		match i:
			1: src = Rect2(128,64,64,64)
			2: src = Rect2(64,64,64,64)
			3: src = Rect2(128,128,64,64)
			4: src = Rect2(64,128,64,64)
		draw_circle(center+Vector2(0,-4),48,Color(0.83,0.76,0.55,0.055))
		draw_texture_rect_region(ART_ATLAS,Rect2(center+Vector2(-42,-60),Vector2(84,84)),src)
		var system: Dictionary = bunker_systems[BUNKER_ROOM_KEYS[i]]
		var bar_color := Color("#91b47c") if float(system["condition"]) > 60.0 else (Color("#d4a34d") if float(system["condition"]) > 30.0 else Color("#b95b4d"))
		draw_rect(Rect2(center.x-30,center.y+22,60,6),Color("#202724"))
		draw_rect(Rect2(center.x-30,center.y+22,60*float(system["condition"])/100.0,6),bar_color)
		var system_status := "HIBA" if bool(system.get("failed",false)) else "UZEMEL"
		draw_string(ThemeDB.fallback_font,center+Vector2(-28,39),system_status,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#df806c") if bool(system.get("failed",false)) else Color("#b7c8a4"))
		draw_string(ThemeDB.fallback_font,center+Vector2(-34,53),str(system.get("room","")),HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("#e2d7b8"))
		if i == selected_bunker_room:
			draw_arc(center,49,0,TAU,48,Color("#e5d59b"),2.0)
	_draw_actor(bunker_player,Color("#d2c28b"),"P")
	draw_rect(Rect2(26,94,size.x-52,44),Color("#202724"))
	draw_string(ThemeDB.fallback_font,Vector2(48,123),"BUNKER  /  Kattints a gepekre vagy a padlora a mozgasahoz",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#eee5ce"))
	var selected_key: String = BUNKER_ROOM_KEYS[selected_bunker_room]
	var selected: Dictionary = bunker_systems[selected_key]
	var panel_y := size.y-208
	draw_rect(Rect2(26,panel_y,size.x-52,136),Color("#202724"))
	var status_text := BunkerSystems.condition_state(selected)
	var status_color := Color("#d28b72") if bool(selected.get("failed",false)) or float(selected["condition"]) <= 25.0 else (Color("#d4a34d") if float(selected["condition"]) <= 55.0 else Color("#b7c8a4"))
	draw_string(ThemeDB.fallback_font,Vector2(40,panel_y+21),str(selected["name"])+" | "+status_text+" | "+str(int(selected["condition"]))+"% | "+str(selected["level"])+"/3",HORIZONTAL_ALIGNMENT_LEFT,-1,14,status_color)
	var craft_button_x := size.x-126.0
	draw_rect(Rect2(craft_button_x,panel_y+8.0,100.0,30.0),Color("#53664f"))
	draw_rect(Rect2(craft_button_x,panel_y+8.0,100.0,30.0),Color("#89917c"),false,1.0)
	draw_string(ThemeDB.fallback_font,Vector2(craft_button_x+12.0,panel_y+28.0),"GYARTAS",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#f0e8ce"))
	if craft_menu_open: _draw_crafting_menu()
	draw_string(ThemeDB.fallback_font,Vector2(40,panel_y+38),str(selected.get("description","")),HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("#c4c9b8"))
	draw_string(ThemeDB.fallback_font,Vector2(40,panel_y+51),BunkerSystems.operational_summary(selected_key,bunker,selected),HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("#d7c58c"))
	var action_labels := ["JAVITAS","FEJLESZT","LEGSZURO","AKKU","PIHENES","SZERKEZET"]
	var button_gap := 8.0
	var button_width := (size.x-52.0-button_gap*2.0)/3.0
	for i in range(action_labels.size()):
		var col := i%3
		var row := int(i/3)
		var button_x := 26.0+col*(button_width+button_gap)
		var button_y := panel_y+60.0+row*34.0
		draw_rect(Rect2(button_x,button_y,button_width,29),Color("#53664f") if i < 2 else Color("#665a43"))
		draw_rect(Rect2(button_x,button_y,button_width,29),Color("#89917c"),false,1.0)
		draw_string(ThemeDB.fallback_font,Vector2(button_x+8,button_y+19),action_labels[i],HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color.WHITE)

func _plan_bunker_move(destination: Vector2i) -> void:
	if not _inside(destination) or int(bunker_tiles[destination.y][destination.x]) == Tile.WALL:
		return
	var queue: Array[Vector2i] = [bunker_player]
	var previous: Dictionary = {bunker_player:Vector2i(-1,-1)}
	var directions := [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]
	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()
		if current == destination: break
		for direction in directions:
			var next: Vector2i = current+direction
			if _inside(next) and int(bunker_tiles[next.y][next.x]) != Tile.WALL and not previous.has(next):
				previous[next] = current
				queue.append(next)
	if not previous.has(destination) and destination != bunker_player:
		message = "A helyiseg nem erheto el."
		return
	bunker_move_path.clear()
	var cursor := destination
	while cursor != bunker_player:
		bunker_move_path.push_front(cursor)
		cursor = previous[cursor]
	bunker_move_timer = 0.0
	if bunker_move_path.is_empty():
		_select_bunker_room_near_player()
	queue_redraw()

func _select_bunker_room_near_player() -> void:
	for i in range(BUNKER_ROOM_POSITIONS.size()):
		if abs(bunker_player.x-BUNKER_ROOM_POSITIONS[i].x)+abs(bunker_player.y-BUNKER_ROOM_POSITIONS[i].y) <= 1:
			selected_bunker_room = i
			message = str(bunker_systems[BUNKER_ROOM_KEYS[i]]["name"])+" kivalasztva."
			break

func _draw_directory() -> void:
	var size := get_viewport_rect().size
	var panel_width := minf(size.x-40.0,1140.0)
	var panel_x := (size.x-panel_width)*0.5
	var panel_y := 86.0
	var panel_height := size.y-190.0
	draw_rect(Rect2(panel_x,panel_y,panel_width,panel_height),Color("#d6c9a6"))
	draw_rect(Rect2(panel_x+16,panel_y+16,panel_width-32,panel_height-32),Color("#eee5cb"))
	draw_string(ThemeDB.fallback_font,Vector2(panel_x+54,panel_y+58),"ARANY OLDALAK  |  KULSŐ HELYSZINEK",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("#493d2d"))
	var icon_regions := [Rect2(0,192,64,64),Rect2(192,64,64,64),Rect2(64,64,64,64),Rect2(128,64,64,64),Rect2(192,192,64,64),Rect2(128,0,64,64),Rect2(192,128,64,64)]
	for i in range(LOCATIONS.size()):
		var y := panel_y+104+i*48
		var loc: Dictionary = LOCATIONS[i]
		var chosen := i == selected_location
		if chosen:
			draw_rect(Rect2(panel_x+34,y-30,panel_width-68,44),Color("#c6b58c"))
		draw_texture_rect_region(ART_ATLAS,Rect2(panel_x+42,y-27,40,40),icon_regions[i%icon_regions.size()])
		draw_string(ThemeDB.fallback_font,Vector2(panel_x+100,y),str(i+1)+".  "+loc["name"],HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#3c352b"))
		draw_string(ThemeDB.fallback_font,Vector2(panel_x+panel_width*0.52,y),"Veszely: "+str(loc["danger"])+"/5",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#70463c"))
		draw_string(ThemeDB.fallback_font,Vector2(panel_x+panel_width*0.70,y),"Zsakmany: "+loc["loot"],HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#3c5a43"))
	draw_string(ThemeDB.fallback_font,Vector2(panel_x+50,panel_y+panel_height-34),"Fel/le: valasztas  |  ENTER: expedicio inditasa  |  ESC: bunker",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#493d2d"))
	var button_x := panel_x+panel_width-245
	var button_y := panel_y+panel_height-66
	draw_rect(Rect2(button_x,button_y,210,48),Color("#53664f"))
	draw_rect(Rect2(button_x,button_y,210,48),Color("#b5b995"),false,2.0)
	draw_string(ThemeDB.fallback_font,Vector2(button_x+14,button_y+30),"EXPEDICIO INDÍTÁSA",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#f7f0dc"))

func _draw_hud() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(0,0,size.x,78),Color(0.055,0.07,0.065,0.98))
	var mode_name := "KULVILAGI EXPEDICIO" if mode == Mode.EXPEDITION else ("BUNKER" if mode == Mode.BUNKER else "HELYSZINJEGYZEK")
	draw_string(ThemeDB.fallback_font,Vector2(22,29),"BUNKER SURVIVAL  /  "+mode_name,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#e4dfc9"))
	if size.x < 700.0:
		var primary_status := "HP: "+str(health)+" L"+str(survivor_level)+" XP:"+str(survivor_xp)+" AP: "+str(ap)+"  KOR: "+str(turn_number)+"  ZAJ: "+str(snappedf(noise_level,0.1))
		draw_string(ThemeDB.fallback_font,Vector2(22,48),primary_status,HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#c4c9b8"))
		if mode == Mode.BUNKER:
			var bunker_status := "E: "+str(snappedf(bunker["food"],0.1))+"  V: "+str(snappedf(bunker["water"],0.1))+"  P: "+str(snappedf(bunker["power"],0.1))+"  L: "+str(snappedf(bunker["air"],0.1))
			var system_status := "SZ: "+str(snappedf(bunker["sanitation"],0.1))+"  HO: "+str(snappedf(bunker["temperature"],0.1))+"C  SZER: "+str(snappedf(bunker["integrity"],0.1))
			draw_string(ThemeDB.fallback_font,Vector2(22,62),bunker_status,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#c4c9b8"))
			draw_string(ThemeDB.fallback_font,Vector2(22,75),system_status,HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("#c4c9b8"))
		else:
			var expedition_status := "LOP: "+("BE" if is_crouching else "KI")+"  E: "+str(inventory["food"])+"  V: "+str(inventory["water"])+"  GY: "+str(inventory["medicine"])
			var expedition_status_2 := "ALK: "+str(inventory["scrap"])+"  EL: "+str(inventory["electronics"])+"  LOSZ: "+str(inventory["ammo"])+"  CEL: "+mission_target_item+" "+str(maxi(0,int(inventory.get(mission_target_item,0))-mission_start_amount))+"/"+str(mission_target_amount)
			if mission_kill_target > 0: expedition_status_2 += "  Z: "+str(mission_kills)+"/"+str(mission_kill_target)
			draw_string(ThemeDB.fallback_font,Vector2(22,62),expedition_status,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#c4c9b8"))
			draw_string(ThemeDB.fallback_font,Vector2(22,75),expedition_status_2,HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("#c4c9b8"))
	else:
		var status := "Elet: "+str(health)+"   Szint: "+str(survivor_level)+" XP: "+str(survivor_xp)+"   AP: "+str(ap)+"   Kor: "+str(turn_number)+"   Zaj: "+str(snappedf(noise_level,0.1))
		if mode == Mode.BUNKER:
			status += "   Elelem: "+str(snappedf(bunker["food"],0.1))+"   Viz: "+str(snappedf(bunker["water"],0.1))+"   Energia: "+str(snappedf(bunker["power"],0.1))+"   Levego: "+str(snappedf(bunker["air"],0.1))
		else:
			status += "   Lopakodas: "+("BE" if is_crouching else "KI")+"   Elelem: "+str(inventory["food"])+"   Viz: "+str(inventory["water"])+"   Gyogyszer: "+str(inventory["medicine"])+"   Alkatresz: "+str(inventory["scrap"])+"   Elektronika: "+str(inventory["electronics"])+"   Loszer: "+str(inventory["ammo"])+"   Cel: "+mission_target_item+" "+str(maxi(0,int(inventory.get(mission_target_item,0))-mission_start_amount))+"/"+str(mission_target_amount)
			if mission_kill_target > 0: status += "   Zombi: "+str(mission_kills)+"/"+str(mission_kill_target)
		draw_string(ThemeDB.fallback_font,Vector2(22,57),status,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#c4c9b8"))
	var message_y := size.y-220 if mode == Mode.BUNKER else size.y-94
	draw_string(ThemeDB.fallback_font,Vector2(22,message_y),message,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#e1d7b8"))
	draw_rect(Rect2(0,size.y-72,size.x,72),Color(0.055,0.07,0.065,0.99))
	var labels := ["KULVILAG","BUNKER","HELY","LOPAKODAS","TAMADAS","ZSÁKMÁNY","VARAKOZAS","MENTES","BETOLTES","GYOGYITAS"]
	var toolbar_icons := [Rect2(192,192,64,64),Rect2(192,64,64,64),Rect2(0,192,64,64),Rect2(0,0,64,64),Rect2(64,0,64,64),Rect2(128,0,64,64),Rect2(192,128,64,64),Rect2(128,0,64,64),Rect2(192,192,64,64),Rect2(0,192,64,64)]
	var total_width := minf(size.x-20,800.0)
	var gap := 6.0
	var button_width := (total_width-gap*4)/5.0
	var button_start := (size.x-total_width)*0.5
	for i in range(labels.size()):
		var row := 0 if i < 5 else 1
		var col := i if i < 5 else i-5
		var x := button_start+col*(button_width+gap)
		var y := size.y-67+row*31
		var active := (i == 0 and mode == Mode.EXPEDITION) or (i == 1 and mode == Mode.BUNKER) or (i == 2 and mode == Mode.DIRECTORY)
		draw_rect(Rect2(x,y,button_width,27),Color("#53664f") if active else Color("#5b5140"))
		draw_rect(Rect2(x,y,button_width,27),Color("#89917c"),false,1.0)
		draw_texture_rect_region(ART_ATLAS,Rect2(x+4,y+5,17,17),toolbar_icons[i])
		draw_string(ThemeDB.fallback_font,Vector2(x+24,y+18),labels[i],HORIZONTAL_ALIGNMENT_LEFT,-1,clampf(button_width*0.095,8.0,13.0),Color("#f0e8ce"))

func _cell_to_screen(cell: Vector2i) -> Vector2:
	var origin := Vector2((MAP_H - 1) * TILE_W * 0.5, 0)
	var iso := Vector2((cell.x-cell.y)*TILE_W*0.5, (cell.x+cell.y)*TILE_H*0.5)
	return (iso + origin) * zoom_level + camera_offset

func _screen_to_cell(pos: Vector2) -> Vector2i:
	var p := (pos-camera_offset)/zoom_level - Vector2((MAP_H-1)*TILE_W*0.5,0)
	var u := p.x/(TILE_W*0.5)
	var v := p.y/(TILE_H*0.5)
	return Vector2i(roundi((u+v)*0.5), roundi((v-u)*0.5))

func _key(cell: Vector2i) -> String:
	return str(cell.x)+","+str(cell.y)

func _inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < MAP_W and cell.y < MAP_H

func _blocked(cell: Vector2i) -> bool:
	return not _inside(cell) or int(tiles[cell.y][cell.x]) == Tile.WALL or int(tiles[cell.y][cell.x]) == Tile.RUBBLE or zombies.has(cell)

func _unhandled_input(event: InputEvent) -> void:
	if game_over:
		if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER):
			_new_game()
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_handle_tap(event.position)
		elif event is InputEventScreenTouch and event.pressed:
			_handle_tap(event.position)
		queue_redraw()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if pending_perk_points > 0 and event.keycode in [KEY_1,KEY_2,KEY_3]:
			match event.keycode:
				KEY_1: _choose_perk(0)
				KEY_2: _choose_perk(1)
				KEY_3: _choose_perk(2)
			queue_redraw()
			return
		match event.keycode:
			KEY_1:
				if mode == Mode.BUNKER: mode = Mode.DIRECTORY
				elif mode == Mode.DIRECTORY: _start_expedition()
				else: mode = Mode.EXPEDITION
			KEY_2: mode = Mode.BUNKER
			KEY_3: mode = Mode.DIRECTORY
			KEY_W, KEY_UP:
				if mode == Mode.DIRECTORY: selected_location = posmod(selected_location-1,LOCATIONS.size())
				else: _move_player(Vector2i(0,-1))
			KEY_S, KEY_DOWN:
				if mode == Mode.DIRECTORY: selected_location = posmod(selected_location+1,LOCATIONS.size())
				else: _move_player(Vector2i(0,1))
			KEY_A, KEY_LEFT:
				if mode == Mode.DIRECTORY: selected_location = posmod(selected_location-1,LOCATIONS.size())
				else: _move_player(Vector2i(-1,0))
			KEY_D, KEY_RIGHT:
				if mode == Mode.DIRECTORY: selected_location = posmod(selected_location+1,LOCATIONS.size())
				else: _move_player(Vector2i(1,0))
			KEY_SPACE: _attack()
			KEY_C:
				is_crouching = not is_crouching
				message = "Lopakodas bekapcsolva." if is_crouching else "Lopakodas kikapcsolva."
			KEY_E: _interact()
			KEY_H: _use_medicine()
			KEY_R:
				if mode == Mode.BUNKER: _repair_selected_system()
			KEY_F:
				if mode == Mode.BUNKER: _service_filter()
			KEY_G:
				if mode == Mode.BUNKER: _charge_batteries()
			KEY_B:
				if mode == Mode.BUNKER: _repair_bunker()
			KEY_U:
				if mode == Mode.BUNKER: _upgrade_selected_system()
			KEY_ENTER, KEY_KP_ENTER:
				if game_over: _new_game()
				elif mode == Mode.MENU: _new_game()
				elif mode == Mode.DIRECTORY: _start_expedition()
			KEY_ESCAPE:
				if mode == Mode.DIRECTORY: mode = Mode.BUNKER
				elif mode == Mode.BUNKER: mode = Mode.MENU
				else: message = "A kuldetes megszakitasahoz hasznald a kijaratot."
			KEY_F5: _save_game()
			KEY_F9: _load_game()
		queue_redraw()
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_set_zoom(zoom_level*1.1,event.position)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_set_zoom(zoom_level/1.1,event.position)
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			pointer_down = event.pressed
			pointer_last = event.position
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				pointer_down = true
				pointer_start = event.position
				pointer_last = event.position
				moved_pointer = false
			else:
				if pointer_down and not moved_pointer:
					_handle_tap(event.position)
				pointer_down = false
	elif event is InputEventMouseMotion and pointer_down:
		if (event.button_mask & MOUSE_BUTTON_MASK_MIDDLE) != 0 or (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			if event.position.distance_to(pointer_start) > 8: moved_pointer = true
			if moved_pointer:
				camera_offset += event.position-pointer_last
				pointer_last = event.position
				queue_redraw()
	elif event is InputEventScreenTouch:
		if event.pressed:
			pointer_down = true
			pointer_start = event.position
			pointer_last = event.position
			moved_pointer = false
		else:
			if pointer_down and not moved_pointer: _handle_tap(event.position)
			pointer_down = false
	elif event is InputEventScreenDrag:
		if event.position.distance_to(pointer_start) > 8: moved_pointer = true
		if moved_pointer:
			camera_offset += event.position-pointer_last
			pointer_last = event.position
			queue_redraw()

func _handle_tap(pos: Vector2) -> void:
	var view_size := get_viewport_rect().size
	if game_over:
		var restart_button := Rect2(view_size.x*0.5-115,view_size.y*0.5+28,230,44)
		if restart_button.has_point(pos): _new_game()
		queue_redraw()
		return
	if pending_perk_points > 0:
		for perk_index in range(3):
			if _perk_button_rect(perk_index).has_point(pos):
				_choose_perk(perk_index)
				return
		return
	if mode == Mode.BUNKER and craft_menu_open:
		var craft_panel := _crafting_menu_rect()
		var ammo_button := Rect2(craft_panel.position+Vector2(16,48),Vector2(craft_panel.size.x-32,42))
		var medicine_button := Rect2(craft_panel.position+Vector2(16,96),Vector2(craft_panel.size.x-32,42))
		var water_button := Rect2(craft_panel.position+Vector2(16,144),Vector2(craft_panel.size.x-32,42))
		if ammo_button.has_point(pos): _craft_ammunition()
		elif medicine_button.has_point(pos): _craft_medicine()
		elif water_button.has_point(pos): _craft_water_filter()
		craft_menu_open = false
		queue_redraw()
		return
	if mode == Mode.MENU:
		var button_width := minf(300.0,view_size.x-40.0)
		var button_x := (view_size.x-button_width)*0.5
		var new_y := view_size.y*0.61
		var continue_y := view_size.y*0.75
		if pos.x >= button_x and pos.x <= button_x+button_width and pos.y >= new_y and pos.y <= new_y+48:
			_new_game()
		elif pos.x >= button_x and pos.x <= button_x+button_width and pos.y >= continue_y and pos.y <= continue_y+48:
			_load_game()
		queue_redraw()
		return
	if pos.y >= view_size.y-72:
		var total_width := minf(view_size.x-20,800.0)
		var gap := 6.0
		var button_width := (total_width-gap*4)/5.0
		var button_start := (view_size.x-total_width)*0.5
		var row := 0 if pos.y < view_size.y-36 else 1
		var col := int((pos.x-button_start)/(button_width+gap))
		var slot := col if row == 0 else col+5
		if col >= 0 and col < 5 and pos.x >= button_start+col*(button_width+gap) and pos.x <= button_start+col*(button_width+gap)+button_width and slot < 10:
			match slot:
				0:
					if mode == Mode.BUNKER: mode = Mode.DIRECTORY
					elif mode == Mode.DIRECTORY: _start_expedition()
					else: mode = Mode.EXPEDITION
				1: mode = Mode.BUNKER
				2: mode = Mode.DIRECTORY
				3:
					is_crouching = not is_crouching
					message = "Lopakodas bekapcsolva." if is_crouching else "Lopakodas kikapcsolva."
				4: _attack()
				5: _interact()
				6: _end_turn()
				7: _save_game()
				8: _load_game()
				9: _use_medicine()
			queue_redraw()
			return
	if mode == Mode.DIRECTORY:
		var panel_width := minf(view_size.x-40.0,1140.0)
		var panel_x := (view_size.x-panel_width)*0.5
		var panel_y := 86.0
		var panel_height := view_size.y-190.0
		var button_x := panel_x+panel_width-245
		var button_y := panel_y+panel_height-66
		if pos.x >= button_x and pos.x <= button_x+210 and pos.y >= button_y and pos.y <= button_y+48:
			_start_expedition()
			return
		var row_y := panel_y+104
		var idx := int(round((pos.y-row_y)/48.0))
		if idx >= 0 and idx < LOCATIONS.size() and abs(pos.y-(row_y+idx*48)) <= 24.0:
			selected_location = idx
	elif mode == Mode.BUNKER:
		var panel_y := get_viewport_rect().size.y-208
		var craft_button := Rect2(view_size.x-126.0,panel_y+8.0,100.0,30.0)
		var button_gap := 8.0
		var button_width := (view_size.x-52.0-button_gap*2.0)/3.0
		if craft_button.has_point(pos):
			craft_menu_open = true
		elif pos.y >= panel_y+60 and pos.y <= panel_y+125 and pos.x >= 26 and pos.x <= view_size.x-26:
			var col := clampi(int((pos.x-26.0)/(button_width+button_gap)),0,2)
			var row := clampi(int((pos.y-(panel_y+60.0))/34.0),0,1)
			var action_index := row*3+col
			match action_index:
				0: _repair_selected_system()
				1: _upgrade_selected_system()
				2: _service_filter()
				3: _charge_batteries()
				4: _rest_bunker()
				5: _repair_bunker()
		elif pos.y > 140 and pos.y < panel_y-5:
			_plan_bunker_move(_screen_to_cell(pos))
	elif mode == Mode.EXPEDITION and pos.y > 78 and pos.y < get_viewport_rect().size.y-124:
		var target := _screen_to_cell(pos)
		if zombies.has(target) and _can_target_zombie(player,target): _attack_target(target)
		elif _inside(target) and int(tiles[target.y][target.x]) == Tile.EXIT:
			if target == player or _adjacent(player,target): _extract_expedition()
			else: _plan_move(target)
		elif _inside(target) and not _blocked(target):
			_plan_move(target)
	queue_redraw()

func _move_player(delta: Vector2i) -> void:
	if mode != Mode.EXPEDITION: return
	if ap <= 0:
		message = "Elfogyott az akciopont. Varj a kovetkezo korig."
		return
	var target := player + delta
	if zombies.has(target):
		_attack_target(target)
		return
	if _blocked(target):
		message = "Az utat torledek vagy fal zarja el."
		return
	player = target
	ap -= 1
	noise_level += (0.2 if is_crouching else 1.0)*CombatRules.noise_multiplier(int(survivor_perks.get("quiet",0)))
	planned_path.clear()
	message = "Mozgas: "+str(player.x)+", "+str(player.y)
	if ap <= 0: _zombie_phase()
	queue_redraw()

func _plan_move(destination: Vector2i) -> void:
	if ap <= 0:
		message = "Elfogyott az akciopont. Varj a kovetkezo korig."
		return
	var queue: Array[Vector2i] = [player]
	var previous: Dictionary = {player: Vector2i(-1,-1)}
	var found := false
	var directions := [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]
	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()
		if current == destination:
			found = true
			break
		for direction in directions:
			var next: Vector2i = current + direction
			if _inside(next) and not previous.has(next) and not _blocked(next):
				previous[next] = current
				queue.append(next)
	if not found:
		message = "Nem talalhato jarhato ut a celhoz."
		return
	planned_path.clear()
	var step: Vector2i = destination
	while step != player:
		planned_path.push_front(step)
		step = previous[step]
	var steps_taken := 0
	while not planned_path.is_empty() and ap > 0 and steps_taken < 2:
		var next_cell: Vector2i = planned_path.pop_front()
		if _blocked(next_cell):
			planned_path.clear()
			message = "Az utvonalat elzarta valami."
			break
		player = next_cell
		ap -= 1
		noise_level += (0.2 if is_crouching else 1.0)*CombatRules.noise_multiplier(int(survivor_perks.get("quiet",0)))
		steps_taken += 1
	if int(tiles[player.y][player.x]) == Tile.LOOT:
		message = "Zsakmany a kozelben. Nyomj E-t."
	else:
		message = "Mozgas. Hatralevo AP: "+str(ap)
	if ap <= 0:
		planned_path.clear()
		_zombie_phase()
	queue_redraw()

func _adjacent(a: Vector2i,b: Vector2i) -> bool:
	return abs(a.x-b.x)+abs(a.y-b.y) == 1

func _has_line_of_sight(origin: Vector2i, target: Vector2i) -> bool:
	var steps := maxi(abs(target.x-origin.x),abs(target.y-origin.y))
	for i in range(1,steps):
		var t := float(i)/float(steps)
		var sample := Vector2i(roundi(lerpf(origin.x,target.x,t)),roundi(lerpf(origin.y,target.y,t)))
		if _inside(sample) and int(tiles[sample.y][sample.x]) == Tile.WALL: return false
	return true

func _has_rubble_cover(origin: Vector2i, target: Vector2i) -> bool:
	var steps := maxi(abs(target.x-origin.x),abs(target.y-origin.y))
	for i in range(1,steps):
		var t := float(i)/float(steps)
		var sample := Vector2i(roundi(lerpf(origin.x,target.x,t)),roundi(lerpf(origin.y,target.y,t)))
		if _inside(sample) and int(tiles[sample.y][sample.x]) == Tile.RUBBLE:
			return true
	return false

func _can_target_zombie(origin: Vector2i, target: Vector2i) -> bool:
	var distance: int = abs(origin.x-target.x)+abs(origin.y-target.y)
	return distance <= 5 and _has_line_of_sight(origin,target)

func _attack() -> void:
	var target: Vector2i
	var best_distance := 999
	for z in zombies:
		var distance: int = abs(player.x-z.x)+abs(player.y-z.y)
		if distance < best_distance and _can_target_zombie(player,z):
			best_distance = distance
			target = z
	if best_distance < 999:
		_attack_target(target)
	else:
		message = "Nincs latotavon beluli celpont."

func _gain_experience(amount: int) -> bool:
	survivor_xp += maxi(0,amount)
	var previous_level := survivor_level
	while survivor_xp >= survivor_level*100:
		survivor_xp -= survivor_level*100
		survivor_level += 1
		max_health += 5
		health = mini(max_health,health+10)
	pending_perk_points += survivor_level-previous_level
	return survivor_level > previous_level

func _attack_target(target: Vector2i) -> void:
	if ap <= 0:
		message = "Nincs eleg akciopont."
		return
	var adjacent_target := _adjacent(player,target)
	var melee_attack := int(inventory["ammo"]) <= 0
	if melee_attack and not adjacent_target:
		message = "Nincs loszered; kozelharc csak szomszedos zombival lehetseges."
		return
	if not melee_attack and not _can_target_zombie(player,target):
		message = "A celpontot fal takarja vagy tul messze van."
		return
	if not melee_attack:
		inventory["ammo"] -= 1
		noise_level += 6.0*CombatRules.noise_multiplier(int(survivor_perks.get("quiet",0)))
	else:
		noise_level += 2.0*CombatRules.noise_multiplier(int(survivor_perks.get("quiet",0)))
	var target_kind := int(zombie_kind.get(_key(target),0))
	var accuracy := CombatRules.shot_accuracy(abs(player.x-target.x)+abs(player.y-target.y),target_kind,_has_rubble_cover(player,target))
	var missed := not melee_attack and rng.randf() > accuracy
	if missed:
		message = "A loves melle ment. Pontossag: "+str(int(accuracy*100.0))+"%."
	else:
		var remaining_hp := int(zombie_hp.get(_key(target),1))-1
		if remaining_hp <= 0:
			zombies.erase(target)
			zombie_hp.erase(_key(target))
			zombie_kind.erase(_key(target))
			message = "Talalat. A zombi elesett. +20 TP."
			mission_kills += 1
			var gained_level := _gain_experience(20)
			if gained_level: message += " Szintlepes! Max eletero: "+str(max_health)+"."
			var corpse_drop: Dictionary = LootGenerator.roll_zombie_drop(rng,target_kind)
			if not corpse_drop.is_empty():
				loot[_key(target)] = corpse_drop
				tiles[target.y][target.x] = Tile.LOOT
				message += " A testnel hasznosithato felszereles maradt."
		else:
			zombie_hp[_key(target)] = remaining_hp
			message = "A pancelos zombi megsebesult, de meg mozog!"
	message += (" Kozelharci tamadas." if melee_attack else " Loszer: "+str(inventory["ammo"]))
	ap -= 1
	if ap <= 0: _zombie_phase()
	queue_redraw()

func _use_medicine() -> void:
	if mode != Mode.EXPEDITION: return
	if ap <= 0:
		message = "Gyogyitashoz nincs akciopont."
		return
	if int(inventory["medicine"]) <= 0:
		message = "Nincs gyogyszered."
		return
	if health >= max_health:
		message = "Az eleterod mar teljes."
		return
	inventory["medicine"] -= 1
	var heal_amount := 35+10*int(survivor_perks.get("medic",0))
	health = mini(max_health,health+heal_amount)
	ap -= 1
	message = "Elsosegely: +"+str(heal_amount)+" eletero. Jelenlegi eletero: "+str(health)
	if ap <= 0: _zombie_phase()
	queue_redraw()

func _fail_expedition() -> void:
	mode = Mode.BUNKER
	zombies.clear()
	zombie_hp.clear()
	zombie_kind.clear()
	planned_path.clear()
	health = 35
	inventory["food"] = 0
	inventory["water"] = 0
	message = "Az expedicio kudarcba fulladt. Kimentettek, de a magaddal vitt keszletek elvesztek."


func _end_turn() -> void:
	if mode != Mode.EXPEDITION:
		message = "Varakozas csak expedicio kozben lehetseges."
		return
	if ap <= 0:
		message = "Mar nincs felhasznalhato akciopont."
		return
	ap = 0
	_zombie_phase()
	queue_redraw()

func _next_zombie_step(start: Vector2i) -> Vector2i:
	return ZombieAI.next_step(tiles,start,player,zombies,MAP_W,MAP_H,Tile.FLOOR)


func _zombie_phase() -> void:
	turn_number += 1
	_advance_bunker_time(60.0)
	for i in range(zombies.size()):
		var z: Vector2i = zombies[i]
		var kind := int(zombie_kind.get(_key(z),0))
		var detection_range: int = CombatRules.detection_range(kind,is_crouching)
		var distance: int = abs(player.x-z.x)+abs(player.y-z.y)
		if (distance > detection_range or not _has_line_of_sight(z,player)) and noise_level < 3.0:
			continue
		if _adjacent(z,player):
			var damage: int = CombatRules.zombie_damage(kind)
			health -= damage
			message = "A zombi megutott! -"+str(damage)+" eletero. Maradek: "+str(health)
			continue
		var move_count: int = CombatRules.zombie_move_count(kind)
		for move_index in range(move_count):
			var current: Vector2i = zombies[i]
			if _adjacent(current,player): break
			var next: Vector2i = _next_zombie_step(current)
			if next == current: break
			zombie_hp[_key(next)] = int(zombie_hp.get(_key(current),1))
			zombie_kind[_key(next)] = int(zombie_kind.get(_key(current),0))
			zombie_hp.erase(_key(current))
			zombie_kind.erase(_key(current))
			zombies[i] = next
		var moved_kind := int(zombie_kind.get(_key(zombies[i]),0))
		if _adjacent(zombies[i],player):
			var damage: int = CombatRules.zombie_damage(moved_kind)
			health -= damage
			message = "A zombi megutott! -"+str(damage)+" eletero. Maradek: "+str(health)
	noise_level = maxf(0.0,noise_level-1.0)
	ap = 2
	if health <= 0:
		_fail_expedition()

func _interact() -> void:
	if mode != Mode.EXPEDITION: return
	if ap <= 0:
		message = "Elfogyott az akciopont."
		return
	for y in range(MAP_H):
		for x in range(MAP_W):
			var cell := Vector2i(x,y)
			if int(tiles[y][x]) == Tile.LOOT and _adjacent(player,cell) and loot.has(_key(cell)):
				var contents: Dictionary = loot[_key(cell)]
				for item in contents:
					inventory[item] = int(inventory.get(item,0))+int(contents[item])
				var scavenger_bonus := int(survivor_perks.get("scavenger",0)) if contents.has("scrap") else 0
				if scavenger_bonus > 0: inventory["scrap"] = int(inventory.get("scrap",0))+scavenger_bonus
				mission_loot_count += 1
				var gained_level := _gain_experience(5)
				loot.erase(_key(cell))
				tiles[y][x] = Tile.FLOOR
				message = "Zsakmany felveve. Kuldetescél: "+mission_target_item+" "+str(maxi(0,int(inventory.get(mission_target_item,0))-mission_start_amount))+"/"+str(mission_target_amount)+"."
				message += " +5 TP."
				if gained_level: message += " Szintlepes! Max eletero: "+str(max_health)+"."
				noise_level += 0.5
				ap -= 1
				if ap <= 0: _zombie_phase()
				queue_redraw()
				return
	message = "Nincs felveheto zsakmany a kozelben."

func _find_extra_cache_cell(excluded: Array[Vector2i]) -> Vector2i:
	var candidates: Array[Vector2i] = []
	for y in range(1,MAP_H-1):
		for x in range(1,MAP_W-1):
			var cell := Vector2i(x,y)
			if int(tiles[y][x]) == Tile.FLOOR and not excluded.has(cell) and not _blocked(cell):
				candidates.append(cell)
	if candidates.is_empty():
		return Vector2i(-1,-1)
	return candidates[rng.randi_range(0,candidates.size()-1)]

func _roll_supply_cache(danger: int, cache_index: int) -> Dictionary:
	return LootGenerator.roll_supply_cache(rng,danger,cache_index)


func _start_expedition() -> void:
	selected_location = clampi(selected_location,0,LOCATIONS.size()-1)
	var loc: Dictionary = LOCATIONS[selected_location]
	_build_map()
	_apply_location_layout(selected_location)
	player = Vector2i(2,8)
	var cache: Dictionary = {}
	for item in ["food","water","scrap","medicine","electronics"]:
		if int(loc.get(item,0)) > 0: cache[item] = int(loc[item])
	var cache_cell := _location_cache_position(selected_location)
	var ammo_cell := Vector2i(12,2)
	if cache_cell == ammo_cell: ammo_cell = Vector2i(12,9)
	tiles[cache_cell.y][cache_cell.x] = Tile.LOOT
	tiles[ammo_cell.y][ammo_cell.x] = Tile.LOOT
	loot = {_key(cache_cell):cache,_key(ammo_cell):{"ammo":2}}
	var occupied_cells: Array[Vector2i] = [cache_cell,ammo_cell]
	for cache_index in range(2):
		var extra_cell := _find_extra_cache_cell(occupied_cells)
		if extra_cell.x < 0:
			break
		occupied_cells.append(extra_cell)
		tiles[extra_cell.y][extra_cell.x] = Tile.LOOT
		loot[_key(extra_cell)] = _roll_supply_cache(int(loc["danger"]),cache_index)
	zombies.clear()
	zombie_hp.clear()
	zombie_kind.clear()
	mission_loot_count = 0
	var attempts := 0
	while zombies.size() < int(loc["danger"])+1 and attempts < 80:
		attempts += 1
		var spawn := Vector2i(rng.randi_range(7,14),rng.randi_range(1,10))
		if not _blocked(spawn) and spawn != player and not zombies.has(spawn) and int(tiles[spawn.y][spawn.x]) == Tile.FLOOR:
			zombies.append(spawn)
			var roll := rng.randf()
			var kind := 2 if roll < 0.12 else (1 if roll < 0.38 else 0)
			zombie_kind[_key(spawn)] = kind
			zombie_hp[_key(spawn)] = 3 if kind == 2 else 1
	planned_path.clear()
	mode = Mode.EXPEDITION
	ap = 2
	mission_target_item = str(loc.get("objective","scrap"))
	mission_start_amount = int(inventory.get(mission_target_item,0))
	mission_target_amount = 2 if int(loc["danger"]) >= 3 and int(cache.get(mission_target_item,0)) >= 2 else 1
	mission_kill_target = maxi(0,int(loc.get("required_kills",0)))
	mission_kills = 0
	message = "Cel: gyujts "+str(mission_target_amount)+" "+mission_target_item+" eroforrast"
	if mission_kill_target > 0: message += " es győzz le "+str(mission_kill_target)+" zombit"
	message += ", majd terj vissza a kijaraton!"
	queue_redraw()

func _extract_expedition() -> void:
	var objective_progress := int(inventory.get(mission_target_item,0))-mission_start_amount
	if objective_progress < mission_target_amount:
		message = "A kuldetes celja: szerezz "+str(mission_target_amount)+" "+mission_target_item+" eroforrast!"
		return
	if mission_kills < mission_kill_target:
		message = "A terulet meg nem biztonsagos: "+str(mission_kills)+"/"+str(mission_kill_target)+" zombi legyozve."
		return
	mode = Mode.BUNKER
	planned_path.clear()
	bunker["food"] = minf(100.0,float(bunker["food"])+float(inventory["food"])*2.0)
	bunker["water"] = minf(100.0,float(bunker["water"])+float(inventory["water"])*2.0)
	inventory["food"] = 0
	inventory["water"] = 0
	message = "Sikeres visszateres. Zsakmany: "+str(mission_loot_count)+" csomag. Az elelem es viz bekerult a bunkerbe."
	var extraction_level_up := _gain_experience(30)
	message += " +30 TP."
	if extraction_level_up: message += " Szintlepes! Max eletero: "+str(max_health)+"."
	queue_redraw()

func _process(delta: float) -> void:
	if game_over:
		queue_redraw()
		return
	if mode == Mode.BUNKER:
		_advance_bunker_time(delta)
		if not bunker_move_path.is_empty():
			bunker_move_timer += delta
			if bunker_move_timer >= 0.13:
				bunker_move_timer = 0.0
				bunker_player = bunker_move_path.pop_front()
				_select_bunker_room_near_player()
	queue_redraw()

func _advance_bunker_time(delta: float) -> void:
	var result: Dictionary = BunkerSimulation.advance(bunker,bunker_systems,delta,health,rng)
	health = int(result["health"])
	if bool(result["game_over"]):
		game_over = true
	if not str(result["message"]).is_empty():
		message = str(result["message"])


func _crafting_menu_rect() -> Rect2:
	var size := get_viewport_rect().size
	var width := minf(340.0,size.x-32.0)
	var height := 244.0
	return Rect2((size.x-width)*0.5,(size.y-height)*0.5,width,height)

func _draw_crafting_menu() -> void:
	var panel := _crafting_menu_rect()
	var size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.0,0.0,0.0,0.62))
	draw_rect(panel,Color("#d6c9a6"))
	draw_rect(Rect2(panel.position+Vector2(8,8),panel.size-Vector2(16,16)),Color("#eee5cb"))
	draw_string(ThemeDB.fallback_font,panel.position+Vector2(22,34),"GEPESZET / GYARTAS",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#493d2d"))
	var ammo_button := Rect2(panel.position+Vector2(16,48),Vector2(panel.size.x-32,42))
	var medicine_button := Rect2(panel.position+Vector2(16,96),Vector2(panel.size.x-32,42))
	var water_button := Rect2(panel.position+Vector2(16,144),Vector2(panel.size.x-32,42))
	draw_rect(ammo_button,Color("#53664f"))
	draw_rect(medicine_button,Color("#665a43"))
	draw_rect(water_button,Color("#496477"))
	draw_string(ThemeDB.fallback_font,ammo_button.position+Vector2(12,27),"3 LOSZER  /  2 ALKATRESZ  [GEPESZET]",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color.WHITE)
	draw_string(ThemeDB.fallback_font,medicine_button.position+Vector2(12,27),"1 GYOGYSZER  /  3 ALK + 1 ELEKTRONIKA",HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color.WHITE)
	draw_string(ThemeDB.fallback_font,water_button.position+Vector2(12,27),"VIZSZURO  /  2 ALK + 1 ELEKTRONIKA [VIZMU]",HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color.WHITE)

func _craft_medicine() -> void:
	if mode != Mode.BUNKER: return
	if selected_bunker_room != 2:
		message = "Gyogyszer csak a gepeszeti helyisegben gyarthato."
		return
	if int(inventory["scrap"]) < 3 or int(inventory["electronics"]) < 1:
		message = "Gyogyszerhez 3 alkatresz es 1 elektronika kell."
		return
	inventory["scrap"] -= 3
	inventory["electronics"] -= 1
	inventory["medicine"] = int(inventory.get("medicine",0))+1
	message = "1 elsosegelycsomag elkeszult a gepeszetben."
	queue_redraw()

func _craft_water_filter() -> void:
	if mode != Mode.BUNKER: return
	if selected_bunker_room != 1:
		message = "Vizszuro csak a vizmu helyisegben szerelheto ossze."
		return
	if int(inventory["scrap"]) < 2 or int(inventory["electronics"]) < 1:
		message = "Vizhazhoz 2 alkatresz es 1 elektronika szukseges."
		return
	inventory["scrap"] -= 2
	inventory["electronics"] -= 1
	bunker["water"] = minf(100.0,float(bunker["water"])+20.0)
	var water_system: Dictionary = bunker_systems["water"]
	water_system["condition"] = minf(100.0,float(water_system["condition"])+15.0)
	water_system["failed"] = false
	bunker_systems["water"] = water_system
	message = "Vizszuro modul beepitve. +20 viz, a vizkezeles allapota javult."
	queue_redraw()

func _craft_ammunition() -> void:
	if mode != Mode.BUNKER:
		return
	if selected_bunker_room != 2:
		message = "Loszergyartas csak a gepeszeti helyisegben lehetseges."
		return
	if int(inventory["scrap"]) < 2:
		message = "3 loszer gyartasahoz 2 alkatresz kell."
		return
	inventory["scrap"] -= 2
	inventory["ammo"] = int(inventory.get("ammo",0))+3
	message = "A gepeszetben 3 loszer elkeszult. Felhasznalt alkatresz: 2."
	queue_redraw()

func _repair_selected_system() -> void:
	var key: String = BUNKER_ROOM_KEYS[selected_bunker_room]
	var system: Dictionary = bunker_systems[key]
	if int(inventory["scrap"]) < 1:
		message = "Javitashoz 1 alkatresz kell."
		return
	if float(system["condition"]) >= 100.0 and not bool(system.get("failed",false)):
		message = "Ez a rendszer mar teljes allapotu."
		return
	inventory["scrap"] -= 1
	system["condition"] = minf(100.0,float(system["condition"])+35.0)
	system["failed"] = false
	bunker_systems[key] = system
	message = str(system["name"])+" megjavitva."
	queue_redraw()

func _upgrade_selected_system() -> void:
	var key: String = BUNKER_ROOM_KEYS[selected_bunker_room]
	var system: Dictionary = bunker_systems[key]
	if int(system["level"]) >= 3:
		message = "Ez a rendszer mar elerte a maximum szintet."
		return
	var electronics_cost := 1 if int(system["level"]) >= 2 else 0
	if int(inventory["scrap"]) < 4 or int(inventory["electronics"]) < electronics_cost:
		message = "Fejleszteshez 4 alkatresz kell"+(" es 1 elektronika a 3. szinthez." if electronics_cost > 0 else ".")
		return
	inventory["scrap"] -= 4
	inventory["electronics"] -= electronics_cost
	system["level"] = int(system["level"])+1
	system["condition"] = minf(100.0,float(system["condition"])+10.0)
	bunker_systems[key] = system
	message = str(system["name"])+" fejlesztve. Uj szint: "+str(system["level"])+"."
	queue_redraw()

func _repair_bunker() -> void:
	if int(inventory["scrap"]) < 1:
		message = "Javitashoz 1 alkatresz kell."
		return
	if float(bunker["integrity"]) >= 100.0:
		message = "A bunker szerkezete teljes allapotu."
		return
	inventory["scrap"] -= 1
	bunker["integrity"] = minf(100.0,float(bunker["integrity"])+25.0)
	message = "Bunker javitva. Szerkezeti allapot: "+str(int(bunker["integrity"]))+"%."
	queue_redraw()

func _service_filter() -> void:
	var air_system: Dictionary = bunker_systems["air"]
	if int(inventory["scrap"]) < 1:
		message = "A legszuro karbantartasahoz 1 alkatresz kell."
		return
	if float(bunker["air"]) >= 100.0 and float(air_system["condition"]) >= 100.0:
		message = "A levegoszuro es a levego is teljes allapotu."
		return
	inventory["scrap"] -= 1
	bunker["air"] = minf(100.0,float(bunker["air"])+35.0)
	air_system["condition"] = minf(100.0,float(air_system["condition"])+25.0)
	bunker_systems["air"] = air_system
	message = "Legszuro karbantartva."

func _rest_bunker() -> void:
	if mode != Mode.BUNKER: return
	_advance_bunker_time(1800.0)
	health = mini(max_health,health+10)
	message = "Fel ora pihenes. +10 eletero, de a keszletek es a gepek tovabb hasznalodtak."
	queue_redraw()

func _charge_batteries() -> void:
	var power_system: Dictionary = bunker_systems["power"]
	if int(inventory["scrap"]) < 2:
		message = "Akkumulator javitasahoz 2 alkatresz kell."
		return
	if float(bunker["power"]) >= 100.0 and float(power_system["condition"]) >= 100.0:
		message = "Az akkumulatortelep teljesen feltoltve es javitva."
		return
	inventory["scrap"] -= 2
	bunker["power"] = minf(100.0,float(bunker["power"])+45.0)
	power_system["condition"] = minf(100.0,float(power_system["condition"])+20.0)
	bunker_systems["power"] = power_system
	message = "Akkumulatorok karbantartva, energiaszint emelve."

func _set_zoom(next_zoom: float, pointer: Vector2) -> void:
	var next := clampf(next_zoom,0.5,1.8)
	var relative := pointer-camera_offset
	camera_offset = pointer-relative*(next/zoom_level)
	zoom_level = next
	queue_redraw()

func _save_game() -> void:
	var data := {"save_version":10,"game_over":game_over,"survivor_perks":survivor_perks,"pending_perk_points":pending_perk_points,"player":[player.x,player.y],"bunker_player":[bunker_player.x,bunker_player.y],"tiles":tiles,"zombies":[],"zombie_hp":zombie_hp,"zombie_kind":zombie_kind,"mission_loot_count":mission_loot_count,"mission_target_item":mission_target_item,"mission_start_amount":mission_start_amount,"mission_target_amount":mission_target_amount,"mission_kills":mission_kills,"mission_kill_target":mission_kill_target,"noise_level":noise_level,"is_crouching":is_crouching,"inventory":inventory,"bunker":bunker,"bunker_systems":bunker_systems,"selected_bunker_room":selected_bunker_room,"health":health,"max_health":max_health,"survivor_level":survivor_level,"survivor_xp":survivor_xp,"ap":ap,"turn":turn_number,"loot":loot,"mode":mode,"selected_location":selected_location}
	for z in zombies: data["zombies"].append([z.x,z.y])
	var file := FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		message = "Mentes elkeszult."
	else:
		message = "Mentesi hiba."

func _load_game() -> void:
	bunker_move_path.clear()
	game_over = false
	if not FileAccess.file_exists(SAVE_PATH):
		message = "Nincs korabbi mentes."
		return
	var file := FileAccess.open(SAVE_PATH,FileAccess.READ)
	if file == null:
		message = "A mentes nem olvashato."
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		message = "Serult mentesfajl."
		return
	var data: Dictionary = parsed
	if data.has("player") and data["player"] is Array and data["player"].size() == 2:
		player = Vector2i(int(data["player"][0]),int(data["player"][1]))
	if data.has("bunker_player") and data["bunker_player"] is Array and data["bunker_player"].size() == 2:
		bunker_player = Vector2i(int(data["bunker_player"][0]),int(data["bunker_player"][1]))
	mission_loot_count = int(data.get("mission_loot_count",mission_loot_count))
	mission_target_item = str(data.get("mission_target_item",mission_target_item))
	mission_start_amount = int(data.get("mission_start_amount",mission_start_amount))
	mission_target_amount = clampi(int(data.get("mission_target_amount",1)),1,2)
	mission_kills = maxi(0,int(data.get("mission_kills",0)))
	mission_kill_target = clampi(int(data.get("mission_kill_target",0)),0,10)
	for k in ["food","water","scrap","medicine","electronics","ammo"]:
		if data.get("inventory",{}).has(k): inventory[k] = int(data["inventory"][k])
	if not data.has("mission_target_item"):
		mission_target_item = str(LOCATIONS[selected_location].get("objective","scrap"))
		mission_start_amount = int(inventory.get(mission_target_item,0))
	for k in bunker.keys():
		if data.get("bunker",{}).has(k): bunker[k] = float(data["bunker"][k])
	if data.has("bunker_systems") and data["bunker_systems"] is Dictionary:
		for key in bunker_systems.keys():
			if data["bunker_systems"].has(key) and data["bunker_systems"][key] is Dictionary:
				bunker_systems[key] = data["bunker_systems"][key]
				if not bunker_systems[key].has("failed"):
					bunker_systems[key]["failed"] = false
	selected_bunker_room = clampi(int(data.get("selected_bunker_room",selected_bunker_room)),0,BUNKER_ROOM_KEYS.size()-1)
	max_health = maxi(100,int(data.get("max_health",100)))
	survivor_level = maxi(1,int(data.get("survivor_level",1)))
	survivor_xp = maxi(0,int(data.get("survivor_xp",0)))
	if data.get("survivor_perks",{}) is Dictionary:
		var saved_perks: Dictionary = data["survivor_perks"]
		for perk_key in survivor_perks.keys(): survivor_perks[perk_key] = maxi(0,int(saved_perks.get(perk_key,0)))
	pending_perk_points = maxi(0,int(data.get("pending_perk_points",0)))
	health = clampi(int(data.get("health",health)),0,max_health)
	ap = int(data.get("ap",ap))
	turn_number = int(data.get("turn",turn_number))
	selected_location = clampi(int(data.get("selected_location",selected_location)),0,LOCATIONS.size()-1)
	game_over = bool(data.get("game_over",false))
	var saved_mode := int(data.get("mode",Mode.BUNKER))
	if int(data.get("save_version",1)) < 2: saved_mode += 1
	mode = clampi(saved_mode,Mode.MENU,Mode.DIRECTORY)
	if data.has("tiles") and data["tiles"] is Array and data["tiles"].size() == MAP_H:
		tiles = data["tiles"]
	else:
		_build_map()
		if mode == Mode.EXPEDITION: _apply_location_layout(selected_location)
	zombies.clear()
	if data.has("zombies") and data["zombies"] is Array:
		for z in data["zombies"]:
			if z is Array and z.size() == 2: zombies.append(Vector2i(int(z[0]),int(z[1])))
	zombie_hp = data.get("zombie_hp",{})
	zombie_kind = data.get("zombie_kind",{})
	loot = data.get("loot",loot)
	noise_level = float(data.get("noise_level",noise_level))
	is_crouching = bool(data.get("is_crouching",is_crouching))
	planned_path.clear()
	message = "Mentes betoltve."
	queue_redraw()
