extends Node

signal time_updated(is_night: bool, time_left: float, day_number: int)
signal phase_changed(is_night: bool, day_number: int)
signal resources_updated
signal player_health_updated(hp: int, max_hp: int)
signal stamina_updated(stamina: float, max_stamina: float)
signal special_updated(charge: float, max_charge: float, is_active: bool, time_left: float)
signal interact_prompt_changed(prompt_text: String)
signal camera_shake_requested(intensity: float, duration: float)
signal boss_health_updated(hp: int, max_hp: int)
signal player_attack_started(origin: Vector2, direction: Vector2)
signal message_logged(text: String)
signal game_over(survived_days: int)
signal victory

@export var day_duration: float = 40.0
@export var night_duration: float = 45.0
@export var nights_to_survive: int = 3

const MAX_HP_CAP: int = 200

var is_night: bool = false
var current_time: float = 40.0
var day_number: int = 1

var wood: int = 4
var garlic: int = 2
var stakes: int = 3
var medkits: int = 1
var max_hp: int = 100
var hp: int = 100

var special_charge: float = 50.0
var max_special_charge: float = 100.0
var special_duration: float = 8.0
var special_time_left: float = 0.0
var is_special_active: bool = false

var is_game_over: bool = false
var nights_survived: int = 0
var vampires_killed: int = 0
var barricades_repaired: int = 0
var ben_encountered: bool = false
var ben_defeated: bool = false

func _ready() -> void:
	_setup_inputs()
	current_time = day_duration
	emit_signal("resources_updated")
	emit_signal("player_health_updated", hp, max_hp)
	emit_signal("special_updated", special_charge, max_special_charge, is_special_active, special_time_left)

func _setup_inputs() -> void:
	var actions := {
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"sprint": [KEY_SHIFT],
		"interact": [KEY_E],
		"attack": [KEY_SPACE],
		"garlic": [KEY_Q],
		"flashlight": [KEY_F],
		"heal": [KEY_H],
		"special_power": [KEY_R]
	}
	for action_name in actions:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		for keycode in actions[action_name]:
			var ev := InputEventKey.new()
			ev.physical_keycode = keycode
			if not InputMap.action_has_event(action_name, ev):
				InputMap.action_add_event(action_name, ev)

	var mb := InputEventMouseButton.new()
	mb.button_index = MOUSE_BUTTON_LEFT
	if not InputMap.action_has_event("attack", mb):
		InputMap.action_add_event("attack", mb)

	var mb_right := InputEventMouseButton.new()
	mb_right.button_index = MOUSE_BUTTON_RIGHT
	if not InputMap.action_has_event("special_power", mb_right):
		InputMap.action_add_event("special_power", mb_right)

func _process(delta: float) -> void:
	if is_game_over:
		return

	if is_special_active:
		special_time_left = maxf(special_time_left - delta, 0.0)
		if special_time_left <= 0.0:
			is_special_active = false
			special_time_left = 0.0
			emit_signal("message_logged", "O poder especial dissipou.")
		emit_signal("special_updated", special_charge, max_special_charge, is_special_active, special_time_left)

	current_time -= delta
	if current_time <= 0.0:
		_toggle_phase()

	emit_signal("time_updated", is_night, max(current_time, 0.0), day_number)

func _toggle_phase() -> void:
	is_night = not is_night
	if is_night:
		current_time = night_duration
		SoundFX.play_sfx("night_howl")
		request_camera_shake(3.5, 0.35)
		emit_signal("message_logged", "O sol se pôs... 'SAIA, NEVILLE!' — Proteja as entradas!")
	else:
		nights_survived += 1
		day_number += 1
		current_time = day_duration
		SoundFX.play_sfx("dawn_chime")
		if nights_survived >= nights_to_survive and ben_defeated:
			_complete_victory()
			return
		else:
			if max_hp < MAX_HP_CAP:
				max_hp = mini(max_hp + 15, MAX_HP_CAP)
			hp = mini(hp + 20, max_hp)
			emit_signal("player_health_updated", hp, max_hp)
			var next_objective: String = "Ben Cortman já foi derrotado; resista" if ben_defeated else "Derrote Ben Cortman na Noite 3 e sobreviva"
			emit_signal("message_logged", "Amanheceu (Dia %d)! +15 Vida Máx (%d/%d). %s." % [day_number, hp, max_hp, next_objective])
	emit_signal("phase_changed", is_night, day_number)

func mark_ben_encountered() -> void:
	ben_encountered = true
	SoundFX.play_sfx("boss_roar")
	request_camera_shake(6.0, 0.45)

func update_boss_health(current_hp: int, maximum_hp: int) -> void:
	emit_signal("boss_health_updated", current_hp, maximum_hp)

