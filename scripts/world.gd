extends Node2D

@export var zoom_speed := 1.15
@export var min_zoom := 0.1
@export var max_zoom := 2.5

const TILE_SIZE := 64

const FOG_DISTANCE := 2.0

const FOG_COLOR := Color("#303942")

@onready var camera: Camera2D = $Camera2D
@onready var ground: TileMapLayer = $Ground

var dragging := false
var map_width: int
var map_height: int


func _ready() -> void:
	camera.enabled = true

	map_width = int(ground.get("map_width"))
	map_height = int(ground.get("map_height"))

	camera.zoom = Vector2.ONE

	camera.position = Vector2(
		map_width * TILE_SIZE / 2.0,
		map_height * TILE_SIZE / 2.0
	)

	queue_redraw()


func _draw() -> void:
	var map_size := Vector2(
		map_width * TILE_SIZE,
		map_height * TILE_SIZE
	)

	var fog_rect := Rect2(
		-map_size * FOG_DISTANCE,
		map_size * (1.0 + FOG_DISTANCE * 2.0)
	)

	draw_rect(fog_rect, FOG_COLOR)


func _unhandled_input(event: InputEvent) -> void:

	if event is InputEventMouseButton:

		if event.button_index == MOUSE_BUTTON_RIGHT:
			dragging = event.pressed

		if event.pressed:

			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				camera.zoom *= zoom_speed

			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				camera.zoom /= zoom_speed

			camera.zoom = camera.zoom.clamp(
				Vector2(min_zoom, min_zoom),
				Vector2(max_zoom, max_zoom)
			)

	elif event is InputEventMouseMotion and dragging:
		camera.position -= event.relative / camera.zoom

	limit_camera()


func limit_camera() -> void:
	var map_size := Vector2(
		map_width * TILE_SIZE,
		map_height * TILE_SIZE
	)

	var fog_min := -map_size * FOG_DISTANCE
	var fog_max := map_size * (1.0 + FOG_DISTANCE)

	var visible_size := get_viewport_rect().size / camera.zoom
	var half_view := visible_size / 2.0

	var min_position := fog_min + half_view
	var max_position := fog_max - half_view

	if min_position.x > max_position.x:
		camera.position.x = (fog_min.x + fog_max.x) / 2.0
	else:
		camera.position.x = clampf(
			camera.position.x,
			min_position.x,
			max_position.x
		)

	if min_position.y > max_position.y:
		camera.position.y = (fog_min.y + fog_max.y) / 2.0
	else:
		camera.position.y = clampf(
			camera.position.y,
			min_position.y,
			max_position.y
		)
