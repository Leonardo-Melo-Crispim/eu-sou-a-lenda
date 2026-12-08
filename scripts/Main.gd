extends Node2D

@onready var canvas_modulate: CanvasModulate = $CanvasModulate
const DAY_COLOR := Color(1.0, 0.97, 0.92, 1.0)
const NIGHT_COLOR := Color(0.16, 0.18, 0.30, 1.0)

const VAMPIRE_SCENE := preload("res://scenes/Vampire.tscn")
const PICKUP_SCENE := preload("res://scenes/Pickup.tscn")
const DOOR_SCENE := preload("res://scenes/Door.tscn")

var night_lights: Array[PointLight2D] = []

var spawn_points := [
	Vector2(-850, -520),
	Vector2(850, -520),
	Vector2(-850, 620),
	Vector2(850, 620),
	Vector2(0, -680),
	Vector2(0, 720)
]

var loot_spots := [
	Vector2(-560, -120),
	Vector2(560, -120),
	Vector2(-460, 480),
	Vector2(460, 480),
	Vector2(-620, -65),
	Vector2(620, -65)
]

func _ready() -> void:
	GameManager.phase_changed.connect(_on_phase_changed)
	_build_scenery()
	_spawn_initial_vitality_pickups()

func _process(delta: float) -> void:
	var target := NIGHT_COLOR if GameManager.is_night else DAY_COLOR
	canvas_modulate.color = canvas_modulate.color.lerp(target, delta * 2.0)
	for light in night_lights:
		if is_instance_valid(light):
			light.enabled = GameManager.is_night

func _on_phase_changed(is_night: bool, day_number: int) -> void:
	if is_night:
		_spawn_night_wave(day_number)
	else:
		for enemy in get_tree().get_nodes_in_group("vampire"):
			if enemy.has_method("prepare_for_night"):
				enemy.prepare_for_night(day_number)
		_spawn_day_loot()

func _spawn_night_wave(day_number: int) -> void:
	for enemy in get_tree().get_nodes_in_group("vampire"):
		if enemy.has_method("prepare_for_night"):
			enemy.prepare_for_night(day_number)

	var current_vampires := get_tree().get_nodes_in_group("vampire").size()
	var target_count: int = mini(6 + (day_number - 1) * 2, 14)
	var to_spawn: int = maxi(target_count - current_vampires, 0)
	var spawn_ben: bool = day_number >= 3 and not GameManager.ben_encountered and not GameManager.ben_defeated
	if spawn_ben:
		to_spawn = maxi(to_spawn, 1)

	for i in range(to_spawn):
		var v: Vampire = VAMPIRE_SCENE.instantiate() as Vampire
		v.global_position = spawn_points[(i + day_number) % spawn_points.size()]
		if spawn_ben and i == to_spawn - 1:
			v.is_ben_cortman = true
			v.archetype = Vampire.Archetype.BEN_CORTMAN
		elif day_number >= 2:
			var roll: int = (i + day_number) % 4
			if roll == 1:
				v.archetype = Vampire.Archetype.STALKER
			elif roll == 2:
				v.archetype = Vampire.Archetype.BRUTE
			else:
				v.archetype = Vampire.Archetype.COMMON
		v.prepare_for_night(day_number)
		$Enemies.add_child(v)

	if spawn_ben:
		GameManager.emit_signal("message_logged", "BEN CORTMAN CHEGOU À RUA CIMARRON: 'SAIA DAÍ, NEVILLE!'")

func _spawn_initial_vitality_pickups() -> void:
	var initial_spots := [Vector2(560, -65), Vector2(460, 545)]
	for pos in initial_spots:
		var p := PICKUP_SCENE.instantiate()
		p.item_type = "vitality"
		p.amount = 25
		p.global_position = pos
		$Pickups.add_child(p)

func _spawn_day_loot() -> void:
	var types := ["wood", "wood", "garlic", "stake", "medkit", "vitality"]
	var amounts := [2, 2, 2, 2, 1, 25]
	for i in range(types.size()):
		var spot: Vector2 = loot_spots[i % loot_spots.size()] + Vector2(randf_range(-32, 32), randf_range(-32, 32))
		var p := PICKUP_SCENE.instantiate()
		p.item_type = types[i % types.size()]
		p.amount = amounts[i]
		p.global_position = spot
		$Pickups.add_child(p)

