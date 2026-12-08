extends CharacterBody2D
class_name Vampire

enum Archetype { COMMON, STALKER, BRUTE, BEN_CORTMAN }

@export var speed: float = 115.0
@export var damage: int = 15
@export var attack_cooldown: float = 1.2
@export var is_ben_cortman: bool = false
@export var stake_hits_to_defeat: int = 1
@export var archetype: int = Archetype.COMMON

@onready var character_sprite: AnimatedSprite2D = $CharacterSprite

var attack_timer: float = 0.0
var repel_timer: float = 0.0
var repel_dir: Vector2 = Vector2.ZERO
var knockback_vel: Vector2 = Vector2.ZERO
var hit_flash_timer: float = 0.0
var stake_hits_taken: int = 0
var is_evading: bool = false

func _ready() -> void:
	if is_ben_cortman:
		archetype = Archetype.BEN_CORTMAN

	match archetype:
		Archetype.BEN_CORTMAN:
			is_ben_cortman = true
			speed = 132.0
			damage = 20
			scale = Vector2(1.2, 1.2)
			GameManager.mark_ben_encountered()
			GameManager.update_boss_health(stake_hits_to_defeat, stake_hits_to_defeat)
			_setup_character_sprite("vampire-count")
		Archetype.STALKER:
			speed = 144.0
			damage = 14
			_setup_character_sprite("vampire-countess")
		Archetype.BRUTE:
			speed = 92.0
			damage = 22
			scale = Vector2(1.08, 1.08)
			_setup_character_sprite("blood-alchemist")
		_:
			_setup_character_sprite("thrall-butler")

	GameManager.player_attack_started.connect(_on_player_attack_started)

func prepare_for_night(night_number: int) -> void:
	if is_ben_cortman or archetype == Archetype.BEN_CORTMAN:
		archetype = Archetype.BEN_CORTMAN
		is_ben_cortman = true
		stake_hits_to_defeat = 3 + maxi(night_number - 1, 0)
		GameManager.update_boss_health(maxi(stake_hits_to_defeat - stake_hits_taken, 0), stake_hits_to_defeat)
		return
	var bonus_hp: int = 1 if archetype == Archetype.BRUTE else 0
	stake_hits_to_defeat = maxi(1, night_number + bonus_hp)
	stake_hits_taken = 0

func _physics_process(delta: float) -> void:
	if GameManager.is_game_over:
		return

	if hit_flash_timer > 0.0:
		hit_flash_timer = maxf(hit_flash_timer - delta, 0.0)

	if not GameManager.is_night:
		velocity = Vector2.ZERO
		repel_timer = 0.0
		knockback_vel = Vector2.ZERO
		is_evading = false
		character_sprite.modulate = Color(0.45, 0.45, 0.65, 0.55)
		_play_character_animation("idle", _direction_name(global_position.direction_to(player_position())))
		return

	if hit_flash_timer > 0.0:
		character_sprite.modulate = Color(1.0, 0.35, 0.35, 1.0)
	elif archetype == Archetype.BEN_CORTMAN:
		character_sprite.modulate = Color(1.0, 0.88, 0.88, 1.0)
	else:
		character_sprite.modulate = Color.WHITE

	attack_timer = max(attack_timer - delta, 0.0)

	if knockback_vel.length() > 8.0:
		velocity = knockback_vel
		knockback_vel = knockback_vel.move_toward(Vector2.ZERO, 950.0 * delta)
		move_and_slide()
		return

	if repel_timer > 0.0:
		repel_timer -= delta
		velocity = repel_dir * speed * 1.45
		move_and_slide()
		_play_character_animation("walk", _direction_name(repel_dir))
		if repel_timer <= 0.0:
			is_evading = false
		return

	var player := get_tree().get_first_node_in_group("player") as Node2D
	if not player:
		return

	var dir := (player.global_position - global_position).normalized()
	velocity = dir * speed
	move_and_slide()
	_play_character_animation("walk" if dir != Vector2.ZERO else "idle", _direction_name(dir))

	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var collider := col.get_collider()
		if attack_timer <= 0.0 and collider:
			if (collider.is_in_group("barricade") or collider.is_in_group("door")) and collider.has_method("take_damage"):
				collider.take_damage(damage)
				attack_timer = attack_cooldown
			elif collider.is_in_group("player"):
				GameManager.damage_player(damage)
				attack_timer = attack_cooldown

func take_stake_hit(hit_power: int = 1) -> void:
	if GameManager.is_game_over:
		return
	stake_hits_taken += hit_power
	hit_flash_timer = 0.25
	var away_dir := (global_position - player_position()).normalized()
	knockback_vel = away_dir * (380.0 if hit_power > 1 else 240.0)

	if is_ben_cortman:
		GameManager.update_boss_health(maxi(stake_hits_to_defeat - stake_hits_taken, 0), stake_hits_to_defeat)
		if stake_hits_taken < stake_hits_to_defeat:
			GameManager.emit_signal("message_logged", "Ben Cortman foi ferido (-%d)! Restam %d ponto(s) de vida!" % [hit_power, stake_hits_to_defeat - stake_hits_taken])
			global_position += Vector2(randf_range(-70.0, 70.0), -90.0)
			return
		GameManager.emit_signal("message_logged", "Ben Cortman recuou nas sombras!")
		GameManager.register_vampire_kill()
		GameManager.defeat_ben_cortman()
	else:
		if stake_hits_taken < stake_hits_to_defeat:
			var label_type := "Bruto" if archetype == Archetype.BRUTE else ("Ágil" if archetype == Archetype.STALKER else "Infectado")
			GameManager.emit_signal("message_logged", "%s ferido: %d/%d." % [label_type, stake_hits_taken, stake_hits_to_defeat])
			return
		GameManager.register_vampire_kill()
		var bonus_txt := " (GOLPE DEVASTADOR!)" if hit_power > 1 else ""
		GameManager.emit_signal("message_logged", "Vampiro eliminado%s! (Total: %d)" % [bonus_txt, GameManager.vampires_killed])
	queue_free()

func repel_from(origin: Vector2) -> void:
	repel_dir = (global_position - origin).normalized()
	repel_timer = 2.8
	is_evading = false

func _on_player_attack_started(origin: Vector2, attack_direction: Vector2) -> void:
	if not GameManager.is_night or repel_timer > 0.0:
		return
	var offset: Vector2 = global_position - origin
	if offset.length() > 165.0 or offset.length() == 0.0:
		return
	if offset.normalized().dot(attack_direction) < 0.15:
		return
	var dodge_chance: float = 0.52
	match archetype:
		Archetype.BEN_CORTMAN:
			dodge_chance = 0.72
		Archetype.STALKER:
			dodge_chance = 0.68
		Archetype.BRUTE:
			dodge_chance = 0.25
	if randf() >= dodge_chance:
		return
	repel_dir = offset.normalized()
	repel_timer = 0.42
	is_evading = true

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
	_play_character_animation("idle", "south")

func _play_character_animation(action: String, direction: String) -> void:
	var animation_name: String = "%s_%s" % [action, direction]
	if character_sprite.sprite_frames and character_sprite.sprite_frames.has_animation(animation_name):
		if character_sprite.animation != animation_name or not character_sprite.is_playing():
			character_sprite.play(animation_name)

func _direction_name(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "east" if direction.x > 0.0 else "west"
	return "south" if direction.y > 0.0 else "north"

func player_position() -> Vector2:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	return player.global_position if player else global_position + Vector2.DOWN
