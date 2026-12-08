extends CharacterBody2D

@export var walk_speed: float = 175.0
@export var sprint_speed: float = 270.0
@export var max_stamina: float = 100.0
@export_range(0.0, 1.0) var stake_reuse_chance: float = 0.65

var stamina: float = 100.0
var facing_dir: Vector2 = Vector2.DOWN
var attack_cooldown: float = 0.0
var shake_intensity: float = 0.0
var shake_timer: float = 0.0
var last_prompt: String = ""
var special_pulse: float = 0.0

@onready var interact_area: Area2D = $InteractArea
@onready var attack_area: Area2D = $AttackArea
@onready var flashlight_cone: CanvasItem = get_node_or_null("FlashlightCone")
@onready var flashlight_light: PointLight2D = $FlashlightLight
@onready var character_sprite: AnimatedSprite2D = $CharacterSprite
@onready var stake_visual: Polygon2D = $StakeVisual
@onready var camera: Camera2D = $Camera2D

var flashlight_is_on: bool = false
var slash_visual: Polygon2D
var special_aura: Polygon2D

func _ready() -> void:
	_setup_character_sprite("vampire-hunter")
	_setup_slash_visual()
	_setup_special_aura()
	_update_aim_nodes()
	_setup_flashlight()
	GameManager.camera_shake_requested.connect(_on_camera_shake_requested)
	GameManager.emit_signal("stamina_updated", stamina, max_stamina)
	# Barricades stop vampires, but Robert can cross the front door to leave the house.
	for barricade in get_tree().get_nodes_in_group("barricade"):
		if barricade is PhysicsBody2D:
			add_collision_exception_with(barricade)

func _physics_process(delta: float) -> void:
	_process_camera_shake(delta)
	if GameManager.is_game_over:
		return

	attack_cooldown = maxf(attack_cooldown - delta, 0.0)
	_update_special_visuals(delta)

	var input_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var is_sprinting := Input.is_action_pressed("sprint") and stamina > 5.0 and input_vec != Vector2.ZERO

	var prev_stamina := stamina
	if is_sprinting:
		stamina = max(stamina - 32.0 * delta, 0.0)
	else:
		stamina = min(stamina + 22.0 * delta, max_stamina)
	if not is_equal_approx(prev_stamina, stamina):
		GameManager.emit_signal("stamina_updated", stamina, max_stamina)

	var speed := sprint_speed if is_sprinting else walk_speed
	velocity = input_vec * speed
	move_and_slide()

	if flashlight_is_on:
		flashlight_light.energy = 2.8 if GameManager.is_night else 1.7
		flashlight_light.texture_scale = 2.1 if GameManager.is_night else 1.7
		if flashlight_cone is Polygon2D:
			(flashlight_cone as Polygon2D).color = Color(1.0, 0.82, 0.42, 0.34) if GameManager.is_night else Color(1.0, 0.9, 0.65, 0.24)

	if input_vec != Vector2.ZERO:
		facing_dir = input_vec.normalized()
		_update_aim_nodes()
		_set_character_animation("walk", _direction_name(facing_dir))
	else:
		_set_character_animation("idle", _direction_name(facing_dir))

	_update_context_prompt()

func _update_special_visuals(delta: float) -> void:
	if GameManager.is_special_active:
		special_pulse += delta * 9.0
		var glow := 0.82 + 0.18 * sin(special_pulse)
		character_sprite.modulate = Color(1.0, 0.85 * glow, 0.42, 1.0)
		stake_visual.color = Color(1.0, 0.78, 0.20, 1.0)
		attack_area.scale = Vector2(1.45, 1.45)
		if special_aura:
			special_aura.visible = true
			special_aura.scale = Vector2.ONE * (0.95 + 0.1 * sin(special_pulse))
	else:
		if character_sprite.modulate != Color.WHITE and character_sprite.modulate.b < 0.6:
			character_sprite.modulate = Color.WHITE
		stake_visual.color = Color(0.84, 0.67, 0.42, 1.0)
		attack_area.scale = Vector2.ONE
		if special_aura:
			special_aura.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if GameManager.is_game_over:
		return

	if event.is_action_pressed("interact"):
		_try_interact()
	elif event.is_action_pressed("attack"):
		if event is InputEventMouseButton:
			var mouse_dir := global_position.direction_to(get_global_mouse_position())
			if mouse_dir != Vector2.ZERO:
				facing_dir = mouse_dir
				_update_aim_nodes()
				_set_character_animation("idle", _direction_name(facing_dir))
		_try_stake_attack()
	elif event.is_action_pressed("special_power"):
		_try_activate_special_power()
	elif event.is_action_pressed("garlic"):
		_try_use_garlic()
	elif event.is_action_pressed("heal"):
		_try_heal()
	elif event.is_action_pressed("flashlight"):
		flashlight_is_on = not flashlight_is_on
		if flashlight_cone:
			flashlight_cone.visible = flashlight_is_on
		flashlight_light.enabled = flashlight_is_on
		SoundFX.play_sfx("door")
		GameManager.emit_signal("message_logged", "Lanterna ligada." if flashlight_is_on else "Lanterna desligada.")

