extends Node2D

# First technical milestone: camera-ready isometric test field.
# Temporary geometric floor only; final raster art is a separate approved task.

const GRID_W := 18
const GRID_H := 14
const TILE_W := 64.0
const TILE_H := 32.0
const FLOOR_COLOR := Color(0.20, 0.24, 0.20)
const ALT_COLOR := Color(0.23, 0.27, 0.22)
const GRID_COLOR := Color(0.31, 0.35, 0.30)

var camera_offset := Vector2.ZERO
var zoom_level := 1.0
var dragging := false
var last_pointer := Vector2.ZERO

func _ready() -> void:
	camera_offset = get_viewport_rect().size * 0.5
	queue_redraw()

func _draw() -> void:
	var origin := Vector2((GRID_H - 1) * TILE_W * 0.5, 0.0)
	for y in range(GRID_H):
		for x in range(GRID_W):
			var local := Vector2((x - y) * TILE_W * 0.5, (x + y) * TILE_H * 0.5)
			var center := (local + origin) * zoom_level + camera_offset
			var half := Vector2(TILE_W * 0.5, TILE_H * 0.5) * zoom_level
			var points := PackedVector2Array([
				center + Vector2(0, -half.y),
				center + Vector2(half.x, 0),
				center + Vector2(0, half.y),
				center + Vector2(-half.x, 0)
			])
			var shade := FLOOR_COLOR if (x + y) % 2 == 0 else ALT_COLOR
			draw_colored_polygon(points, shade)
			draw_polyline(PackedVector2Array([points[0], points[1], points[2], points[3], points[0]]), GRID_COLOR, 1.0)

	draw_string(ThemeDB.fallback_font, Vector2(24, 36), "BUNKER SURVIVAL  |  ISOMETRIC FOUNDATION", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.88, 0.88, 0.78))
	draw_string(ThemeDB.fallback_font, Vector2(24, 62), "Drag: pan   •   Mouse wheel: zoom   •   Touch: drag / pinch support planned", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.67, 0.72, 0.65))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			dragging = event.pressed
			last_pointer = event.position
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_set_zoom(zoom_level * 1.1, event.position)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_set_zoom(zoom_level / 1.1, event.position)
	elif event is InputEventMouseMotion and dragging:
		camera_offset += event.position - last_pointer
		last_pointer = event.position
		queue_redraw()
	elif event is InputEventScreenTouch:
		if event.pressed:
			dragging = true
			last_pointer = event.position
		else:
			dragging = false
	elif event is InputEventScreenDrag:
		camera_offset += event.position - last_pointer
		last_pointer = event.position
		queue_redraw()

func _set_zoom(next_zoom: float, pointer: Vector2) -> void:
	var next := clampf(next_zoom, 0.45, 2.2)
	var relative := pointer - camera_offset
	camera_offset = pointer - relative * (next / zoom_level)
	zoom_level = next
	queue_redraw()
