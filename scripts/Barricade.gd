extends StaticBody2D

@export var max_hp: int = 100
var hp: int = 100
var is_broken: bool = false

@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var planks_visual: Polygon2D = $PlanksVisual
@onready var cross_beam: Polygon2D = $CrossBeam

var hp_bg: ColorRect
var hp_fill: ColorRect
var debris_visual: Polygon2D

func _ready() -> void:
	_create_debris_visual()
	_create_hp_bar()
	_update_visual()

func get_interact_prompt() -> String:
	if is_broken or hp <= 0:
		return "[E] Reconstruir Barricada Destruída (2 Madeiras)"
	if hp >= max_hp:
		return "Barricada intacta (100%)"
	return "[E] Reparar Barricada (%d%%) — 1 Madeira" % hp

func take_damage(amount: int) -> void:
	if is_broken or hp <= 0:
		return
	hp = max(hp - amount, 0)
	SoundFX.play_sfx("wood_hit")
	_shake_barricade()
	_update_visual()
	if hp == 0:
		is_broken = true
		collision.set_deferred("disabled", true)
		GameManager.request_camera_shake(4.5, 0.3)
		_update_visual()
		GameManager.emit_signal("message_logged", "ALERTA: Uma barricada foi totalmente destruída! Use [E] com 2 Madeiras para reconstruir.")

func repair() -> void:
	if is_broken or hp <= 0:
		if GameManager.consume_resource("wood", 2):
			is_broken = false
			hp = max_hp
			collision.set_deferred("disabled", false)
			SoundFX.play_sfx("repair")
			GameManager.register_barricade_repair()
			_update_visual()
			GameManager.emit_signal("message_logged", "Barricada totalmente reconstruída (100%)!")
		else:
			GameManager.emit_signal("message_logged", "Barricada destruída! Precisa de 2 Madeiras para reconstruir.")
		return

	if hp >= max_hp:
		GameManager.emit_signal("message_logged", "A barricada já está intacta.")
		return

	if GameManager.consume_resource("wood", 1):
		hp = min(hp + 40, max_hp)
		collision.set_deferred("disabled", false)
		SoundFX.play_sfx("repair")
		GameManager.register_barricade_repair()
		_update_visual()
		GameManager.emit_signal("message_logged", "Barricada reforçada (%d%%)." % hp)
	else:
		GameManager.emit_signal("message_logged", "Sem madeira para reparar!")

func _create_debris_visual() -> void:
	debris_visual = Polygon2D.new()
	debris_visual.polygon = PackedVector2Array([
		Vector2(-38, -10), Vector2(-12, -6), Vector2(-24, 10), Vector2(-40, 8)
	])
	debris_visual.color = Color(0.45, 0.24, 0.14, 0.85)
	debris_visual.visible = false
	add_child(debris_visual)

	var debris_right := Polygon2D.new()
	debris_right.polygon = PackedVector2Array([
		Vector2(14, -8), Vector2(39, -11), Vector2(36, 9), Vector2(10, 6)
	])
	debris_right.color = Color(0.45, 0.24, 0.14, 0.85)
	debris_visual.add_child(debris_right)

func _create_hp_bar() -> void:
	hp_bg = ColorRect.new()
	hp_bg.position = Vector2(-32, -20)
	hp_bg.size = Vector2(64, 6)
	hp_bg.color = Color(0.1, 0.08, 0.1, 0.85)
	hp_bg.visible = false
	add_child(hp_bg)

	hp_fill = ColorRect.new()
	hp_fill.position = Vector2(1, 1)
	hp_fill.size = Vector2(62, 4)
	hp_fill.color = Color(0.35, 0.85, 0.45, 1.0)
	hp_bg.add_child(hp_fill)

func _shake_barricade() -> void:
	var orig := position
	var tw := create_tween()
	tw.tween_property(self, "position", orig + Vector2(2, 0), 0.04)
	tw.tween_property(self, "position", orig + Vector2(-2, 0), 0.04)
	tw.tween_property(self, "position", orig, 0.04)

func _update_visual() -> void:
	if hp_bg:
		hp_bg.visible = (not is_broken) and (hp < max_hp)
		var ratio_bar := float(hp) / float(max_hp)
		hp_fill.size.x = 62.0 * ratio_bar
		hp_fill.color = Color(0.92, 0.25, 0.25, 1.0) if ratio_bar < 0.4 else Color(0.92, 0.72, 0.28, 1.0)

	if is_broken or hp == 0:
		planks_visual.visible = false
		cross_beam.visible = false
		if debris_visual:
			debris_visual.visible = true
		modulate = Color(1.0, 0.55, 0.45, 0.9)
	else:
		planks_visual.visible = true
		cross_beam.visible = true
		if debris_visual:
			debris_visual.visible = false
		var ratio := float(hp) / float(max_hp)
		modulate = Color(1.0, 0.45 + 0.55 * ratio, 0.45 + 0.55 * ratio, 1.0)