func _update_aim_nodes() -> void:
	var reach := 32.0 if GameManager.is_special_active else 26.0
	attack_area.position = facing_dir * reach
	stake_visual.rotation = facing_dir.angle()
	if flashlight_cone:
		flashlight_cone.rotation = facing_dir.angle()

func _get_closest_interactable() -> Node:
	var best_area: Area2D = null
	var best_area_dist: float = INF
	for area in interact_area.get_overlapping_areas():
		if area.has_method("collect"):
			var d := global_position.distance_squared_to(area.global_position)
			if d < best_area_dist:
				best_area_dist = d
				best_area = area
	if best_area != null:
		return best_area

	var candidates: Array[Node2D] = []
	for body in interact_area.get_overlapping_bodies():
		if body is Node2D and (body.has_method("toggle_door") or body.has_method("repair")):
			candidates.append(body)

	# Também detecta barricadas e portas totalmente destruídas (onde CollisionShape2D está desativada)
	for grp in ["barricade", "door"]:
		for node in get_tree().get_nodes_in_group(grp):
			if node is Node2D and not candidates.has(node):
				if global_position.distance_to(node.global_position) <= 68.0:
					candidates.append(node)

	var best_body: Node2D = null
	var best_body_dist: float = INF
	for body in candidates:
		var d := global_position.distance_squared_to(body.global_position)
		if d < best_body_dist:
			best_body_dist = d
			best_body = body
	return best_body

func _update_context_prompt() -> void:
	var target := _get_closest_interactable()
	var prompt: String = ""
	if target != null and target.has_method("get_interact_prompt"):
		prompt = str(target.get_interact_prompt())
	elif target != null:
		if target.has_method("collect"):
			prompt = "[E] Coletar item"
		elif target.has_method("toggle_door"):
			prompt = "[E] Abrir / Fechar porta"
		elif target.has_method("repair"):
			prompt = "[E] Reparar barricada"
	if prompt != last_prompt:
		last_prompt = prompt
		GameManager.set_interact_prompt(prompt)

func _try_interact() -> void:
	var target := _get_closest_interactable()
	if target == null:
		return
	if target.has_method("collect"):
		target.collect()
	elif target.has_method("toggle_door"):
		target.toggle_door()
	elif target.has_method("repair"):
		target.repair()
	_update_context_prompt()

func _try_activate_special_power() -> void:
	if GameManager.try_activate_special():
		SoundFX.play_sfx("special_activate")
		GameManager.request_camera_shake(4.5, 0.25)
		_spawn_special_wave()

func _try_stake_attack() -> void:
	if attack_cooldown > 0.0:
		return
	var is_powered := GameManager.is_special_active
	if not is_powered and GameManager.stakes <= 0:
		GameManager.emit_signal("message_logged", "Sem estacas! Procure mais durante o dia.")
		return

	attack_cooldown = 0.18 if is_powered else 0.30
	_animate_stake_thrust(is_powered)
	SoundFX.play_sfx("stake_swing")
	GameManager.emit_signal("player_attack_started", global_position, facing_dir)

	var vampire_evaded: bool = false
	var target_vampire: Node2D = null
	var best_dist: float = INF
	for body in attack_area.get_overlapping_bodies():
		if body.is_in_group("vampire") and body.has_method("take_stake_hit"):
			if not is_powered and bool(body.get("is_evading")):
				vampire_evaded = true
				continue
			var d := global_position.distance_squared_to(body.global_position)
			if d < best_dist:
				best_dist = d
				target_vampire = body

	if target_vampire != null:
		if is_powered:
			SoundFX.play_sfx("special_hit")
			GameManager.request_camera_shake(5.2, 0.2)
			target_vampire.take_stake_hit(GameManager.get_stake_damage())
		elif GameManager.consume_resource("stake", 1):
			SoundFX.play_sfx("stake_hit")
			GameManager.request_camera_shake(3.0, 0.14)
			GameManager.add_special_charge(25.0)
			target_vampire.take_stake_hit(1)
			if randf() < stake_reuse_chance:
				GameManager.add_resource("stake", 1)
				GameManager.emit_signal("message_logged", "Golpe certeiro! Você recuperou a estaca intacta!")
		return

	if vampire_evaded:
		GameManager.emit_signal("message_logged", "O infectado percebeu o movimento e se esquivou!")