func _build_scenery() -> void:
	var world: Node2D = $WorldVisuals
	for child in world.get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ground: TextureRect = _make_tiled_texture("res://assets/vampire-manor-v0/art/tiles/courtyard-paving.png", Rect2(-1100, -800, 2200, 1600), Color(0.66, 0.7, 0.72, 1.0))
	world.add_child(ground)
	world.move_child(ground, 0)
	$WorldVisuals/Ground.visible = false

	var house_floor: TextureRect = _make_tiled_texture("res://assets/vampire-manor-v0/art/tiles/parquet-floor.png", Rect2(-220, -160, 440, 320), Color(0.92, 0.85, 0.78, 1.0))
	world.add_child(house_floor)
	world.move_child(house_floor, world.get_children().find($WorldVisuals/HouseLabel))
	$WorldVisuals/NevilleHouseFloor.visible = false

	# Neighbor house floors (distinct hardwood & slate interiors)
	var neighbor_floors: Array[Dictionary] = [
		{"rect": Rect2(-680, -220, 240, 200), "tex": "parquet-floor", "tint": Color(0.76, 0.72, 0.70, 1.0)},
		{"rect": Rect2(440, -220, 240, 200), "tex": "slate-floor", "tint": Color(0.74, 0.75, 0.80, 1.0)},
		{"rect": Rect2(-580, 420, 240, 180), "tex": "parquet-floor", "tint": Color(0.74, 0.70, 0.68, 1.0)},
		{"rect": Rect2(340, 420, 240, 180), "tex": "slate-floor", "tint": Color(0.72, 0.72, 0.78, 1.0)}
	]
	for nf in neighbor_floors:
		var floor_tex: TextureRect = _make_tiled_texture("res://assets/vampire-manor-v0/art/tiles/%s.png" % nf["tex"], nf["rect"], nf["tint"])
		world.add_child(floor_tex)
		world.move_child(floor_tex, world.get_children().find($WorldVisuals/HouseLabel))
	$WorldVisuals/NeighborWest.visible = false
	$WorldVisuals/NeighborEast.visible = false
	$WorldVisuals/NeighborSouthWest.visible = false
	$WorldVisuals/NeighborSouthEast.visible = false
	_build_neighbor_houses()

	# Thematic props inside Neville's House, Neighbor Houses, and Cimarron Street
	var props: Array[Dictionary] = [
		# Casa de Robert Neville (laboratório de pesquisa, biblioteca e abrigo)
		{"name": "velvet-rug", "position": Vector2(0, 10), "scale": 1.3},
		{"name": "gothic-bookcase", "position": Vector2(-165, -118), "scale": 1.05},
		{"name": "gothic-bookcase", "position": Vector2(-105, -118), "scale": 1.05},
		{"name": "grandfather-clock", "position": Vector2(185, -115), "scale": 1.0},
		{"name": "alchemy-bench", "position": Vector2(150, -35), "scale": 1.1},
		{"name": "open-grimoire", "position": Vector2(152, -55), "scale": 0.9},
		{"name": "writing-desk", "position": Vector2(145, 75), "scale": 1.0},
		{"name": "wrought-iron-bed", "position": Vector2(-160, 88), "scale": 1.0},
		{"name": "candelabrum", "position": Vector2(105, -92), "scale": 0.85, "light": true},
		{"name": "candelabrum", "position": Vector2(-115, 25), "scale": 0.85, "light": true},
		{"name": "door-threshold", "position": Vector2(0, 160), "scale": 1.4, "tile": true},

		# Casa Vizinha Oeste
		{"name": "stained-glass-window", "position": Vector2(-560, -210), "scale": 1.1},
		{"name": "velvet-sofa", "position": Vector2(-615, -155), "scale": 0.95},
		{"name": "coffin-closed", "position": Vector2(-485, -150), "scale": 1.0},

		# Casa Vizinha Leste
		{"name": "blood-fountain", "position": Vector2(560, -165), "scale": 1.05},
		{"name": "bat-statue", "position": Vector2(640, -65), "scale": 0.95},
		{"name": "potion-cabinet", "position": Vector2(485, -175), "scale": 1.0},

		# Casa Vizinha Sudoeste
		{"name": "dining-table", "position": Vector2(-520, 470), "scale": 1.0},
		{"name": "dining-chair", "position": Vector2(-480, 470), "scale": 0.95},
		{"name": "bone-pile", "position": Vector2(-385, 555), "scale": 0.95},

		# Casa Vizinha Sudeste
		{"name": "tombstone", "position": Vector2(630, 465), "scale": 1.05},
		{"name": "coffin-open", "position": Vector2(525, 545), "scale": 1.05},
		{"name": "ritual-circle", "position": Vector2(400, 485), "scale": 1.0}
	]
	for prop in props:
		_add_prop(prop)

	# Road markings & night street lamps along Rua Cimarron
	for mark_index in range(11):
		var road_mark: ColorRect = ColorRect.new()
		road_mark.position = Vector2(-1000.0 + mark_index * 200.0, 305.0)
		road_mark.size = Vector2(85.0, 5.0)
		road_mark.color = Color(0.82, 0.75, 0.56, 0.56)
		road_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		world.add_child(road_mark)

	for lamp_x in [-720.0, -260.0, 260.0, 720.0]:
		_add_street_lamp(Vector2(lamp_x, 228.0))

