extends StaticBody2D

@export var max_hp: int = 100

var hp: int = 100
var is_open: bool = false
var is_broken: bool = false

@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var door_leaf: Polygon2D = $DoorLeaf
@onready var door_handle: Polygon2D = $DoorHandle

var hp_bg: ColorRect
var hp_fill: ColorRect

func _ready() -> void:
	hp = max_hp
	_create_hp_bar()
	_update_visual()

func get_interact_prompt() -> String:
	if is_broken:
		return "[E] Reconstruir Porta (2 Madeiras)"
	return "[E] Fechar Porta" if is_open else "[E] Abrir Porta (%d%%)" % hp

func toggle_door() -> void:
	if is_broken:
		if GameManager.consume_resource("wood", 2):
			is_broken = false
			is_open = false
			hp = max_hp
			collision.set_deferred("disabled", false)
			SoundFX.play_sfx("repair")
			GameManager.register_barricade_repair()
			_update_visual()
			GameManager.emit_signal("message_logged", "Porta reconstruída e trancada!")
		else:
			GameManager.emit_signal("message_logged", "Porta destruída! Precisa de 2 Madeiras para reconstruir.")
		return

	is_open = not is_open
	collision.set_deferred("disabled", is_open)
	SoundFX.play_sfx("door")
	_update_visual()
	GameManager.emit_signal("message_logged", "Porta aberta." if is_open else "Porta fechada.")

func take_damage(amount: int) -> void:
	if is_open or is_broken:
		return
	hp = maxi(hp - amount, 0)
	SoundFX.play_sfx("wood_hit")
	_shake_door()
	_update_visual()
	if hp == 0:
		is_open = true
		is_broken = true
		collision.set_deferred("disabled", true)
		GameManager.request_camera_shake(4.0, 0.25)
		_update_visual()
		GameManager.emit_signal("message_logged", "ALERTA: Uma porta foi arrombada!")

func _create_hp_bar() -> void:
	hp_bg = ColorRect.new()
	hp_bg.position = Vector2(-24, -18)
	hp_bg.size = Vector2(48, 5)
	hp_bg.color = Color(0.1, 0.08, 0.1, 0.85)
	hp_bg.visible = false
	add_child(hp_bg)

	hp_fill = ColorRect.new()
	hp_fill.position = Vector2(1, 1)
	hp_fill.size = Vector2(46, 3)
	hp_fill.color = Color(0.88, 0.62, 0.28, 1.0)
	hp_bg.add_child(hp_fill)

func _shake_door() -> void:
	var orig := door_leaf.position
	var tw := create_tween()
	tw.tween_property(door_leaf, "position", orig + Vector2(2, 0), 0.04)
	tw.tween_property(door_leaf, "position", orig + Vector2(-2, 0), 0.04)
	tw.tween_property(door_leaf, "position", orig, 0.04)

func _update_visual() -> void:
	door_leaf.visible = not is_open
	door_handle.visible = not is_open
	if hp_bg:
		hp_bg.visible = (not is_open) and (not is_broken) and (hp < max_hp)
		if hp_bg.visible:
			hp_fill.size.x = 46.0 * (float(hp) / float(max_hp))
	if not is_open and hp < max_hp:
		door_leaf.color = Color(0.55 + 0.4 * float(hp) / float(max_hp), 0.2, 0.16, 1.0)
	elif not is_open:
		door_leaf.color = Color(0.42, 0.22, 0.18, 1.0)