func _try_use_garlic() -> void:
	if not GameManager.consume_resource("garlic", 1):
		GameManager.emit_signal("message_logged", "Sem alho no inventário!")
		return

	SoundFX.play_sfx("garlic")
	_spawn_garlic_wave()
	GameManager.emit_signal("message_logged", "Você espalhou alho! Os vampiros recuam atordoados.")
	for vampire in get_tree().get_nodes_in_group("vampire"):
		if global_position.distance_to(vampire.global_position) < 240.0:
			if vampire.has_method("repel_from"):
				vampire.repel_from(global_position)

func _try_heal() -> void:
	if GameManager.hp >= GameManager.max_hp:
		if GameManager.max_hp < GameManager.MAX_HP_CAP and GameManager.consume_resource("medkit", 1):
			SoundFX.play_sfx("heal")
			GameManager.upgrade_max_hp(15)
			character_sprite.modulate = Color(1.0, 0.88, 0.42, 1.0)
			var tw_up := create_tween()
			tw_up.tween_property(character_sprite, "modulate", Color.WHITE, 0.4)
			GameManager.emit_signal("message_logged", "Soro concentrado aplicado! Vida Máxima aumentada para %d/%d!" % [GameManager.hp, GameManager.max_hp])
		elif GameManager.max_hp >= GameManager.MAX_HP_CAP:
			GameManager.emit_signal("message_logged", "Sua saúde e vitalidade já estão no máximo (%d/%d)." % [GameManager.hp, GameManager.max_hp])
		else:
			GameManager.emit_signal("message_logged", "Sua saúde já está completa (%d/%d)." % [GameManager.hp, GameManager.max_hp])
		return
	if not GameManager.consume_resource("medkit", 1):
		GameManager.emit_signal("message_logged", "Sem Soro Médico no inventário!")
		return

	SoundFX.play_sfx("heal")
	GameManager.heal_player(35)
	character_sprite.modulate = Color(0.55, 1.0, 0.65, 1.0)
	var tw := create_tween()
	tw.tween_property(character_sprite, "modulate", Color.WHITE, 0.35)
	GameManager.emit_signal("message_logged", "Soro aplicado! +35 de Vida restaurada.")

func _setup_slash_visual() -> void:
	slash_visual = Polygon2D.new()
	slash_visual.polygon = PackedVector2Array([
		Vector2(14, -18),
		Vector2(44, -8),
		Vector2(52, 0),
		Vector2(44, 8),
		Vector2(14, 18),
		Vector2(24, 0)
	])
	slash_visual.color = Color(1.0, 0.92, 0.68, 0.0)
	add_child(slash_visual)

func _setup_special_aura() -> void:
	special_aura = Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(24):
		var ang := TAU * float(i) / 24.0
		pts.append(Vector2(cos(ang), sin(ang)) * 22.0)
	special_aura.polygon = pts
	special_aura.color = Color(1.0, 0.76, 0.18, 0.25)
	special_aura.visible = false
	add_child(special_aura)
	move_child(special_aura, 0)

func _animate_stake_thrust(is_powered: bool = false) -> void:
	var base_scale := Vector2.ONE
	stake_visual.scale = Vector2(1.9, 1.5) if is_powered else Vector2(1.45, 1.2)
	slash_visual.rotation = facing_dir.angle()
	slash_visual.scale = Vector2(1.5, 1.5) if is_powered else Vector2.ONE
	slash_visual.color = Color(1.0, 0.72, 0.15, 0.85) if is_powered else Color(1.0, 0.92, 0.68, 0.65)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(stake_visual, "scale", base_scale, 0.16)
	tw.tween_property(slash_visual, "color:a", 0.0, 0.20)

