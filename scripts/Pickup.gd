extends Area2D

@export_enum("wood", "garlic", "stake", "medkit", "vitality") var item_type: String = "wood"
@export var amount: int = 1

@onready var visual: Polygon2D = $Visual
@onready var label: Label = $Label

var sprite: Sprite2D
var bob_time: float = 0.0

func _ready() -> void:
	bob_time = randf() * TAU
	visual.visible = false
	sprite = Sprite2D.new()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2(2.0, 2.0)
	sprite.texture = _build_pixel_icon(item_type)
	add_child(sprite)

	match item_type:
		"wood":
			label.text = "Madeira (+%d)" % amount
		"garlic":
			label.text = "Alho (+%d)" % amount
		"stake":
			label.text = "Estaca (+%d)" % amount
		"medkit":
			label.text = "Soro (+%d)" % amount
		"vitality":
			label.text = "Tônico Vital (+%d Máx HP)" % amount
			label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35, 1.0))

func _process(delta: float) -> void:
	bob_time += delta * 3.2
	if sprite:
		sprite.position.y = sin(bob_time) * 3.0

func get_interact_prompt() -> String:
	var names := {
		"wood": "Madeira",
		"garlic": "Alho",
		"stake": "Estaca",
		"medkit": "Soro Médico",
		"vitality": "Tônico Vital (Vida Máx)"
	}
	return "[E] Coletar %s (+%d)" % [names.get(item_type, "Item"), amount]

func collect() -> void:
	GameManager.add_resource(item_type, amount)
	if item_type == "vitality":
		GameManager.add_special_charge(25.0)
		SoundFX.play_sfx("heal")
		GameManager.emit_signal("message_logged", "Tônico Vital coletado! Vida Máxima aumentada para %d/%d!" % [GameManager.hp, GameManager.max_hp])
	else:
		SoundFX.play_sfx("pickup")
		var names := {"wood": "Madeira", "garlic": "Alho", "stake": "Estaca", "medkit": "Soro Médico"}
		GameManager.emit_signal("message_logged", "Coletou +%d %s" % [amount, names.get(item_type, "Item")])
	queue_free()

func _build_pixel_icon(kind: String) -> ImageTexture:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var outline := Color(0.09, 0.1, 0.14, 1.0)

	match kind:
		"wood":
			var plank1 := Color(0.62, 0.38, 0.20, 1.0)
			var plank2 := Color(0.76, 0.50, 0.28, 1.0)
			var nail := Color(0.85, 0.86, 0.9, 1.0)
			for x in range(2, 14):
				for y in range(4, 8):
					img.set_pixel(x, y, outline if (x == 2 or x == 13 or y == 4 or y == 7) else plank2)
				for y in range(9, 13):
					img.set_pixel(x, y, outline if (x == 2 or x == 13 or y == 9 or y == 12) else plank1)
			img.set_pixel(4, 5, nail)
			img.set_pixel(11, 5, nail)
			img.set_pixel(4, 10, nail)
			img.set_pixel(11, 10, nail)
		"garlic":
			var body := Color(0.93, 0.91, 0.96, 1.0)
			var shade := Color(0.74, 0.66, 0.82, 1.0)
			var stem := Color(0.45, 0.68, 0.36, 1.0)
			img.set_pixel(7, 2, stem)
			img.set_pixel(8, 2, stem)
			img.set_pixel(7, 3, stem)
			img.set_pixel(8, 3, stem)
			for y in range(4, 13):
				var half_w: int = 2 if y < 6 else (4 if y < 11 else 3)
				for x in range(8 - half_w, 8 + half_w):
					var is_edge := (x == 8 - half_w or x == 8 + half_w - 1 or y == 4 or y == 12)
					img.set_pixel(x, y, outline if is_edge else (shade if x > 8 else body))
		"stake":
			var tip := Color(0.92, 0.80, 0.56, 1.0)
			var shaft := Color(0.66, 0.45, 0.24, 1.0)
			for i in range(10):
				var x: int = 3 + i
				var y: int = 12 - i
				img.set_pixel(x, y, shaft)
				if x + 1 < 15:
					img.set_pixel(x + 1, y, tip if i >= 6 else shaft)
				if y - 1 >= 1:
					img.set_pixel(x, y - 1, tip if i >= 6 else outline)
		"medkit":
			var box := Color(0.92, 0.94, 0.96, 1.0)
			var cross := Color(0.86, 0.20, 0.26, 1.0)
			for x in range(3, 13):
				for y in range(4, 13):
					var is_edge := (x == 3 or x == 12 or y == 4 or y == 12)
					img.set_pixel(x, y, outline if is_edge else box)
			for x in range(6, 10):
				img.set_pixel(x, 8, cross)
			for y in range(6, 11):
				img.set_pixel(8, y, cross)
				img.set_pixel(7, y, cross)
		"vitality":
			var heart := Color(0.96, 0.22, 0.34, 1.0)
			var shine := Color(1.0, 0.84, 0.32, 1.0)
			var heart_rows := [
				[4, 5, 10, 11],
				[3, 4, 5, 6, 9, 10, 11, 12],
				[3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
				[3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
				[4, 5, 6, 7, 8, 9, 10, 11],
				[5, 6, 7, 8, 9, 10],
				[6, 7, 8, 9],
				[7, 8]
			]
			for row_idx in range(heart_rows.size()):
				var y: int = 4 + row_idx
				for x in heart_rows[row_idx]:
					img.set_pixel(x, y, shine if (row_idx <= 2 and x in [4, 5]) else heart)

	return ImageTexture.create_from_image(img)
