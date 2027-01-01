extends TileMapLayer

@export var map_width: int = 100
@export var map_height: int = 100

@export var map_seed: int = 0

const TILE_SIZE := 64

const GRASS := Vector2i(0, 0)
const GRASS_DARK := Vector2i(1, 0)
const DIRT := Vector2i(2, 0)
const WATER := Vector2i(3, 0)
const ROCK := Vector2i(4, 0)


func _ready() -> void:
	generate_tileset()
	generate_map()


func generate_tileset() -> void:
	var image := Image.create(
		TILE_SIZE * 5,
		TILE_SIZE,
		false,
		Image.FORMAT_RGBA8
	)

	var colors := [
		Color("#719653"),
		Color("#638348"),
		Color("#987b55"),
		Color("#477f9b"),
		Color("#777b7c")
	]

	var rng := RandomNumberGenerator.new()
	rng.randomize()

	for tile_index in range(5):
		for y in range(TILE_SIZE):
			for x in range(TILE_SIZE):
				var variation := rng.randf_range(-0.025, 0.025)
				var color: Color = colors[tile_index]

				color.r = clampf(color.r + variation, 0.0, 1.0)
				color.g = clampf(color.g + variation, 0.0, 1.0)
				color.b = clampf(color.b + variation, 0.0, 1.0)

				image.set_pixel(
					tile_index * TILE_SIZE + x,
					y,
					color
				)

	var texture := ImageTexture.create_from_image(image)

	var atlas := TileSetAtlasSource.new()
	atlas.texture = texture
	atlas.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)

	for x in range(5):
		atlas.create_tile(Vector2i(x, 0))

	var new_tileset := TileSet.new()
	new_tileset.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	new_tileset.add_source(atlas, 0)

	tile_set = new_tileset


func generate_map() -> void:
	clear()

	var seed_value := map_seed

	if seed_value == 0:
		seed_value = randi()

	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 0.035

	var shape_noise := FastNoiseLite.new()
	shape_noise.seed = seed_value + 100
	shape_noise.frequency = 0.045

	var rock_noise := FastNoiseLite.new()
	rock_noise.seed = seed_value + 200
	rock_noise.frequency = 0.055

	var center := Vector2(
		map_width / 2.0,
		map_height / 2.0
	)

	for x in range(map_width):
		for y in range(map_height):

			@warning_ignore("shadowed_variable_base_class")
			var position := Vector2i(x, y)

			var nx := (x - center.x) / (map_width * 0.5)
			var ny := (y - center.y) / (map_height * 0.5)

			var distance := sqrt(nx * nx + ny * ny)

			var coastline := shape_noise.get_noise_2d(x, y)
			var boundary := 0.78 + coastline * 0.13

			if distance > boundary:
				continue

			var value := noise.get_noise_2d(x, y)
			var rock_value := rock_noise.get_noise_2d(x, y)

			var tile := GRASS

			if value < -0.42:
				tile = WATER
			elif rock_value > 0.48:
				tile = ROCK
			elif value < -0.15:
				tile = DIRT
			elif value > 0.35:
				tile = GRASS_DARK

			set_cell(position, 0, tile)