func defeat_ben_cortman() -> void:
	if ben_defeated:
		return
	ben_defeated = true
	request_camera_shake(5.5, 0.4)
	var remaining: int = maxi(nights_to_survive - nights_survived, 0)
	if remaining == 1:
		emit_signal("message_logged", "Ben Cortman foi derrotado! Resista até o amanhecer para vencer!")
	else:
		emit_signal("message_logged", "Ben Cortman foi derrotado! Sobreviva a %d noite(s) para vencer." % remaining)
	if nights_survived >= nights_to_survive:
		_complete_victory()

func _complete_victory() -> void:
	if is_game_over:
		return
	is_game_over = true
	SoundFX.play_sfx("dawn_chime")
	emit_signal("message_logged", "Você derrotou Ben Cortman e sobreviveu a %d noites. Vitória!" % nights_survived)
	emit_signal("victory")

func add_resource(type: String, amount: int = 1) -> void:
	match type:
		"wood": wood += amount
		"garlic": garlic += amount
		"stake": stakes += amount
		"medkit": medkits += amount
		"vitality":
			upgrade_max_hp(amount)
			return
	emit_signal("resources_updated")

func consume_resource(type: String, amount: int = 1) -> bool:
	match type:
		"wood":
			if wood >= amount:
				wood -= amount
				emit_signal("resources_updated")
				return true
		"garlic":
			if garlic >= amount:
				garlic -= amount
				emit_signal("resources_updated")
				return true
		"stake":
			if stakes >= amount:
				stakes -= amount
				emit_signal("resources_updated")
				return true
		"medkit":
			if medkits >= amount:
				medkits -= amount
				emit_signal("resources_updated")
				return true
	return false

func heal_player(amount: int) -> void:
	if is_game_over:
		return
	hp = mini(hp + amount, max_hp)
	emit_signal("player_health_updated", hp, max_hp)

func upgrade_max_hp(amount: int) -> void:
	if is_game_over:
		return
	max_hp = mini(max_hp + amount, MAX_HP_CAP)
	hp = mini(hp + amount, max_hp)
	emit_signal("player_health_updated", hp, max_hp)
	emit_signal("resources_updated")

func add_special_charge(amount: float) -> void:
	if is_game_over or is_special_active:
		return
	var was_ready := special_charge >= max_special_charge
	special_charge = minf(special_charge + amount, max_special_charge)
	emit_signal("special_updated", special_charge, max_special_charge, is_special_active, special_time_left)
	if not was_ready and special_charge >= max_special_charge:
		emit_signal("message_logged", "PODER ESPECIAL PRONTO! Pressione [R] ou [Botão Direito] para atacar 3x mais forte!")

func try_activate_special() -> bool:
	if is_game_over or is_special_active:
		return false
	if special_charge < max_special_charge:
		emit_signal("message_logged", "Poder Especial carregando (%d%%). Acerte infectados ou repare defesas!" % int(special_charge))
		return false
	special_charge = 0.0
	is_special_active = true
	special_time_left = special_duration
	emit_signal("special_updated", special_charge, max_special_charge, is_special_active, special_time_left)
	emit_signal("message_logged", "FÚRIA SOLAR ATIVADA! Golpes causam DANO TRIPLO (3x) por %.0fs sem gastar estacas!" % special_duration)
	return true

func get_stake_damage() -> int:
	return 3 if is_special_active else 1

func damage_player(amount: int) -> void:
	if is_game_over:
		return
	hp = max(hp - amount, 0)
	SoundFX.play_sfx("player_hurt")
	request_camera_shake(5.0, 0.25)
	emit_signal("player_health_updated", hp, max_hp)
	if hp == 0:
		is_game_over = true
		emit_signal("game_over", day_number)

func register_vampire_kill() -> void:
	vampires_killed += 1
	add_special_charge(25.0)
	emit_signal("resources_updated")

func register_barricade_repair() -> void:
	barricades_repaired += 1
	add_special_charge(15.0)

func set_interact_prompt(prompt_text: String) -> void:
	emit_signal("interact_prompt_changed", prompt_text)

func request_camera_shake(intensity: float, duration: float) -> void:
	emit_signal("camera_shake_requested", intensity, duration)

func reset_game() -> void:
	is_night = false
	current_time = day_duration
	day_number = 1
	nights_survived = 0
	vampires_killed = 0
	barricades_repaired = 0
	ben_encountered = false
	ben_defeated = false
	wood = 4
	garlic = 2
	stakes = 3
	medkits = 1
	max_hp = 100
	hp = max_hp
	special_charge = 50.0
	special_time_left = 0.0
	is_special_active = false
	is_game_over = false
	emit_signal("resources_updated")
	emit_signal("player_health_updated", hp, max_hp)
	emit_signal("special_updated", special_charge, max_special_charge, is_special_active, special_time_left)
	emit_signal("interact_prompt_changed", "")