func _spawn_special_wave() -> void:
	var ring := Polygon2D.new()
	var pts := PackedVector2Array()
	var segments: int = 32
	var radius: float = 110.0
	for i in range(segments):
		var ang: float = TAU * float(i) / float(segments)
		pts.append(Vector2(cos(ang), sin(ang)) * radius)
	ring.polygon = pts
	ring.color = Color(1.0, 0.78, 0.20, 0.42)
	ring.scale = Vector2(0.15, 0.15)
	ring.global_position = global_position
	get_parent().add_child(ring)
	var tw := ring.create_tween()
	tw.set_parallel(true)
	tw.tween_property(ring, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(ring, "color:a", 0.0, 0.34)
	tw.chain().tween_callback(ring.queue_free)

func _spawn_garlic_wave() -> void:
	var ring := Polygon2D.new()
	var pts := PackedVector2Array()
	var segments: int = 36
	var radius: float = 240.0
	for i in range(segments):
		var ang: float = TAU * float(i) / float(segments)
		pts.append(Vector2(cos(ang), sin(ang)) * radius)
	ring.polygon = pts
	ring.color = Color(0.65, 1.0, 0.72, 0.28)
	ring.scale = Vector2(0.12, 0.12)
	ring.global_position = global_position
	get_parent().add_child(ring)
	var tw := ring.create_tween()
	tw.set_parallel(true)
	tw.tween_property(ring, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(ring, "color:a", 0.0, 0.38)
	tw.chain().tween_callback(ring.queue_free)

func _on_camera_shake_requested(intensity: float, duration: float) -> void:
	shake_intensity = maxf(shake_intensity, intensity)
	shake_timer = maxf(shake_timer, duration)

func _process_camera_shake(delta: float) -> void:
	if shake_timer > 0.0:
		shake_timer -= delta
		camera.offset = Vector2(
			randf_range(-shake_intensity, shake_intensity),
			randf_range(-shake_intensity, shake_intensity)
		)
		if shake_timer <= 0.0:
			shake_intensity = 0.0
			camera.offset = Vector2.ZERO

func _setup_character_sprite(character_name: String) -> void:
	var sprite_frames: SpriteFrames = SpriteFrames.new()
	for action in ["idle", "walk"]:
		for direction in ["south", "east", "north", "west"]:
			var animation_name: String = "%s_%s" % [action, direction]
			sprite_frames.add_animation(animation_name)
			sprite_frames.set_animation_speed(animation_name, 4.0 if action == "idle" else 10.0)
			var frame_index: int = 0
			while true:
				var frame_path: String = "res://assets/vampire-manor-v0/art/characters/%s/animations/%s/%s/%03d.png" % [character_name, action, direction, frame_index]
				if not ResourceLoader.exists(frame_path) and not ResourceLoader.exists(frame_path + ".import"):
					break
				var frame_texture: Texture2D = load(frame_path)
				if frame_texture == null:
					break
				sprite_frames.add_frame(animation_name, frame_texture)
				frame_index += 1
			sprite_frames.set_animation_loop(animation_name, true)
	character_sprite.sprite_frames = sprite_frames
	character_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_set_character_animation("idle", "south")

func _set_character_animation(action: String, direction: String) -> void:
	var animation_name: String = "%s_%s" % [action, direction]
	if character_sprite.sprite_frames and character_sprite.sprite_frames.has_animation(animation_name):
		if character_sprite.animation != animation_name or not character_sprite.is_playing():
			character_sprite.play(animation_name)

func _direction_name(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "east" if direction.x > 0.0 else "west"
	return "south" if direction.y > 0.0 else "north"

func _setup_flashlight() -> void:
	var glow: Gradient = Gradient.new()
	glow.colors = PackedColorArray([Color(1.0, 0.86, 0.56, 0.85), Color(1.0, 0.78, 0.4, 0.0)])
	glow.offsets = PackedFloat32Array([0.0, 1.0])
	var glow_texture: GradientTexture2D = GradientTexture2D.new()
	glow_texture.gradient = glow
	glow_texture.width = 256
	glow_texture.height = 256
	glow_texture.fill = GradientTexture2D.FILL_RADIAL
	glow_texture.fill_from = Vector2(0.5, 0.5)
	glow_texture.fill_to = Vector2(0.5, 0.0)
	flashlight_light.texture = glow_texture
	flashlight_light.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	flashlight_light.color = Color(1.0, 0.82, 0.48, 1.0)
	flashlight_light.energy = 2.8
	flashlight_light.texture_scale = 2.1
	flashlight_light.enabled = false
	if flashlight_cone:
		flashlight_cone.visible = false