func _make_tiled_texture(texture_path: String, area: Rect2, tint: Color) -> TextureRect:
	var tiled: TextureRect = TextureRect.new()
	tiled.texture = load(texture_path)
	tiled.stretch_mode = TextureRect.STRETCH_TILE
	tiled.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tiled.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tiled.position = area.position
	tiled.size = area.size
	tiled.modulate = tint
	return tiled

func _add_prop(prop: Dictionary) -> void:
	var prop_name: String = str(prop["name"])
	var world_position: Vector2 = prop["position"]
	var prop_scale: float = float(prop.get("scale", 1.0))
	var is_tile: bool = bool(prop.get("tile", false))
	var folder: String = "tiles" if is_tile else "props"

	var prop_sprite: Sprite2D = Sprite2D.new()
	prop_sprite.texture = load("res://assets/vampire-manor-v0/art/%s/%s.png" % [folder, prop_name])
	prop_sprite.position = world_position
	prop_sprite.offset = Vector2.ZERO if is_tile else Vector2(0, -26)
	prop_sprite.scale = Vector2.ONE * prop_scale
	prop_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	$Scenery.add_child(prop_sprite)

	if bool(prop.get("light", false)):
		var light := _create_warm_light(world_position + Vector2(0, -16), 1.45, 1.35)
		$Scenery.add_child(light)
		night_lights.append(light)

func _add_street_lamp(world_position: Vector2) -> void:
	var post := ColorRect.new()
	post.position = world_position + Vector2(-3, -26)
	post.size = Vector2(6, 28)
	post.color = Color(0.22, 0.24, 0.28, 1.0)
	post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Scenery.add_child(post)

	var bulb := ColorRect.new()
	bulb.position = world_position + Vector2(-5, -30)
	bulb.size = Vector2(10, 6)
	bulb.color = Color(1.0, 0.85, 0.45, 0.9)
	bulb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Scenery.add_child(bulb)

	var light := _create_warm_light(world_position + Vector2(0, -20), 1.65, 1.8)
	$Scenery.add_child(light)
	night_lights.append(light)

func _create_warm_light(pos: Vector2, energy_val: float, scale_val: float) -> PointLight2D:
	var glow := Gradient.new()
	glow.colors = PackedColorArray([Color(1.0, 0.82, 0.48, 0.85), Color(1.0, 0.72, 0.35, 0.0)])
	glow.offsets = PackedFloat32Array([0.0, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient = glow
	tex.width = 192
	tex.height = 192
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)

	var light := PointLight2D.new()
	light.position = pos
	light.texture = tex
	light.color = Color(1.0, 0.80, 0.45, 1.0)
	light.energy = energy_val
	light.texture_scale = scale_val
	light.enabled = false
	return light

func _build_neighbor_houses() -> void:
	_add_house_walls("WestHouse", Vector2(-560, -120), Vector2(240, 200))
	_add_house_walls("EastHouse", Vector2(560, -120), Vector2(240, 200))
	_add_house_walls("SouthWestHouse", Vector2(-460, 510), Vector2(240, 180))
	_add_house_walls("SouthEastHouse", Vector2(460, 510), Vector2(240, 180))

func _add_house_walls(house_name: String, center: Vector2, house_size: Vector2) -> void:
	var house: Node2D = Node2D.new()
	house.name = house_name
	house.position = center
	$HouseWalls.add_child(house)
	var thickness: float = 18.0
	var door_gap: float = 64.0
	_add_wall_segment(house, Vector2(0, -house_size.y / 2.0), Vector2(house_size.x, thickness))
	_add_wall_segment(house, Vector2(-house_size.x / 2.0, 0), Vector2(thickness, house_size.y))
	_add_wall_segment(house, Vector2(house_size.x / 2.0, 0), Vector2(thickness, house_size.y))
	var bottom_span: float = (house_size.x - door_gap) / 2.0
	_add_wall_segment(house, Vector2(-(door_gap / 2.0 + bottom_span / 2.0), house_size.y / 2.0), Vector2(bottom_span, thickness))
	_add_wall_segment(house, Vector2(door_gap / 2.0 + bottom_span / 2.0, house_size.y / 2.0), Vector2(bottom_span, thickness))
	var door: StaticBody2D = DOOR_SCENE.instantiate()
	door.position = Vector2(0, house_size.y / 2.0)
	house.add_child(door)

func _add_wall_segment(parent: Node2D, local_position: Vector2, wall_size: Vector2) -> void:
	var wall: StaticBody2D = StaticBody2D.new()
	wall.position = local_position
	parent.add_child(wall)
	var wall_shape: CollisionShape2D = CollisionShape2D.new()
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = wall_size
	wall_shape.shape = rectangle
	wall.add_child(wall_shape)
	var wall_visual: ColorRect = ColorRect.new()
	wall_visual.position = -wall_size / 2.0
	wall_visual.size = wall_size
	wall_visual.color = Color(0.32, 0.31, 0.37, 1.0)
	wall_visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wall.add_child(wall_visual)
