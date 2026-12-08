extends CanvasLayer

@onready var time_label: Label = $TopBar/TimeLabel
@onready var stats_label: Label = $TopBar/StatsLabel
@onready var special_label: Label = $TopBar/SpecialLabel
@onready var special_bar: ProgressBar = $TopBar/SpecialBar
@onready var health_label: Label = $TopBar/HealthLabel
@onready var health_bar: ProgressBar = $TopBar/HealthBar
@onready var stamina_bar: ProgressBar = $TopBar/StaminaBar
@onready var objective_label: Label = $ObjectiveLabel
@onready var boss_panel: Panel = $BossHealthPanel
@onready var boss_label: Label = $BossHealthPanel/BossLabel
@onready var boss_bar: ProgressBar = $BossHealthPanel/BossBar
@onready var prompt_panel: Panel = $PromptPanel
@onready var prompt_label: Label = $PromptPanel/PromptLabel
@onready var message_label: Label = $BottomPanel/MessageLabel
@onready var game_over_panel: Control = $GameOverPanel
@onready var game_over_title: Label = $GameOverPanel/VBox/TitleLabel
@onready var game_over_summary: Label = $GameOverPanel/VBox/SummaryLabel

func _ready() -> void:
	game_over_panel.visible = false
	boss_panel.visible = false
	prompt_panel.visible = false
	stamina_bar.modulate = Color(0.45, 0.85, 0.95, 1.0)
	health_bar.modulate = Color(0.95, 0.35, 0.38, 1.0)
	special_bar.modulate = Color(1.0, 0.76, 0.18, 1.0)

	GameManager.time_updated.connect(_on_time_updated)
	GameManager.resources_updated.connect(_on_resources_updated)
	GameManager.player_health_updated.connect(_on_health_updated)
	GameManager.stamina_updated.connect(_on_stamina_updated)
	GameManager.special_updated.connect(_on_special_updated)
	GameManager.interact_prompt_changed.connect(_on_interact_prompt_changed)
	GameManager.message_logged.connect(_on_message_logged)
	GameManager.game_over.connect(_on_game_over)
	GameManager.victory.connect(_on_victory)
	GameManager.boss_health_updated.connect(_on_boss_health_updated)

	_on_resources_updated()
	_on_special_updated(GameManager.special_charge, GameManager.max_special_charge, GameManager.is_special_active, GameManager.special_time_left)
	_on_time_updated(GameManager.is_night, GameManager.current_time, GameManager.day_number)
	message_label.text = "Objetivo: sobreviva a %d noites; Ben Cortman aparece na noite 3." % GameManager.nights_to_survive

func _on_time_updated(is_night: bool, time_left: float, day_number: int) -> void:
	var phase := "NOITE — PROTEJA A CASA!" if is_night else "DIA — EXPLORE A RUA CIMARRON"
	time_label.text = "Dia %d  |  %s  |  %02ds" % [day_number, phase, int(ceil(time_left))]
	var ben_hits_needed: int = 3 + GameManager.nights_survived
	var boss_objective: String = "Ben Cortman chega na noite 3" if not GameManager.ben_encountered else "Derrote Ben Cortman (%d pts)" % ben_hits_needed
	if GameManager.ben_defeated:
		boss_objective = "Ben Cortman derrotado"
	objective_label.text = "OBJETIVO: sobreviva a %d noites e %s. Progresso: %d/%d" % [
		GameManager.nights_to_survive, boss_objective, GameManager.nights_survived, GameManager.nights_to_survive
	]

func _on_special_updated(charge: float, max_charge: float, is_active: bool, time_left: float) -> void:
	special_bar.max_value = max_charge
	if is_active:
		special_bar.value = (time_left / GameManager.special_duration) * max_charge
		special_bar.modulate = Color(1.0, 0.45, 0.12, 1.0)
		special_label.text = "FÚRIA SOLAR ATIVA: %.1fs (DANO 3x!)" % time_left
	elif charge >= max_charge:
		special_bar.value = max_charge
		special_bar.modulate = Color(1.0, 0.92, 0.25, 1.0)
		special_label.text = "PODER ESPECIAL [R]: PRONTO! (100%)"
	else:
		special_bar.value = charge
		special_bar.modulate = Color(0.95, 0.72, 0.22, 1.0)
		special_label.text = "PODER ESPECIAL [R]: %d%%" % int(charge)

func _on_boss_health_updated(current_hp: int, maximum_hp: int) -> void:
	boss_panel.visible = true
	boss_bar.max_value = maximum_hp
	boss_bar.value = current_hp
	boss_label.text = "BEN CORTMAN — DERROTADO" if current_hp <= 0 else "BEN CORTMAN — %d/%d" % [current_hp, maximum_hp]

func _on_resources_updated() -> void:
	stats_label.text = "Madeira: %d  |  Alho: %d  |  Estacas: %d  |  Soro [H]: %d  |  Abates: %d" % [
		GameManager.wood, GameManager.garlic, GameManager.stakes, GameManager.medkits, GameManager.vampires_killed
	]
	_on_health_updated(GameManager.hp, GameManager.max_hp)

func _on_health_updated(current_hp: int, maximum_hp: int) -> void:
	health_label.text = "VIDA %d/%d" % [current_hp, maximum_hp]
	health_bar.max_value = maximum_hp
	health_bar.value = current_hp

func _on_stamina_updated(current_stamina: float, maximum_stamina: float) -> void:
	stamina_bar.max_value = maximum_stamina
	stamina_bar.value = current_stamina

func _on_interact_prompt_changed(prompt_text: String) -> void:
	prompt_panel.visible = not prompt_text.is_empty()
	prompt_label.text = prompt_text

func _on_message_logged(text: String) -> void:
	message_label.text = text

func _on_game_over(survived_days: int) -> void:
	game_over_panel.visible = true
	game_over_title.text = "FIM DE JOGO"
	game_over_summary.text = "Robert Neville resistiu até o Dia %d na Rua Cimarron.\nNoites sobrevividas: %d  |  Infectados eliminados: %d  |  Reparos: %d" % [
		survived_days, GameManager.nights_survived, GameManager.vampires_killed, GameManager.barricades_repaired
	]

func _on_victory() -> void:
	game_over_panel.visible = true
	game_over_title.text = "VITÓRIA"
	game_over_summary.text = "Ben Cortman foi derrotado e você sobreviveu a %d noites na Rua Cimarron!\nInfectados eliminados: %d  |  Reparos realizados: %d" % [
		GameManager.nights_survived, GameManager.vampires_killed, GameManager.barricades_repaired
	]

func _on_restart_button_pressed() -> void:
	GameManager.reset_game()
	get_tree().reload_current_scene()
