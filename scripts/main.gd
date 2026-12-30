extends Control
## Hauptcontroller für "Mucki – Das Chaos-Shetty" (Reigns-Klon für Godot 4.8).

const SAVE_PATH := "user://mucki_save.cfg"
const RUN_SAVE_PATH := "user://mucki_run.cfg"
const MAX_HIGHSCORES := 5
const DAYS_PER_SEASON := 7
const CARD_SIZE := Vector2(540.0, 710.0)
const BACK_CARD_OFFSET := Vector2(0.0, 20.0)
const BACK_CARD_SCALE := 0.94

const SEASON_TINTS := {
	"Frühling": Color("F4F8EA"),
	"Sommer": Color("FFF4DC"),
	"Herbst": Color("F4DEC6"),
	"Winter": Color("DFEBF5"),
}

const SEASON_PARTICLES := {
	"Frühling": {"tex": "leaf", "color": Color(0.99, 0.82, 0.84, 0.78), "gravity": Vector2(18, 28), "vel_min": 22.0, "vel_max": 48.0, "scale_min": 0.24, "scale_max": 0.42, "amount": 18},
	"Sommer": {"tex": "soft", "color": Color(1.0, 0.94, 0.68, 0.55), "gravity": Vector2(6, -10), "vel_min": 10.0, "vel_max": 26.0, "scale_min": 0.14, "scale_max": 0.3, "amount": 22},
	"Herbst": {"tex": "leaf", "color": Color(0.86, 0.48, 0.22, 0.82), "gravity": Vector2(24, 42), "vel_min": 26.0, "vel_max": 58.0, "scale_min": 0.26, "scale_max": 0.48, "amount": 20},
	"Winter": {"tex": "soft", "color": Color(0.98, 0.99, 1.0, 0.85), "gravity": Vector2(10, 48), "vel_min": 24.0, "vel_max": 52.0, "scale_min": 0.14, "scale_max": 0.32, "amount": 30},
}

const STAT_ICON_PATHS := {
	EventData.STAT_HEALTH: "res://assets/icons/stat_health.svg",
	EventData.STAT_MONEY: "res://assets/icons/stat_money.svg",
	EventData.STAT_TEAM: "res://assets/icons/stat_team.svg",
	EventData.STAT_REP: "res://assets/icons/stat_rep.svg",
}

const BACKDROP_PATH := "res://assets/bg/stable_bg.jpg"
const PARTICLE_SOFT_PATH := "res://assets/icons/particle_soft.svg"
const PARTICLE_LEAF_PATH := "res://assets/icons/particle_leaf.svg"

enum GameState { TITLE, PLAYING, RESOLVING, GAME_OVER }

@onready var bg_artwork: TextureRect = $BgArtwork
@onready var seasonal_particles: CPUParticles2D = $SeasonalParticles
@onready var danger_vignette: TextureRect = $DangerVignette
@onready var sound_fx: SoundFX = $SoundFX
@onready var stats_row: HBoxContainer = $RootLayout/TopBar/StatsMargin/TopBarHBox/StatsRow
@onready var settings_button: TextureButton = $RootLayout/TopBar/StatsMargin/TopBarHBox/SettingsWrap/SettingsButton
@onready var day_label: Label = $RootLayout/InfoRow/DayPill/DayLabel
@onready var mood_pill: PanelContainer = $RootLayout/InfoRow/MoodPill
@onready var mood_label: Label = $RootLayout/InfoRow/MoodPill/MoodLabel
@onready var best_label: Label = $RootLayout/InfoRow/BestPill/BestLabel
@onready var deck_area: Control = $RootLayout/DeckArea
@onready var back_card: Panel = $RootLayout/DeckArea/BackCard
@onready var active_card: EventCard = $RootLayout/DeckArea/ActiveCard
@onready var toast_banner: PanelContainer = $RootLayout/DeckArea/ToastBanner
@onready var toast_label: Label = $RootLayout/DeckArea/ToastBanner/ToastLabel
@onready var left_hint_btn: Button = $RootLayout/BottomHints/HintsRow/LeftHintBtn
@onready var right_hint_btn: Button = $RootLayout/BottomHints/HintsRow/RightHintBtn
@onready var title_overlay: Control = $TitleOverlay
@onready var title_portrait: TextureRect = $TitleOverlay/Center/TitleCard/Margin/VBox/PortraitBadge/TitlePortrait
@onready var farm_name_input: LineEdit = $TitleOverlay/Center/TitleCard/Margin/VBox/FarmNameRow/FarmNameInput
@onready var farm_random_btn: Button = $TitleOverlay/Center/TitleCard/Margin/VBox/FarmNameRow/FarmRandomBtn
@onready var title_best_label: Label = $TitleOverlay/Center/TitleCard/Margin/VBox/TitleBestLabel
@onready var play_button: Button = $TitleOverlay/Center/TitleCard/Margin/VBox/PlayButton
@onready var title_load_button: Button = $TitleOverlay/Center/TitleCard/Margin/VBox/TitleActionsRow/TitleLoadButton
@onready var title_album_button: Button = $TitleOverlay/Center/TitleCard/Margin/VBox/TitleActionsRow/TitleAlbumButton
@onready var title_highscore_button: Button = $TitleOverlay/Center/TitleCard/Margin/VBox/TitleActionsRow/TitleHighscoreButton
@onready var gameover_overlay: Control = $GameOverOverlay
@onready var gameover_icon_wrap: Panel = $GameOverOverlay/Center/GameOverCard/Margin/VBox/StatIconWrap
@onready var gameover_stat_icon: TextureRect = $GameOverOverlay/Center/GameOverCard/Margin/VBox/StatIconWrap/GameOverStatIcon
@onready var gameover_reason_panel: PanelContainer = $GameOverOverlay/Center/GameOverCard/Margin/VBox/ReasonBadge
@onready var gameover_reason_badge: Label = $GameOverOverlay/Center/GameOverCard/Margin/VBox/ReasonBadge/ReasonLabel
@onready var gameover_title: Label = $GameOverOverlay/Center/GameOverCard/Margin/VBox/GameOverTitle
@onready var gameover_text: Label = $GameOverOverlay/Center/GameOverCard/Margin/VBox/GameOverText
@onready var gameover_score: Label = $GameOverOverlay/Center/GameOverCard/Margin/VBox/ScoreLabel
@onready var gameover_record_badge: Label = $GameOverOverlay/Center/GameOverCard/Margin/VBox/RecordBadge
@onready var gameover_endings_label: Label = $GameOverOverlay/Center/GameOverCard/Margin/VBox/EndingsLabel
@onready var retry_button: Button = $GameOverOverlay/Center/GameOverCard/Margin/VBox/RetryRow/RetryButton
@onready var go_progress_button: Button = $GameOverOverlay/Center/GameOverCard/Margin/VBox/RetryRow/GoProgressButton
@onready var go_highscore_button: Button = $GameOverOverlay/Center/GameOverCard/Margin/VBox/RetryRow/GoHighscoreButton

# Einstellungs-Overlay
@onready var settings_overlay: Control = $SettingsOverlay
@onready var settings_farm_input: LineEdit = $SettingsOverlay/Center/SettingsCard/Margin/VBox/SettingsFarmRow/SettingsFarmInput
@onready var settings_farm_random_btn: Button = $SettingsOverlay/Center/SettingsCard/Margin/VBox/SettingsFarmRow/SettingsFarmRandomBtn
@onready var sound_toggle_btn: Button = $SettingsOverlay/Center/SettingsCard/Margin/VBox/SoundRow/SoundToggleBtn
@onready var volume_label: Label = $SettingsOverlay/Center/SettingsCard/Margin/VBox/VolumeRow/VolumeValueLabel
@onready var volume_slider: HSlider = $SettingsOverlay/Center/SettingsCard/Margin/VBox/VolumeSlider
@onready var save_status_label: Label = $SettingsOverlay/Center/SettingsCard/Margin/VBox/SaveStatusLabel
@onready var save_game_btn: Button = $SettingsOverlay/Center/SettingsCard/Margin/VBox/SaveLoadRow/SaveGameBtn
@onready var load_game_btn: Button = $SettingsOverlay/Center/SettingsCard/Margin/VBox/SaveLoadRow/LoadGameBtn
@onready var settings_progress_btn: Button = $SettingsOverlay/Center/SettingsCard/Margin/VBox/SettingsProgressBtn
@onready var settings_album_btn: Button = $SettingsOverlay/Center/SettingsCard/Margin/VBox/SettingsAlbumBtn
@onready var settings_highscore_btn: Button = $SettingsOverlay/Center/SettingsCard/Margin/VBox/SettingsHighscoreBtn
@onready var settings_restart_btn: Button = $SettingsOverlay/Center/SettingsCard/Margin/VBox/SettingsRestartBtn
@onready var settings_close_btn: Button = $SettingsOverlay/Center/SettingsCard/Margin/VBox/SettingsCloseBtn

# Highscore-Overlay
@onready var highscore_overlay: Control = $HighscoreOverlay
@onready var highscore_list: VBoxContainer = $HighscoreOverlay/Center/HighscoreCard/Margin/VBox/HighscoreList
@onready var story_endings_list: VBoxContainer = $HighscoreOverlay/Center/HighscoreCard/Margin/VBox/StoryEndingsList
@onready var highscore_endings_label: Label = $HighscoreOverlay/Center/HighscoreCard/Margin/VBox/HighscoreEndingsLabel
@onready var highscore_close_btn: Button = $HighscoreOverlay/Center/HighscoreCard/Margin/VBox/HighscoreCloseBtn

# Stimmungs-Overlay
@onready var mood_overlay: Control = $MoodOverlay
@onready var mood_list: VBoxContainer = $MoodOverlay/Center/MoodCard/Margin/VBox/MoodList
@onready var mood_close_btn: Button = $MoodOverlay/Center/MoodCard/Margin/VBox/MoodCloseBtn

# Status-Überblick-Overlay
@onready var status_overlay: Control = $StatusOverlay
@onready var status_title: Label = $StatusOverlay/Center/StatusCard/Margin/VBox/StatusTitle
@onready var status_bars_list: VBoxContainer = $StatusOverlay/Center/StatusCard/Margin/VBox/StatusBarsList
@onready var status_tips_label: Label = $StatusOverlay/Center/StatusCard/Margin/VBox/TipsBox/TipsLabel
@onready var status_close_btn: Button = $StatusOverlay/Center/StatusCard/Margin/VBox/StatusCloseBtn

# Stall-Album-Overlay
@onready var album_overlay: Control = $AlbumOverlay
@onready var album_progress_label: Label = $AlbumOverlay/Center/AlbumCard/Margin/VBox/AlbumProgressLabel
@onready var album_scroll: ScrollContainer = $AlbumOverlay/Center/AlbumCard/Margin/VBox/AlbumScroll
@onready var album_grid: GridContainer = $AlbumOverlay/Center/AlbumCard/Margin/VBox/AlbumScroll/AlbumGrid
@onready var album_tip_box: PanelContainer = $AlbumOverlay/Center/AlbumCard/Margin/VBox/AlbumTipBox
@onready var album_tip_title: Label = $AlbumOverlay/Center/AlbumCard/Margin/VBox/AlbumTipBox/Margin/VBox/AlbumTipTitle
@onready var album_tip_text: Label = $AlbumOverlay/Center/AlbumCard/Margin/VBox/AlbumTipBox/Margin/VBox/AlbumTipText
@onready var album_close_btn: Button = $AlbumOverlay/Center/AlbumCard/Margin/VBox/AlbumCloseBtn

# Fortschritts-/Freigeschaltet-Übersicht
@onready var progress_overlay: Control = $ProgressOverlay
@onready var progress_summary_label: Label = $ProgressOverlay/Center/ProgressCard/Margin/VBox/ProgressSummaryLabel
@onready var progress_scroll: ScrollContainer = $ProgressOverlay/Center/ProgressCard/Margin/VBox/ProgressScroll
@onready var progress_sections: VBoxContainer = $ProgressOverlay/Center/ProgressCard/Margin/VBox/ProgressScroll/ProgressSections
@onready var progress_close_btn: Button = $ProgressOverlay/Center/ProgressCard/Margin/VBox/ProgressCloseBtn

var _state: GameState = GameState.TITLE
var _stat_meters := {}
var _stats := {}
var _icon_textures := {}
var _portrait_textures := {}
var _silhouette_textures := {}
var _particle_soft_tex: Texture2D
var _particle_leaf_tex: Texture2D

var _all_cards: Array[Dictionary] = []
var _cards_by_id := {}
var _intros_by_id := {}
var _milestones := {}
var _deck_bag: Array[Dictionary] = []
var _followup_queue: Array[Dictionary] = []
var _recent_crisis_day := {}
var _last_card_id: String = ""
var _last_speaker: String = ""
var _current_card: Dictionary = {}

var _day: int = 1
var _season_offset: int = 0
var _farm_name: String = "Ponyhof Sonnenschein"
var _best_days: int = 0
var _highscores: Array[Dictionary] = []
var _unlocked_endings: Array[String] = []
var _unlocked_chars: Array[String] = ["mucki"]
var _pending_unlock_queue: Array[String] = []
var _selected_album_char: String = ""
var _album_press_pos: Vector2 = Vector2.ZERO
var _return_to_settings_from_album: bool = false
var _return_to_settings_from_progress: bool = false
var _sound_enabled: bool = true
var _sound_volume: float = 0.8
var _card_rest_pos: Vector2 = Vector2.ZERO
var _fit_scale: float = 1.0
var _current_season_applied: String = ""
var _current_mood: String = EventData.MOOD_FRECH
var _mood_days_left: int = 4
var _danger_pulse_time: float = 0.0
var _has_danger: bool = false
var _nudge_shown: bool = false
var _family_arc_offered: bool = false
var _showing_result_card: bool = false
var _skip_day_increment: bool = false
var _toast_tween: Tween
var _return_to_settings_from_hs: bool = false


func _ready() -> void:
	randomize()
	_load_assets()
	_load_save()
	_build_card_database()
	_setup_stat_meters()
	_connect_signals()
	_setup_scroll_container(progress_scroll)
	_setup_scroll_container(album_scroll)

	title_portrait.texture = _portrait_textures.get("mucki")
	_sync_farm_name_ui()
	_sync_sound_ui()
	_update_title_best()
	_update_save_buttons()
	_set_mood(EventData.MOOD_FRECH)
	_layout_deck()

	toast_banner.modulate.a = 0.0
	toast_banner.visible = false
	settings_overlay.visible = false
	highscore_overlay.visible = false
	mood_overlay.visible = false
	status_overlay.visible = false
	album_overlay.visible = false
	progress_overlay.visible = false

	var preview_card: Dictionary = EventData.get_intro_cards()[0]
	active_card.load_card(preview_card, _portrait_textures.get(str(preview_card.get("portrait", "mucki"))))
	active_card.interactable = false
	_update_hint_buttons(preview_card)

	title_overlay.visible = true
	gameover_overlay.visible = false
	danger_vignette.modulate.a = 0.0
	_apply_season_atmosphere(EventData.SEASONS[0], false)


func _process(delta: float) -> void:
	var modal_open := _any_modal_open()
	if _state == GameState.PLAYING and _has_danger and not modal_open:
		_danger_pulse_time += delta * 3.6
		var pulse := 0.5 + 0.5 * sin(_danger_pulse_time)
		danger_vignette.modulate.a = 0.14 + pulse * 0.24
	else:
		danger_vignette.modulate.a = lerpf(danger_vignette.modulate.a, 0.0, minf(1.0, delta * 5.0))


func _any_modal_open() -> bool:
	return settings_overlay.visible or highscore_overlay.visible or mood_overlay.visible or status_overlay.visible or album_overlay.visible or progress_overlay.visible


func _load_assets() -> void:
	for key in STAT_ICON_PATHS.keys():
		_icon_textures[key] = load(STAT_ICON_PATHS[key]) as Texture2D

	for portrait_key in EventData.PORTRAIT_PATHS.keys():
		var path: String = EventData.PORTRAIT_PATHS[portrait_key]
		if ResourceLoader.exists(path):
			_portrait_textures[portrait_key] = load(path) as Texture2D

	for sil_key in EventData.SILHOUETTE_PATHS.keys():
		var spath: String = EventData.SILHOUETTE_PATHS[sil_key]
		if ResourceLoader.exists(spath):
			_silhouette_textures[sil_key] = load(spath) as Texture2D

	_particle_soft_tex = load(PARTICLE_SOFT_PATH) as Texture2D
	_particle_leaf_tex = load(PARTICLE_LEAF_PATH) as Texture2D

	if ResourceLoader.exists(BACKDROP_PATH):
		bg_artwork.texture = load(BACKDROP_PATH) as Texture2D


func _build_card_database() -> void:
	_all_cards = EventData.get_all_cards()
	_milestones = EventData.get_milestone_cards()
	_cards_by_id.clear()
	for card in _all_cards:
		_cards_by_id[str(card["id"])] = card
	_intros_by_id.clear()
	for intro in EventData.get_intro_cards():
		_intros_by_id[str(intro["id"])] = intro
	for day_key in _milestones.keys():
		var mc: Dictionary = _milestones[day_key]
		_cards_by_id[str(mc["id"])] = mc


func _setup_stat_meters() -> void:
	var meter_scene := load("res://scenes/StatMeter.tscn") as PackedScene
	for child in stats_row.get_children():
		child.queue_free()
	_stat_meters.clear()

	for key in EventData.STAT_ORDER:
		var meter := meter_scene.instantiate() as StatMeter
		stats_row.add_child(meter)
		meter.setup(key, EventData.STAT_LABELS[key], _icon_textures[key], _particle_soft_tex)
		meter.set_value(50.0, false)
		meter.gui_input.connect(_on_status_bar_gui_input)
		_stat_meters[key] = meter


func _connect_signals() -> void:
	deck_area.resized.connect(_layout_deck)
	active_card.preview_changed.connect(_on_card_preview_changed)
	active_card.drag_progress_changed.connect(_on_card_drag_progress)
	active_card.swiped.connect(_on_card_swiped)

	settings_button.pressed.connect(_open_settings)
	play_button.pressed.connect(_start_new_game)
	farm_random_btn.pressed.connect(_randomize_farm_name)
	farm_name_input.text_changed.connect(_on_farm_name_changed)
	settings_farm_random_btn.pressed.connect(_randomize_farm_name)
	settings_farm_input.text_changed.connect(_on_farm_name_changed)
	title_load_button.pressed.connect(_load_run_state)
	title_album_button.pressed.connect(func() -> void: _open_album(false))
	title_highscore_button.pressed.connect(func() -> void: _open_highscores(false))
	retry_button.pressed.connect(_start_new_game)
	go_progress_button.pressed.connect(func() -> void: _open_progress(false))
	go_highscore_button.pressed.connect(func() -> void: _open_highscores(false))

	left_hint_btn.pressed.connect(func() -> void: _trigger_button_choice(-1))
	right_hint_btn.pressed.connect(func() -> void: _trigger_button_choice(1))

	# Settings-Aktionen
	sound_toggle_btn.pressed.connect(_toggle_sound)
	volume_slider.value_changed.connect(_on_volume_changed)
	volume_slider.drag_ended.connect(_on_volume_drag_ended)
	save_game_btn.pressed.connect(_save_run_state)
	load_game_btn.pressed.connect(_load_run_state)
	settings_progress_btn.pressed.connect(func() -> void: _open_progress(true))
	settings_album_btn.pressed.connect(func() -> void: _open_album(true))
	settings_highscore_btn.pressed.connect(func() -> void: _open_highscores(true))
	settings_restart_btn.pressed.connect(_on_settings_restart)
	settings_close_btn.pressed.connect(_close_settings)

	# Highscore-Aktionen
	highscore_close_btn.pressed.connect(_close_highscores)

	# Stimmung & Statusleiste klickbar
	stats_row.gui_input.connect(_on_status_bar_gui_input)
	mood_pill.gui_input.connect(_on_mood_pill_gui_input)
	mood_close_btn.pressed.connect(_close_mood_overlay)
	status_close_btn.pressed.connect(_close_status_overlay)
	album_close_btn.pressed.connect(_close_album)
	progress_close_btn.pressed.connect(_close_progress)


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		if ke.keycode == KEY_ESCAPE:
			if progress_overlay.visible:
				_close_progress()
			elif album_overlay.visible:
				_close_album()
			elif status_overlay.visible:
				_close_status_overlay()
			elif mood_overlay.visible:
				_close_mood_overlay()
			elif highscore_overlay.visible:
				_close_highscores()
			elif settings_overlay.visible:
				_close_settings()
			return
		if _any_modal_open():
			return
		if _state != GameState.PLAYING or not active_card.interactable:
			return
		if ke.keycode == KEY_LEFT or ke.keycode == KEY_A:
			_trigger_button_choice(-1)
		elif ke.keycode == KEY_RIGHT or ke.keycode == KEY_D:
			_trigger_button_choice(1)
		elif _showing_result_card and (ke.keycode == KEY_SPACE or ke.keycode == KEY_ENTER):
			_trigger_button_choice(1)


func _layout_deck() -> void:
	var area_size := deck_area.size
	if area_size.x <= 1.0 or area_size.y <= 1.0:
		return

	var fit_scale := minf(1.0, minf((area_size.x - 40.0) / CARD_SIZE.x, (area_size.y - 36.0) / CARD_SIZE.y))
	_fit_scale = maxf(0.6, fit_scale)

	var center := (area_size - CARD_SIZE) * 0.5
	_card_rest_pos = center

	active_card.size = CARD_SIZE
	active_card.set_rest_position(_card_rest_pos)
	active_card.set_base_scale(_fit_scale)

	back_card.size = CARD_SIZE
	back_card.pivot_offset = CARD_SIZE * 0.5
	back_card.position = _card_rest_pos + BACK_CARD_OFFSET * _fit_scale
	back_card.scale = Vector2(BACK_CARD_SCALE * _fit_scale, BACK_CARD_SCALE * _fit_scale)


# --- Einstellungen, Speichern/Laden & Highscore-Liste ---

func _open_settings() -> void:
	sound_fx.play("tick")
	_sync_farm_name_ui()
	_sync_sound_ui()
	_update_save_buttons()
	var total_unlocked := _unlocked_chars.size() + _unlocked_endings.size()
	var total_all := EventData.CHARACTER_ORDER.size() + EventData.TOTAL_ENDINGS
	settings_progress_btn.text = "Freigeschaltet (%d / %d)" % [total_unlocked, total_all]
	settings_album_btn.text = "Stall-Album (%d / %d)" % [_unlocked_chars.size(), EventData.CHARACTER_ORDER.size()]
	active_card.interactable = false
	settings_overlay.visible = true
	highscore_overlay.visible = false


func _on_farm_name_changed(new_text: String) -> void:
	var cleaned := new_text.strip_edges()
	if cleaned != "":
		_farm_name = cleaned
	else:
		_farm_name = EventData.FARM_NAMES[0]
	if farm_name_input.text != new_text:
		farm_name_input.text = new_text
	if settings_farm_input.text != new_text:
		settings_farm_input.text = new_text
	_save_data()


func _randomize_farm_name() -> void:
	sound_fx.play("tick")
	var pool: Array[String] = []
	for n in EventData.FARM_NAMES:
		if n != _farm_name:
			pool.append(n)
	_farm_name = pool[randi() % pool.size()]
	_sync_farm_name_ui()
	_save_data()


func _sync_farm_name_ui() -> void:
	farm_name_input.text = _farm_name
	settings_farm_input.text = _farm_name


func _close_settings() -> void:
	sound_fx.play("tick")
	settings_overlay.visible = false
	if _state == GameState.PLAYING and not highscore_overlay.visible:
		active_card.interactable = true


func _on_settings_restart() -> void:
	settings_overlay.visible = false
	highscore_overlay.visible = false
	mood_overlay.visible = false
	status_overlay.visible = false
	album_overlay.visible = false
	progress_overlay.visible = false
	_start_new_game()


func _open_highscores(from_settings: bool) -> void:
	sound_fx.play("tick")
	_return_to_settings_from_hs = from_settings
	if from_settings:
		settings_overlay.visible = false
	active_card.interactable = false
	_rebuild_highscore_list()
	highscore_overlay.visible = true


func _close_highscores() -> void:
	sound_fx.play("tick")
	highscore_overlay.visible = false
	if _return_to_settings_from_hs:
		_return_to_settings_from_hs = false
		_update_save_buttons()
		settings_overlay.visible = true
	elif _state == GameState.PLAYING:
		active_card.interactable = true


# --- Stimmungs-Hinweis & Status-Überblick ---

func _on_mood_pill_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_open_mood_overlay()


func _open_mood_overlay() -> void:
	if _any_modal_open() or _state == GameState.TITLE:
		return
	sound_fx.play("tick")
	active_card.interactable = false
	_rebuild_mood_list()
	mood_overlay.visible = true


func _close_mood_overlay() -> void:
	sound_fx.play("tick")
	mood_overlay.visible = false
	if _state == GameState.PLAYING and not _any_modal_open():
		active_card.interactable = true


func _rebuild_mood_list() -> void:
	for child in mood_list.get_children():
		child.queue_free()

	for m_key in EventData.MOOD_ORDER:
		var info: Dictionary = EventData.MOOD_INFO[m_key]
		var is_active := (m_key == _current_mood)

		var panel := PanelContainer.new()
		var st := StyleBoxFlat.new()
		var base_col: Color = info["color"]
		st.bg_color = base_col.lightened(0.68) if is_active else Color("F2E6CE")
		st.border_color = base_col if is_active else Color("C8AE8C")
		st.border_width_left = 6
		st.border_width_top = 2 if is_active else 1
		st.border_width_right = 2 if is_active else 1
		st.border_width_bottom = 2 if is_active else 1
		st.corner_radius_top_left = 14
		st.corner_radius_top_right = 14
		st.corner_radius_bottom_right = 14
		st.corner_radius_bottom_left = 14
		st.content_margin_left = 14.0
		st.content_margin_top = 10.0
		st.content_margin_right = 14.0
		st.content_margin_bottom = 10.0
		panel.add_theme_stylebox_override("panel", st)

		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 3)
		panel.add_child(vbox)

		var title := Label.new()
		title.text = str(info["label"]) + ("  (AKTUELL)" if is_active else "")
		title.add_theme_font_size_override("font_size", 23)
		title.add_theme_color_override("font_color", base_col.darkened(0.28))
		vbox.add_child(title)

		var desc := Label.new()
		desc.text = str(info.get("desc", ""))
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_size_override("font_size", 21)
		desc.add_theme_color_override("font_color", Color("4A2E1A"))
		vbox.add_child(desc)

		mood_list.add_child(panel)


func _on_status_bar_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_open_status_overlay()


func _open_status_overlay() -> void:
	if _any_modal_open() or _state == GameState.TITLE:
		return
	sound_fx.play("tick")
	active_card.interactable = false
	_rebuild_status_overview()
	status_overlay.visible = true


func _close_status_overlay() -> void:
	sound_fx.play("tick")
	status_overlay.visible = false
	if _state == GameState.PLAYING and not _any_modal_open():
		active_card.interactable = true


# --- Stall-Album & Charakter-Freischaltung ---

func _setup_scroll_container(sc: ScrollContainer) -> void:
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	sc.follow_focus = false
	var vbar := sc.get_v_scroll_bar()
	if vbar != null:
		vbar.custom_minimum_size.x = 14.0
		var track := StyleBoxFlat.new()
		track.bg_color = Color("E5D6BC")
		track.corner_radius_top_left = 7
		track.corner_radius_top_right = 7
		track.corner_radius_bottom_right = 7
		track.corner_radius_bottom_left = 7
		var grabber := StyleBoxFlat.new()
		grabber.bg_color = Color("A67A4D")
		grabber.corner_radius_top_left = 7
		grabber.corner_radius_top_right = 7
		grabber.corner_radius_bottom_right = 7
		grabber.corner_radius_bottom_left = 7
		var grabber_hi := StyleBoxFlat.new()
		grabber_hi.bg_color = Color("875D34")
		grabber_hi.corner_radius_top_left = 7
		grabber_hi.corner_radius_top_right = 7
		grabber_hi.corner_radius_bottom_right = 7
		grabber_hi.corner_radius_bottom_left = 7
		vbar.add_theme_stylebox_override("scroll", track)
		vbar.add_theme_stylebox_override("grabber", grabber)
		vbar.add_theme_stylebox_override("grabber_highlight", grabber_hi)
		vbar.add_theme_stylebox_override("grabber_pressed", grabber_hi)
	sc.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseMotion:
			var mm := ev as InputEventMouseMotion
			if mm.device != InputEvent.DEVICE_ID_EMULATION and (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
				sc.scroll_vertical = maxi(0, sc.scroll_vertical - roundi(mm.relative.y))
	)


func _open_album(from_settings: bool) -> void:
	sound_fx.play("tick")
	_return_to_settings_from_album = from_settings
	_selected_album_char = ""
	if from_settings:
		settings_overlay.visible = false
	active_card.interactable = false
	_rebuild_album_grid()
	_update_album_tip_box()
	album_scroll.scroll_vertical = 0
	album_overlay.visible = true


func _close_album() -> void:
	sound_fx.play("tick")
	album_overlay.visible = false
	if _return_to_settings_from_album:
		_return_to_settings_from_album = false
		_update_save_buttons()
		var tu := _unlocked_chars.size() + _unlocked_endings.size()
		var ta := EventData.CHARACTER_ORDER.size() + EventData.TOTAL_ENDINGS
		settings_progress_btn.text = "Freigeschaltet (%d / %d)" % [tu, ta]
		settings_album_btn.text = "Stall-Album (%d / %d)" % [_unlocked_chars.size(), EventData.CHARACTER_ORDER.size()]
		settings_overlay.visible = true
	elif _state == GameState.PLAYING and not _any_modal_open():
		active_card.interactable = true


# --- Gesamt-Fortschritts-Übersicht ---

func _open_progress(from_settings: bool) -> void:
	sound_fx.play("tick")
	_return_to_settings_from_progress = from_settings
	if from_settings:
		settings_overlay.visible = false
	active_card.interactable = false
	_rebuild_progress_sections()
	progress_scroll.scroll_vertical = 0
	progress_overlay.visible = true


func _close_progress() -> void:
	sound_fx.play("tick")
	progress_overlay.visible = false
	if _return_to_settings_from_progress:
		_return_to_settings_from_progress = false
		_update_save_buttons()
		var total_unlocked := _unlocked_chars.size() + _unlocked_endings.size()
		var total_all := EventData.CHARACTER_ORDER.size() + EventData.TOTAL_ENDINGS
		settings_progress_btn.text = "Freigeschaltet (%d / %d)" % [total_unlocked, total_all]
		settings_overlay.visible = true
	elif _state == GameState.PLAYING and not _any_modal_open():
		active_card.interactable = true


func _rebuild_progress_sections() -> void:
	for child in progress_sections.get_children():
		child.queue_free()

	var total_unlocked := _unlocked_chars.size() + _unlocked_endings.size()
	var total_all := EventData.CHARACTER_ORDER.size() + EventData.TOTAL_ENDINGS
	var word := "Tag" if _best_days == 1 else "Tage"
	progress_summary_label.text = "Gesamt: %d / %d  -  Rekord: %d %s" % [total_unlocked, total_all, _best_days, word]

	# 1. Charaktere & Tiere
	_add_progress_header("CHARAKTERE & TIERE (%d / %d)" % [_unlocked_chars.size(), EventData.CHARACTER_ORDER.size()])
	var char_grid := GridContainer.new()
	char_grid.columns = 2
	char_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	char_grid.add_theme_constant_override("h_separation", 10)
	char_grid.add_theme_constant_override("v_separation", 10)
	progress_sections.add_child(char_grid)

	for char_id in EventData.CHARACTER_ORDER:
		var info: Dictionary = EventData.CHARACTERS[char_id]
		var unlocked: bool = _unlocked_chars.has(char_id)
		var txt := str(info["name"]) if unlocked else "???"
		var sub := str(info.get("role", "")) if unlocked else _get_unlock_badge_text(info)
		char_grid.add_child(_make_progress_chip(txt, sub, unlocked, Color("C49A3E")))

	# 2. Feste Story-Enden
	var story_count := 0
	for eid in EventData.STORY_ENDINGS.keys():
		if _unlocked_endings.has(eid):
			story_count += 1
	_add_progress_header("FESTE STORY-ENDEN (%d / %d)" % [story_count, EventData.STORY_ENDINGS.size()])
	for eid in EventData.STORY_ENDINGS.keys():
		var info: Dictionary = EventData.STORY_ENDINGS[eid]
		var unlocked: bool = _unlocked_endings.has(eid)
		var title_txt := str(info["title"]) if unlocked else "??? (Story-Ende)"
		var sub_txt := "Freigeschaltet" if unlocked else str(info.get("hint", ""))
		progress_sections.add_child(_make_progress_chip(title_txt, sub_txt, unlocked, Color("3E7C47")))

	# 3. Chaos- / Balance-Enden (0 oder 100)
	var chaos_unlocked := 0
	for sk in EventData.STAT_ORDER:
		if _unlocked_endings.has("%s_low" % sk):
			chaos_unlocked += 1
		if _unlocked_endings.has("%s_high" % sk):
			chaos_unlocked += 1
	_add_progress_header("CHAOS-ENDEN (%d / 8)" % chaos_unlocked)
	var chaos_grid := GridContainer.new()
	chaos_grid.columns = 2
	chaos_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chaos_grid.add_theme_constant_override("h_separation", 10)
	chaos_grid.add_theme_constant_override("v_separation", 10)
	progress_sections.add_child(chaos_grid)

	var sides: Array[String] = ["low", "high"]
	for sk in EventData.STAT_ORDER:
		var slabel: String = str(EventData.STAT_LABELS[sk])
		for side in sides:
			var end_id := "%s_%s" % [sk, side]
			var unlocked: bool = _unlocked_endings.has(end_id)
			var end_info: Dictionary = EventData.ENDINGS[sk][side]
			var limit_txt := "0" if side == "low" else "100"
			var title_txt := str(end_info["title"]) if unlocked else "???"
			var sub_txt := "%s auf %s" % [slabel, limit_txt]
			chaos_grid.add_child(_make_progress_chip(title_txt, sub_txt, unlocked, Color("B54A38")))


func _add_progress_header(text: String) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_size_override("font_size", 23)
	lbl.add_theme_color_override("font_color", Color("472B17"))
	progress_sections.add_child(lbl)


func _make_progress_chip(title_txt: String, sub_txt: String, unlocked: bool, accent: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := StyleBoxFlat.new()
	st.bg_color = accent.lightened(0.74) if unlocked else Color("ECE2D0")
	st.border_color = accent if unlocked else Color("BCA88E")
	st.border_width_left = 5
	st.border_width_top = 1
	st.border_width_right = 1
	st.border_width_bottom = 1
	st.corner_radius_top_left = 12
	st.corner_radius_top_right = 12
	st.corner_radius_bottom_right = 12
	st.corner_radius_bottom_left = 12
	st.content_margin_left = 12.0
	st.content_margin_top = 9.0
	st.content_margin_right = 12.0
	st.content_margin_bottom = 9.0
	panel.add_theme_stylebox_override("panel", st)

	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 2)
	panel.add_child(col)

	var t_lbl := Label.new()
	t_lbl.text = title_txt
	t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t_lbl.add_theme_font_size_override("font_size", 19)
	t_lbl.add_theme_color_override("font_color", Color("331D0F") if unlocked else Color("7A634C"))
	col.add_child(t_lbl)

	if sub_txt != "":
		var s_lbl := Label.new()
		s_lbl.text = sub_txt
		s_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		s_lbl.add_theme_font_size_override("font_size", 17)
		s_lbl.add_theme_color_override("font_color", accent.darkened(0.28) if unlocked else Color("8C765D"))
		col.add_child(s_lbl)

	return panel


func _get_unlock_badge_text(info: Dictionary) -> String:
	var utype: String = str(info.get("unlock_type", "day"))
	if utype == "decision":
		return "Entscheidung"
	return "Ab Tag %d" % int(info.get("unlock_day", 0))


func _on_album_card_gui_input(event: InputEvent, char_id: String) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_album_press_pos = mb.global_position
			elif mb.global_position.distance_to(_album_press_pos) < 16.0:
				sound_fx.play("tick")
				_selected_album_char = char_id
				var saved_scroll := album_scroll.scroll_vertical
				_rebuild_album_grid()
				_update_album_tip_box()
				album_scroll.set_deferred("scroll_vertical", saved_scroll)


func _update_album_tip_box() -> void:
	var st := StyleBoxFlat.new()
	st.border_width_left = 4
	st.border_width_top = 2
	st.border_width_right = 2
	st.border_width_bottom = 2
	st.corner_radius_top_left = 14
	st.corner_radius_top_right = 14
	st.corner_radius_bottom_right = 14
	st.corner_radius_bottom_left = 14
	st.content_margin_left = 14.0
	st.content_margin_top = 10.0
	st.content_margin_right = 14.0
	st.content_margin_bottom = 10.0

	if _selected_album_char == "" or not EventData.CHARACTERS.has(_selected_album_char):
		st.bg_color = Color("F5EAD2")
		st.border_color = Color("C49A3E")
		album_tip_box.add_theme_stylebox_override("panel", st)
		album_tip_title.text = "FREISCHALT-TIPPS"
		album_tip_title.add_theme_color_override("font_color", Color("7A4B18"))
		album_tip_text.text = "Tippe auf eine Silhouette im Album, um zu erfahren, wie du diesen Charakter freischaltest!"
		return

	var info: Dictionary = EventData.CHARACTERS[_selected_album_char]
	var unlocked: bool = _unlocked_chars.has(_selected_album_char)
	if unlocked:
		st.bg_color = Color("E8F3E2")
		st.border_color = Color("3E7C47")
		album_tip_box.add_theme_stylebox_override("panel", st)
		album_tip_title.text = "%s  -  %s" % [str(info["name"]), str(info.get("role", ""))]
		album_tip_title.add_theme_color_override("font_color", Color("26582E"))
		album_tip_text.text = str(info.get("intro", ""))
	else:
		st.bg_color = Color("F7E9C8")
		st.border_color = Color("C27B2A")
		album_tip_box.add_theme_stylebox_override("panel", st)
		var badge: String = _get_unlock_badge_text(info)
		album_tip_title.text = "???  -  %s" % badge
		album_tip_title.add_theme_color_override("font_color", Color("8A4C10"))
		album_tip_text.text = str(info.get("hint", "Spiele weiter, um diesen Charakter zu entdecken!"))


func _rebuild_album_grid() -> void:
	for child in album_grid.get_children():
		child.queue_free()

	album_progress_label.text = "Entdeckt: %d / %d  -  Tippe für Infos & Tipps" % [_unlocked_chars.size(), EventData.CHARACTER_ORDER.size()]

	for char_id in EventData.CHARACTER_ORDER:
		var info: Dictionary = EventData.CHARACTERS[char_id]
		var unlocked: bool = _unlocked_chars.has(char_id)
		var is_selected: bool = (_selected_album_char == char_id)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var st := StyleBoxFlat.new()
		if unlocked:
			st.bg_color = Color("FFF8E7") if is_selected else Color("FAF1DC")
			st.border_color = Color("3E7C47") if is_selected else Color("C49A3E")
		else:
			st.bg_color = Color("EFE0C2") if is_selected else Color("E6D9C3")
			st.border_color = Color("C27B2A") if is_selected else Color("A68E71")
		var bw: int = 4 if is_selected else 3
		st.border_width_left = bw
		st.border_width_top = bw
		st.border_width_right = bw
		st.border_width_bottom = bw
		st.corner_radius_top_left = 14
		st.corner_radius_top_right = 14
		st.corner_radius_bottom_right = 14
		st.corner_radius_bottom_left = 14
		st.content_margin_left = 8.0
		st.content_margin_top = 8.0
		st.content_margin_right = 8.0
		st.content_margin_bottom = 8.0
		card.add_theme_stylebox_override("panel", st)

		var cid_copy: String = char_id
		card.gui_input.connect(func(ev: InputEvent) -> void: _on_album_card_gui_input(ev, cid_copy))

		var col := VBoxContainer.new()
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_theme_constant_override("separation", 4)
		card.add_child(col)

		var img := TextureRect.new()
		img.custom_minimum_size = Vector2(128, 128)
		img.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		if unlocked:
			var pkey: String = str(info.get("portrait", "mucki"))
			img.texture = _portrait_textures.get(pkey)
			img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		else:
			var skey: String = str(info.get("silhouette", "person"))
			img.texture = _silhouette_textures.get(skey)
			img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		col.add_child(img)

		var name_lbl := Label.new()
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_lbl.text = str(info["name"]) if unlocked else "???"
		name_lbl.add_theme_font_size_override("font_size", 20)
		name_lbl.add_theme_color_override("font_color", Color("3D2312") if unlocked else Color("6B543D"))
		col.add_child(name_lbl)

		var sub_lbl := Label.new()
		sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if unlocked:
			sub_lbl.text = str(info.get("role", ""))
			sub_lbl.add_theme_color_override("font_color", Color("2E6F3A"))
		else:
			sub_lbl.text = _get_unlock_badge_text(info)
			var utype: String = str(info.get("unlock_type", "day"))
			sub_lbl.add_theme_color_override("font_color", Color("9A5512") if utype == "decision" else Color("7E654B"))
		sub_lbl.add_theme_font_size_override("font_size", 17)
		col.add_child(sub_lbl)

		album_grid.add_child(card)


func _get_card_char_id(card: Dictionary) -> String:
	var pkey := str(card.get("portrait", "event"))
	if pkey.begins_with("mucki"):
		return "mucki"
	if pkey == "event":
		return ""
	if EventData.CHARACTERS.has(pkey):
		return pkey
	return ""


func _is_card_unlocked(card: Dictionary) -> bool:
	var cid := _get_card_char_id(card)
	return cid == "" or _unlocked_chars.has(cid)


func _find_next_day_unlock() -> String:
	for char_id in EventData.CHARACTER_ORDER:
		if _unlocked_chars.has(char_id):
			continue
		var info: Dictionary = EventData.CHARACTERS[char_id]
		if str(info.get("unlock_type", "day")) != "day":
			continue
		if _day >= int(info.get("unlock_day", 999)):
			return char_id
	return ""


func _unlock_character_and_show(char_id: String) -> void:
	if not EventData.CHARACTERS.has(char_id):
		return
	if not _unlocked_chars.has(char_id):
		_unlocked_chars.append(char_id)
		_save_data()
	sound_fx.play("milestone")
	_showing_result_card = true
	_skip_day_increment = true
	var info: Dictionary = EventData.CHARACTERS[char_id]
	var pkey: String = str(info.get("portrait", "mucki"))
	var unlock_card := {
		"id": "unlock_" + char_id,
		"speaker": "Neu: " + str(info["name"]),
		"portrait": pkey,
		"tag": "FREIGESCHALTET",
		"is_result": true,
		"text": str(info.get("intro", "")),
		"summary": "%s  |  Stall-Album: %d / %d" % [str(info.get("role", "")), _unlocked_chars.size(), EventData.CHARACTER_ORDER.size()],
		"left_label": "Cool!",
		"right_label": "Weiter!",
	}
	var tex: Texture2D = _portrait_textures.get(pkey, _portrait_textures.get("mucki"))
	active_card.load_card(unlock_card, tex)
	_update_hint_buttons(unlock_card)
	_reset_hint_highlights()
	active_card.play_enter_animation(_card_rest_pos + BACK_CARD_OFFSET * _fit_scale, BACK_CARD_SCALE)
	active_card.interactable = true
	_state = GameState.PLAYING
	_deck_bag.clear()


func _rebuild_status_overview() -> void:
	status_title.text = _farm_name.to_upper()
	for child in status_bars_list.get_children():
		child.queue_free()

	var urgent_tips: Array[String] = []
	var warn_tips: Array[String] = []

	for key in EventData.STAT_ORDER:
		var val := int(_stats.get(key, 50))
		var label_name := str(EventData.STAT_LABELS[key])
		var bar_color := Color("4C8C54")
		var status_text := "Gut"

		if val <= 18:
			bar_color = Color("C43B2B")
			status_text = "KRITISCH!"
			urgent_tips.append("- %s ist extrem niedrig (%d)! Schnell gegensteuern, sonst droht das Aus bei 0." % [label_name, val])
		elif val >= 82:
			bar_color = Color("C43B2B")
			status_text = "KRITISCH!"
			urgent_tips.append("- %s ist fast voll (%d)! Auch 100 bedeutet Game Over – bewusst etwas abbauen." % [label_name, val])
		elif val <= 32:
			bar_color = Color("C97D28")
			status_text = "Niedrig"
			warn_tips.append("- Behalte %s im Blick (%d) – am besten bald wieder anheben." % [label_name, val])
		elif val >= 68:
			bar_color = Color("C97D28")
			status_text = "Hoch"
			warn_tips.append("- %s steigt schon ziemlich hoch (%d) – nicht bis 100 übertreiben." % [label_name, val])

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)

		var icon := TextureRect.new()
		icon.texture = _icon_textures.get(key)
		icon.custom_minimum_size = Vector2(36, 36)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.modulate = bar_color
		row.add_child(icon)

		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 4)
		row.add_child(col)

		var top_line := HBoxContainer.new()
		col.add_child(top_line)

		var name_lbl := Label.new()
		name_lbl.text = label_name
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.add_theme_font_size_override("font_size", 23)
		name_lbl.add_theme_color_override("font_color", Color("3D2312"))
		top_line.add_child(name_lbl)

		var val_lbl := Label.new()
		val_lbl.text = "%d / 100  ·  %s" % [val, status_text]
		val_lbl.add_theme_font_size_override("font_size", 21)
		val_lbl.add_theme_color_override("font_color", bar_color.darkened(0.15))
		top_line.add_child(val_lbl)

		var bar_bg := Panel.new()
		bar_bg.custom_minimum_size = Vector2(0, 14)
		var bg_st := StyleBoxFlat.new()
		bg_st.bg_color = Color("DECDB0")
		bg_st.corner_radius_top_left = 7
		bg_st.corner_radius_top_right = 7
		bg_st.corner_radius_bottom_right = 7
		bg_st.corner_radius_bottom_left = 7
		bar_bg.add_theme_stylebox_override("panel", bg_st)
		col.add_child(bar_bg)

		var fill := Panel.new()
		var fill_st := StyleBoxFlat.new()
		fill_st.bg_color = bar_color
		fill_st.corner_radius_top_left = 7
		fill_st.corner_radius_top_right = 7
		fill_st.corner_radius_bottom_right = 7
		fill_st.corner_radius_bottom_left = 7
		fill.add_theme_stylebox_override("panel", fill_st)
		fill.anchor_left = 0.0
		fill.anchor_top = 0.0
		fill.anchor_right = clampf(float(val) / 100.0, 0.02, 1.0)
		fill.anchor_bottom = 1.0
		fill.offset_left = 0
		fill.offset_top = 0
		fill.offset_right = 0
		fill.offset_bottom = 0
		bar_bg.add_child(fill)

		status_bars_list.add_child(row)

	var tips: Array[String] = []
	tips.append_array(urgent_tips)
	tips.append_array(warn_tips)

	if tips.is_empty():
		tips.append("- Starke Balance! Alle Werte liegen aktuell sicher in der Mitte.")

	var mood_info: Dictionary = EventData.MOOD_INFO.get(_current_mood, {})
	if _current_mood == EventData.MOOD_KRAWALL:
		tips.append("- Mucki ist im Krawall-Modus – rechne mit mehr Beiß- und Tritt-Karten!")
	elif _current_mood == EventData.MOOD_HARMLOS:
		tips.append("- Mucki wirkt scheinheilig – oft steckt hinter dem süßen Blick eine Falle.")
	else:
		tips.append("- Muckis Stimmung: %s (tippe oben auf das Feld für Details)." % str(mood_info.get("label", "Frech")))

	if not _followup_queue.is_empty():
		var count := _followup_queue.size()
		if count == 1:
			tips.append("- Achtung: 1 offenes Folge-Ereignis wartet bald im Deck!")
		else:
			tips.append("- Achtung: %d offene Folge-Ereignisse warten bald im Deck!" % count)

	status_tips_label.text = "\n".join(tips)


func _rebuild_highscore_list() -> void:
	for child in highscore_list.get_children():
		child.queue_free()

	if _highscores.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "Noch keine abgeschlossenen Läufe.\nWische los und setze den ersten Rekord!"
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_lbl.add_theme_color_override("font_color", Color("5B3B24"))
		empty_lbl.add_theme_font_size_override("font_size", 24)
		highscore_list.add_child(empty_lbl)
	else:
		for i in range(_highscores.size()):
			var entry: Dictionary = _highscores[i]
			var row_panel := PanelContainer.new()
			var style := StyleBoxFlat.new()
			style.bg_color = Color("F5E8C8") if i == 0 else Color("EFE2C7")
			style.border_color = Color("C89D3C") if i == 0 else Color("B69772")
			style.border_width_left = 3
			style.border_width_top = 2
			style.border_width_right = 3
			style.border_width_bottom = 2
			style.corner_radius_top_left = 14
			style.corner_radius_top_right = 14
			style.corner_radius_bottom_right = 14
			style.corner_radius_bottom_left = 14
			style.content_margin_left = 16.0
			style.content_margin_top = 10.0
			style.content_margin_right = 16.0
			style.content_margin_bottom = 10.0
			row_panel.add_theme_stylebox_override("panel", style)

			var hbox := HBoxContainer.new()
			hbox.add_theme_constant_override("separation", 12)
			row_panel.add_child(hbox)

			var rank_lbl := Label.new()
			rank_lbl.text = "#%d" % (i + 1)
			rank_lbl.custom_minimum_size = Vector2(48, 0)
			rank_lbl.add_theme_font_size_override("font_size", 26)
			rank_lbl.add_theme_color_override("font_color", Color("8C5E14") if i == 0 else Color("6B492C"))
			hbox.add_child(rank_lbl)

			var info_col := VBoxContainer.new()
			info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info_col.add_theme_constant_override("separation", 2)
			hbox.add_child(info_col)

			var end_lbl := Label.new()
			end_lbl.text = str(entry.get("ending", "Lauf beendet"))
			end_lbl.add_theme_font_size_override("font_size", 22)
			end_lbl.add_theme_color_override("font_color", Color("3D2312"))
			end_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			info_col.add_child(end_lbl)

			var sub_lbl := Label.new()
			var farm_txt := str(entry.get("farm", ""))
			sub_lbl.text = ("%s  -  %s" % [farm_txt, str(entry.get("season", "Frühling"))]) if farm_txt != "" else str(entry.get("season", "Frühling"))
			sub_lbl.add_theme_font_size_override("font_size", 18)
			sub_lbl.add_theme_color_override("font_color", Color("7A573B"))
			info_col.add_child(sub_lbl)

			var d := int(entry.get("days", 0))
			var score_lbl := Label.new()
			score_lbl.text = "%d %s" % [d, "Tag" if d == 1 else "Tage"]
			score_lbl.add_theme_font_size_override("font_size", 25)
			score_lbl.add_theme_color_override("font_color", Color("2D5A36"))
			score_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			hbox.add_child(score_lbl)

			highscore_list.add_child(row_panel)

	# Feste Story-Enden anzeigen
	for child in story_endings_list.get_children():
		child.queue_free()

	for eid in EventData.STORY_ENDINGS.keys():
		var info: Dictionary = EventData.STORY_ENDINGS[eid]
		var unlocked: bool = _unlocked_endings.has(eid)

		var row_p := PanelContainer.new()
		var st := StyleBoxFlat.new()
		st.bg_color = Color("E5F0DF") if unlocked else Color("EFE6D6")
		st.border_color = Color("3E7C47") if unlocked else Color("C6B49B")
		st.border_width_left = 5
		st.border_width_top = 1
		st.border_width_right = 1
		st.border_width_bottom = 1
		st.corner_radius_top_left = 12
		st.corner_radius_top_right = 12
		st.corner_radius_bottom_right = 12
		st.corner_radius_bottom_left = 12
		st.content_margin_left = 12.0
		st.content_margin_top = 7.0
		st.content_margin_right = 12.0
		st.content_margin_bottom = 7.0
		row_p.add_theme_stylebox_override("panel", st)

		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 1)
		row_p.add_child(col)

		var t_lbl := Label.new()
		t_lbl.text = str(info["title"]) if unlocked else "??? (Noch unentdeckt)"
		t_lbl.add_theme_font_size_override("font_size", 21)
		t_lbl.add_theme_color_override("font_color", Color("26582E") if unlocked else Color("6B543D"))
		col.add_child(t_lbl)

		if not unlocked:
			var h_lbl := Label.new()
			h_lbl.text = str(info.get("hint", ""))
			h_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			h_lbl.add_theme_font_size_override("font_size", 18)
			h_lbl.add_theme_color_override("font_color", Color("7E654B"))
			col.add_child(h_lbl)

		story_endings_list.add_child(row_p)

	highscore_endings_label.text = "Alle Enden entdeckt: %d / %d" % [_unlocked_endings.size(), EventData.TOTAL_ENDINGS]


func _toggle_sound() -> void:
	_sound_enabled = not _sound_enabled
	sound_fx.enabled = _sound_enabled
	_sync_sound_ui()
	if _sound_enabled:
		sound_fx.play("tick")
	_save_data()


func _on_volume_changed(val: float) -> void:
	_sound_volume = clampf(val / 100.0, 0.0, 1.0)
	sound_fx.set_volume(_sound_volume)
	volume_label.text = "%d%%" % roundi(_sound_volume * 100.0)


func _on_volume_drag_ended(_changed: bool) -> void:
	_save_data()
	sound_fx.play("tick")


func _sync_sound_ui() -> void:
	sound_toggle_btn.text = "AN" if _sound_enabled else "AUS"
	var style := sound_toggle_btn.get_theme_stylebox("normal")
	if style is StyleBoxFlat:
		var dup := (style as StyleBoxFlat).duplicate() as StyleBoxFlat
		dup.bg_color = Color("32693D") if _sound_enabled else Color("8A352A")
		sound_toggle_btn.add_theme_stylebox_override("normal", dup)
		sound_toggle_btn.add_theme_stylebox_override("hover", dup)
		sound_toggle_btn.add_theme_stylebox_override("pressed", dup)
	volume_slider.set_value_no_signal(_sound_volume * 100.0)
	volume_label.text = "%d%%" % roundi(_sound_volume * 100.0)


func _update_save_buttons() -> void:
	save_game_btn.disabled = (_state != GameState.PLAYING or _showing_result_card)
	var summary := _get_run_save_summary()
	var has_save := summary != ""
	load_game_btn.disabled = not has_save
	title_load_button.disabled = not has_save
	if has_save:
		save_status_label.text = "Speicherstand: %s" % summary
	else:
		save_status_label.text = "Noch kein Spielstand gespeichert."


func _get_run_save_summary() -> String:
	var cfg := ConfigFile.new()
	if cfg.load(RUN_SAVE_PATH) != OK:
		return ""
	var saved_day := int(cfg.get_value("run", "day", 0))
	if saved_day <= 0:
		return ""
	var season := str(cfg.get_value("run", "season", EventData.SEASONS[0]))
	return "Tag %d · %s" % [saved_day, season]


func _save_run_state() -> void:
	if _state != GameState.PLAYING:
		return
	var cfg := ConfigFile.new()
	var deck_ids: Array[String] = []
	for c in _deck_bag:
		deck_ids.append(str(c["id"]))

	cfg.set_value("run", "day", _day)
	cfg.set_value("run", "season_offset", _season_offset)
	cfg.set_value("run", "farm_name", _farm_name)
	cfg.set_value("run", "season", _get_current_season())
	cfg.set_value("run", "stats", _stats)
	cfg.set_value("run", "current_card_id", str(_current_card.get("id", "")))
	cfg.set_value("run", "last_card_id", _last_card_id)
	cfg.set_value("run", "last_speaker", _last_speaker)
	cfg.set_value("run", "mood", _current_mood)
	cfg.set_value("run", "mood_days_left", _mood_days_left)
	cfg.set_value("run", "followup_queue", _followup_queue)
	cfg.set_value("run", "recent_crisis_day", _recent_crisis_day)
	cfg.set_value("run", "deck_ids", deck_ids)
	cfg.set_value("run", "nudge_shown", _nudge_shown)
	cfg.set_value("run", "family_arc_offered", _family_arc_offered)

	var err := cfg.save(RUN_SAVE_PATH)
	if err == OK:
		sound_fx.play("good")
		_update_save_buttons()
		_show_toast("Spielstand gespeichert (Tag %d)!" % _day, true)
	else:
		sound_fx.play("bad")
		_show_toast("Speichern fehlgeschlagen.", false)


func _load_run_state() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(RUN_SAVE_PATH) != OK:
		_show_toast("Kein Spielstand gefunden.", false)
		return

	_day = maxi(1, int(cfg.get_value("run", "day", 1)))
	_season_offset = int(cfg.get_value("run", "season_offset", 0))
	var saved_farm := str(cfg.get_value("run", "farm_name", _farm_name)).strip_edges()
	if saved_farm != "":
		_farm_name = saved_farm
		_sync_farm_name_ui()
	var loaded_stats: Dictionary = cfg.get_value("run", "stats", {})
	_has_danger = false
	for key in EventData.STAT_ORDER:
		var val := clampi(int(loaded_stats.get(key, 50)), 0, 100)
		_stats[key] = val
		if val <= 18 or val >= 82:
			_has_danger = true
		var meter: StatMeter = _stat_meters[key]
		meter.set_danger_highlight(false)
		meter.set_preview_strength(0)
		meter.set_value(float(val), false)

	_last_card_id = str(cfg.get_value("run", "last_card_id", ""))
	_last_speaker = str(cfg.get_value("run", "last_speaker", ""))
	_mood_days_left = int(cfg.get_value("run", "mood_days_left", 4))
	_set_mood(str(cfg.get_value("run", "mood", EventData.MOOD_FRECH)))
	_nudge_shown = bool(cfg.get_value("run", "nudge_shown", true))
	_family_arc_offered = bool(cfg.get_value("run", "family_arc_offered", false))

	_followup_queue.clear()
	var loaded_fq: Array = cfg.get_value("run", "followup_queue", [])
	for item in loaded_fq:
		if item is Dictionary:
			_followup_queue.append(item)

	_recent_crisis_day = cfg.get_value("run", "recent_crisis_day", {})

	_deck_bag.clear()
	var saved_deck_ids: Array = cfg.get_value("run", "deck_ids", [])
	for cid_var in saved_deck_ids:
		var cid := str(cid_var)
		if _cards_by_id.has(cid):
			_deck_bag.append(_cards_by_id[cid])

	var current_id := str(cfg.get_value("run", "current_card_id", ""))
	var card_to_show: Dictionary = {}
	if _cards_by_id.has(current_id):
		card_to_show = _cards_by_id[current_id]
	elif _intros_by_id.has(current_id):
		card_to_show = _intros_by_id[current_id]
	else:
		card_to_show = _pick_next_card()

	settings_overlay.visible = false
	highscore_overlay.visible = false
	mood_overlay.visible = false
	status_overlay.visible = false
	album_overlay.visible = false
	progress_overlay.visible = false
	title_overlay.visible = false
	gameover_overlay.visible = false
	_pending_unlock_queue.clear()

	_update_day_label()
	_apply_season_atmosphere(_get_current_season(), true)
	_show_card(card_to_show, false)
	sound_fx.play("luck")
	_show_toast("Tag %d geladen!" % _day, true)


# --- Spielablauf ---

func _start_new_game() -> void:
	sound_fx.play("start")
	title_overlay.visible = false
	gameover_overlay.visible = false
	settings_overlay.visible = false
	highscore_overlay.visible = false
	mood_overlay.visible = false
	status_overlay.visible = false
	album_overlay.visible = false
	progress_overlay.visible = false
	toast_banner.visible = false

	# Hofnamen aus dem Eingabefeld übernehmen (falls leer, zufällig wählen)
	var typed := farm_name_input.text.strip_edges()
	if typed != "":
		_farm_name = typed
	else:
		_farm_name = EventData.FARM_NAMES[randi() % EventData.FARM_NAMES.size()]
	_sync_farm_name_ui()
	_save_data()

	_day = 1
	_season_offset = randi() % EventData.SEASONS.size()
	_last_card_id = ""
	_last_speaker = ""
	_followup_queue.clear()
	_pending_unlock_queue.clear()
	_recent_crisis_day.clear()
	_deck_bag.clear()
	_has_danger = false
	_danger_pulse_time = 0.0
	_family_arc_offered = false
	_showing_result_card = false
	_skip_day_increment = false
	_mood_days_left = randi_range(3, 5)
	_set_mood(EventData.MOOD_ORDER[randi() % EventData.MOOD_ORDER.size()])

	# Leicht variierte Startwerte (44..58) für mehr Abwechslung ab Zug 1
	for key in EventData.STAT_ORDER:
		var start_val := randi_range(44, 58)
		_stats[key] = start_val
		var meter: StatMeter = _stat_meters[key]
		meter.set_danger_highlight(false)
		meter.set_preview_strength(0)
		meter.set_value(float(start_val), false)

	_update_day_label()
	_apply_season_atmosphere(_get_current_season(), true)

	var intros := EventData.get_intro_cards()
	var available_intros: Array[Dictionary] = []
	for ic in intros:
		if _is_card_unlocked(ic):
			available_intros.append(ic)
	if available_intros.is_empty():
		available_intros.append(intros[0])
	var start_card: Dictionary = available_intros[randi() % available_intros.size()]
	_state = GameState.PLAYING
	_show_card(start_card, false)

	var season_name := _get_current_season()
	var mood_name := str(EventData.MOOD_INFO[_current_mood]["label"])
	_show_toast("%s (%s, %s)" % [_farm_name, season_name, mood_name], true)

	if not _nudge_shown:
		_nudge_shown = true
		active_card.play_nudge_hint()


func _show_card(card: Dictionary, from_back: bool) -> void:
	_current_card = card
	_last_card_id = str(card.get("id", ""))
	_last_speaker = str(card.get("speaker", ""))

	var portrait_key := _resolve_portrait_key(card)
	var tex: Texture2D = _portrait_textures.get(portrait_key, _portrait_textures.get("event"))

	active_card.load_card(card, tex)
	_update_hint_buttons(card)
	_reset_hint_highlights()

	if from_back:
		active_card.play_enter_animation(_card_rest_pos + BACK_CARD_OFFSET * _fit_scale, BACK_CARD_SCALE)
	else:
		active_card.play_enter_animation(_card_rest_pos + Vector2(0.0, 28.0 * _fit_scale), 0.96)

	if bool(card.get("is_milestone", false)):
		sound_fx.play("milestone")

	active_card.interactable = true
	_state = GameState.PLAYING


func _resolve_portrait_key(card: Dictionary) -> String:
	var base_key := str(card.get("portrait", "event"))
	if base_key != "mucki" and base_key != "mucki_evil":
		return base_key

	var variant := str(card.get("portrait_variant", ""))
	var cid := str(card.get("id", ""))

	# Action- & Ausbruchs-Karten -> aufgedrehte Koppel-Zoomies!
	var zoomie_ids: Array[String] = [
		"event_spring_grass",
		"followup_mucki_escape",
		"mucki_vacuum",
		"mucki_rope_pull",
		"event_summer_flies",
		"event_summer_hose",
		"event_autumn_pumpkin",
	]
	if zoomie_ids.has(cid):
		return "mucki_aufgedreht"

	if base_key == "mucki_evil":
		if variant == "sneaky":
			return "mucki_frech"
		if _current_mood == EventData.MOOD_AUFGEDREHT:
			return "mucki_aufgedreht"
		return "mucki_evil"

	if variant == "innocent" or variant == "closeup":
		return "mucki_scheinheilig"

	match _current_mood:
		EventData.MOOD_HARMLOS:
			return "mucki_scheinheilig"
		EventData.MOOD_AUFGEDREHT:
			return "mucki_aufgedreht"
		EventData.MOOD_KRAWALL:
			return "mucki_evil"
		_:
			return "mucki_frech" if (absi(cid.hash()) % 2 == 0) else "mucki"


func _trigger_button_choice(direction: int) -> void:
	if _state != GameState.PLAYING or not active_card.interactable:
		return
	active_card.commit_swipe(direction)


func _on_card_preview_changed(direction: int) -> void:
	if direction != 0 and _state == GameState.PLAYING:
		sound_fx.play("tick")

	if _showing_result_card:
		for key in EventData.STAT_ORDER:
			(_stat_meters[key] as StatMeter).set_preview_strength(0)
		return

	var effects := {}
	var ending_key := "ending_left" if direction < 0 else "ending_right"
	if direction != 0 and _current_card.has(ending_key):
		for key in EventData.STAT_ORDER:
			(_stat_meters[key] as StatMeter).set_preview_strength(0)
		return
	var random_key := "random_left" if direction < 0 else "random_right"
	if direction != 0 and _current_card.has(random_key):
		for key in EventData.STAT_ORDER:
			(_stat_meters[key] as StatMeter).set_preview_strength(10)
		return

	if direction < 0:
		effects = _current_card.get("left_effects", {})
	elif direction > 0:
		effects = _current_card.get("right_effects", {})

	for key in EventData.STAT_ORDER:
		var delta_val := absi(int(effects.get(key, 0)))
		var meter: StatMeter = _stat_meters[key]
		meter.set_preview_strength(delta_val)


func _on_card_drag_progress(progress: float) -> void:
	var mag := clampf(absf(progress), 0.0, 1.0)
	back_card.position = _card_rest_pos + (BACK_CARD_OFFSET * _fit_scale).lerp(Vector2.ZERO, mag)
	var s := lerpf(BACK_CARD_SCALE, 0.99, mag) * _fit_scale
	back_card.scale = Vector2(s, s)

	left_hint_btn.modulate = Color(1, 1, 1, 1.0 if progress <= -0.15 else 0.72)
	right_hint_btn.modulate = Color(1, 1, 1, 1.0 if progress >= 0.15 else 0.72)


func _on_card_swiped(direction: int) -> void:
	if _state != GameState.PLAYING:
		return
	_state = GameState.RESOLVING
	sound_fx.play("swipe")

	# Ergebnis-Karte weggewischt -> weiter zum nächsten Tag!
	if _showing_result_card:
		_showing_result_card = false
		_advance_to_next_day()
		return

	var is_left := direction < 0
	var ending_key := "ending_left" if is_left else "ending_right"
	if _current_card.has(ending_key):
		var story_end_id := str(_current_card[ending_key])
		var timer := get_tree().create_timer(0.28)
		timer.timeout.connect(func() -> void: _show_story_ending(story_end_id))
		return

	var effects_key := "left_effects" if is_left else "right_effects"
	var random_key := "random_left" if is_left else "random_right"
	var result_key := "result_left" if is_left else "result_right"
	var chain_key := "chain_left" if is_left else "chain_right"
	var mood_key := "mood_left" if is_left else "mood_right"

	var effects: Dictionary = {}
	var toast_msg := ""
	var was_random := false

	if _current_card.has(random_key):
		was_random = true
		var outcome := _roll_random_outcome(_current_card[random_key])
		effects = outcome.get("effects", {})
		toast_msg = str(outcome.get("toast", ""))
	else:
		effects = _current_card.get(effects_key, {})

	if _current_card.has(chain_key):
		var chain: Dictionary = _current_card[chain_key]
		_followup_queue.append({
			"id": str(chain["id"]),
			"due_day": _day + int(chain.get("delay", 2)),
		})

	var unlock_key := "unlock_left" if is_left else "unlock_right"
	if _current_card.has(unlock_key):
		var unlock_cid := str(_current_card[unlock_key])
		if EventData.CHARACTERS.has(unlock_cid) and not _unlocked_chars.has(unlock_cid):
			_unlocked_chars.append(unlock_cid)
			_save_data()
			_pending_unlock_queue.append(unlock_cid)
			_deck_bag.clear()

	var mood_changed_to := ""
	if _current_card.has(mood_key):
		var new_mood := str(_current_card[mood_key])
		if new_mood != _current_mood:
			mood_changed_to = str(EventData.MOOD_INFO.get(new_mood, {}).get("label", ""))
		_set_mood(new_mood)
		_mood_days_left = randi_range(3, 5)
	else:
		_mood_days_left -= 1
		if _mood_days_left <= 0:
			_cycle_random_mood()

	var net_delta := 0
	for key in EventData.STAT_ORDER:
		var d := int(effects.get(key, 0))
		net_delta += d
		if d != 0:
			_stats[key] = clampi(int(_stats[key]) + d, 0, 100)
			(_stat_meters[key] as StatMeter).set_value(float(_stats[key]), true)

	for key in EventData.STAT_ORDER:
		(_stat_meters[key] as StatMeter).set_preview_strength(0)

	var losing_stat := ""
	var losing_side := ""
	_has_danger = false
	for key in EventData.STAT_ORDER:
		var val := int(_stats[key])
		if val <= 18 or val >= 82:
			_has_danger = true
		if val <= 0:
			losing_stat = key
			losing_side = "low"
			break
		if val >= 100:
			losing_stat = key
			losing_side = "high"
			break

	if losing_stat != "":
		var timer := get_tree().create_timer(0.45)
		timer.timeout.connect(func() -> void: _show_game_over(losing_stat, losing_side))
		return

	if was_random:
		sound_fx.play("luck" if net_delta >= 0 else "bad")
	elif net_delta > 0:
		sound_fx.play("good")
	elif net_delta < 0:
		sound_fx.play("bad")

	# Ergebnis-Karte anzeigen (bei wichtigen/lustigen Entscheidungen oder Zufalls-Karten)
	if _current_card.has(result_key):
		var res_info: Dictionary = _current_card[result_key]
		_show_result_card(res_info, effects)
		return
	if was_random and toast_msg != "":
		var auto_res := {
			"title": "Glück gehabt!" if net_delta >= 0 else "Oh nein!",
			"text": toast_msg,
			"portrait": str(_current_card.get("portrait", "mucki")),
		}
		_show_result_card(auto_res, effects)
		return

	# Bei allen anderen Karten: ganz kurzes Ergebnis-Banner oben einblenden
	var short_summary := _format_effects_summary(effects)
	var chosen_label := str(_current_card.get("left_label" if is_left else "right_label", ""))
	var banner_text := ""
	if short_summary != "":
		banner_text = "%s:  %s" % [chosen_label, short_summary]
	else:
		banner_text = chosen_label
	if mood_changed_to != "":
		banner_text += "  (%s)" % mood_changed_to
	_show_toast(banner_text, net_delta >= 0, 3.1)

	_advance_to_next_day()


func _show_result_card(res_info: Dictionary, effects: Dictionary) -> void:
	_showing_result_card = true
	var summary := _format_effects_summary(effects)
	var req_portrait := str(res_info.get("portrait", _current_card.get("portrait", "mucki")))
	var req_char := req_portrait if EventData.CHARACTERS.has(req_portrait) else ("mucki" if req_portrait.begins_with("mucki") else "")
	if req_char != "" and not _unlocked_chars.has(req_char):
		req_portrait = "mucki_frech"
	var res_card := {
		"id": str(_current_card.get("id", "res")) + "_result",
		"speaker": str(res_info.get("title", "Ergebnis")),
		"portrait": req_portrait,
		"tag": "ERGEBNIS",
		"is_result": true,
		"text": str(res_info.get("text", "")),
		"summary": summary,
		"left_label": "Weiter",
		"right_label": "Weiter",
	}
	var tex: Texture2D = _portrait_textures.get(str(res_card["portrait"]), _portrait_textures.get("mucki"))
	active_card.load_card(res_card, tex)
	_update_hint_buttons(res_card)
	_reset_hint_highlights()
	active_card.play_enter_animation(_card_rest_pos + BACK_CARD_OFFSET * _fit_scale, BACK_CARD_SCALE)
	active_card.interactable = true
	_state = GameState.PLAYING


func _advance_to_next_day() -> void:
	if _skip_day_increment:
		_skip_day_increment = false
	else:
		_day += 1
	_update_day_label()
	_apply_season_atmosphere(_get_current_season(), true)

	# 1. Zuerst Charaktere feiern, die gerade durch eine Entscheidung freigeschaltet wurden!
	if not _pending_unlock_queue.is_empty():
		var pending_cid: String = str(_pending_unlock_queue.pop_front())
		_unlock_character_and_show(pending_cid)
		return

	# 2. Prüfen, ob ein neuer Charakter oder ein neues Tier nach Tag freigeschaltet wird!
	var new_char_id := _find_next_day_unlock()
	if new_char_id != "":
		_unlock_character_and_show(new_char_id)
		return

	var next_card := _pick_next_card()
	var card_cid := _get_card_char_id(next_card)
	if card_cid != "" and not _unlocked_chars.has(card_cid):
		# Folgekarte noch kurz zurückstellen, bis die Freischalt-Karte gezeigt wurde!
		var next_id := str(next_card.get("id", ""))
		if next_id != "":
			_followup_queue.push_front({
				"id": next_id,
				"due_day": _day,
			})
		_unlock_character_and_show(card_cid)
		return
	_show_card(next_card, true)


func _format_effects_summary(effects: Dictionary) -> String:
	var parts: Array[String] = []
	for key in EventData.STAT_ORDER:
		var d := int(effects.get(key, 0))
		if d == 0:
			continue
		var label_name := str(EventData.STAT_LABELS[key])
		var sign_txt := "+%d" % d if d > 0 else "%d" % d
		parts.append("%s %s" % [label_name, sign_txt])
	return "  |  ".join(parts)


func _roll_random_outcome(outcomes: Array) -> Dictionary:
	var roll := randf()
	var acc := 0.0
	for entry in outcomes:
		var dict: Dictionary = entry
		acc += float(dict.get("chance", 0.5))
		if roll <= acc:
			return dict
	return outcomes[outcomes.size() - 1]


func _show_toast(text: String, positive: bool, hold_seconds: float = 3.2) -> void:
	if _toast_tween and _toast_tween.is_valid():
		_toast_tween.kill()

	toast_label.text = text
	var style := toast_banner.get_theme_stylebox("panel")
	if style is StyleBoxFlat:
		var dup := (style as StyleBoxFlat).duplicate() as StyleBoxFlat
		dup.bg_color = Color("2D5A36") if positive else Color("8C2D22")
		toast_banner.add_theme_stylebox_override("panel", dup)

	toast_banner.visible = true
	toast_banner.modulate.a = 0.0
	_toast_tween = create_tween()
	_toast_tween.tween_property(toast_banner, "modulate:a", 1.0, 0.18)
	_toast_tween.tween_interval(hold_seconds)
	_toast_tween.tween_property(toast_banner, "modulate:a", 0.0, 0.4)
	_toast_tween.tween_callback(func() -> void: toast_banner.visible = false)


func _pick_next_card() -> Dictionary:
	if _milestones.has(_day):
		return _milestones[_day]

	for i in range(_followup_queue.size()):
		var entry: Dictionary = _followup_queue[i]
		if int(entry["due_day"]) <= _day:
			var cid := str(entry["id"])
			_followup_queue.remove_at(i)
			if _cards_by_id.has(cid):
				return _cards_by_id[cid]

	# Sanfter Schub für die Mucki-Familien-Storyline ab Tag 4 (einmal pro Runde, sobald freigeschaltet)
	if not _family_arc_offered and _day >= 4 and _cards_by_id.has("arc_family_start") and _is_card_unlocked(_cards_by_id["arc_family_start"]) and randf() < 0.35:
		_family_arc_offered = true
		return _cards_by_id["arc_family_start"]

	var crisis_candidates: Array[Dictionary] = []
	for card in _all_cards:
		if not card.has("requires_stat"):
			continue
		if not _is_card_unlocked(card):
			continue
		var cid := str(card["id"])
		if int(_recent_crisis_day.get(cid, -99)) + 5 > _day:
			continue
		if _matches_stat_requirement(card["requires_stat"]):
			crisis_candidates.append(card)
	if not crisis_candidates.is_empty() and randf() < 0.48:
		var chosen: Dictionary = crisis_candidates[randi() % crisis_candidates.size()]
		_recent_crisis_day[str(chosen["id"])] = _day
		return chosen

	var season := _get_current_season()
	if _deck_bag.is_empty():
		_refill_deck_bag(season)

	var preferred_portrait := ""
	if _current_mood == EventData.MOOD_KRAWALL:
		preferred_portrait = "mucki_evil"
	elif _current_mood == EventData.MOOD_HARMLOS:
		preferred_portrait = "mucki"

	var chosen_card: Dictionary = {}
	if preferred_portrait != "" and randf() < 0.45:
		for i in range(_deck_bag.size()):
			var c: Dictionary = _deck_bag[i]
			if _is_card_valid_for_season(c, season) and str(c.get("portrait", "")) == preferred_portrait and str(c.get("speaker", "")) != _last_speaker:
				chosen_card = c
				_deck_bag.remove_at(i)
				break

	if chosen_card.is_empty():
		for i in range(_deck_bag.size()):
			var candidate: Dictionary = _deck_bag[i]
			if _is_card_valid_for_season(candidate, season) and str(candidate["id"]) != _last_card_id and str(candidate.get("speaker", "")) != _last_speaker:
				chosen_card = candidate
				_deck_bag.remove_at(i)
				break

	if chosen_card.is_empty():
		_refill_deck_bag(season)
		for i in range(_deck_bag.size()):
			if str(_deck_bag[i]["id"]) != _last_card_id:
				chosen_card = _deck_bag[i]
				_deck_bag.remove_at(i)
				break
	if chosen_card.is_empty():
		chosen_card = _deck_bag.pop_front()

	if str(chosen_card.get("id", "")) == "arc_family_start":
		_family_arc_offered = true
	return chosen_card


func _matches_stat_requirement(req: Dictionary) -> bool:
	var key := str(req.get("stat", ""))
	if not _stats.has(key):
		return false
	var val := int(_stats[key])
	if req.has("min") and val < int(req["min"]):
		return false
	if req.has("max") and val > int(req["max"]):
		return false
	return true


func _refill_deck_bag(season: String) -> void:
	_deck_bag.clear()
	for card in _all_cards:
		if bool(card.get("is_followup", false)):
			continue
		if card.has("requires_stat"):
			continue
		if not _is_card_unlocked(card):
			continue
		if _is_card_valid_for_season(card, season):
			_deck_bag.append(card)
	_deck_bag.shuffle()


func _is_card_valid_for_season(card: Dictionary, season: String) -> bool:
	if not card.has("seasons"):
		return true
	var allowed: Array = card["seasons"]
	return allowed.is_empty() or allowed.has(season)


func _set_mood(mood_key: String) -> void:
	if not EventData.MOOD_INFO.has(mood_key):
		return
	_current_mood = mood_key
	var info: Dictionary = EventData.MOOD_INFO[mood_key]
	mood_label.text = "%s  ?" % str(info["label"])

	var style := mood_pill.get_theme_stylebox("panel")
	if style is StyleBoxFlat:
		var dup := (style as StyleBoxFlat).duplicate() as StyleBoxFlat
		dup.bg_color = info["color"]
		mood_pill.add_theme_stylebox_override("panel", dup)


func _cycle_random_mood() -> void:
	var options: Array[String] = []
	for m in EventData.MOOD_ORDER:
		if m != _current_mood:
			options.append(m)
	_set_mood(options[randi() % options.size()])
	_mood_days_left = randi_range(3, 5)


func _get_current_season() -> String:
	var idx := (floori(float(_day - 1) / float(DAYS_PER_SEASON)) + _season_offset) % EventData.SEASONS.size()
	return EventData.SEASONS[idx]


func _update_day_label() -> void:
	var season := _get_current_season()
	day_label.text = "Tag %d · %s" % [_day, season]
	best_label.text = "Rekord: %d" % _best_days


func _update_hint_buttons(card: Dictionary) -> void:
	left_hint_btn.text = str(card.get("left_label", "Links"))
	right_hint_btn.text = str(card.get("right_label", "Rechts"))


func _reset_hint_highlights() -> void:
	left_hint_btn.modulate = Color(1, 1, 1, 0.9)
	right_hint_btn.modulate = Color(1, 1, 1, 0.9)


func _apply_season_atmosphere(season: String, animate: bool) -> void:
	if season == _current_season_applied:
		return
	_current_season_applied = season

	var target_color: Color = SEASON_TINTS.get(season, Color("F4F8EA"))
	if animate:
		var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(bg_artwork, "modulate", target_color, 1.4)
	else:
		bg_artwork.modulate = target_color

	var preset: Dictionary = SEASON_PARTICLES.get(season, SEASON_PARTICLES["Frühling"])
	var ptex: Texture2D = _particle_leaf_tex if str(preset["tex"]) == "leaf" else _particle_soft_tex
	seasonal_particles.texture = ptex
	seasonal_particles.color = preset["color"]
	seasonal_particles.gravity = preset["gravity"]
	seasonal_particles.initial_velocity_min = float(preset["vel_min"])
	seasonal_particles.initial_velocity_max = float(preset["vel_max"])
	seasonal_particles.scale_amount_min = float(preset["scale_min"])
	seasonal_particles.scale_amount_max = float(preset["scale_max"])
	seasonal_particles.amount = int(preset["amount"])


func _show_game_over(stat_key: String, side: String) -> void:
	_state = GameState.GAME_OVER
	_has_danger = false
	sound_fx.play("gameover")

	(_stat_meters[stat_key] as StatMeter).set_danger_highlight(true)

	var ending: Dictionary = EventData.ENDINGS[stat_key][side]
	var ending_id := "%s_%s" % [stat_key, side]
	var is_new_ending := not _unlocked_endings.has(ending_id)
	if is_new_ending:
		_unlocked_endings.append(ending_id)

	_apply_ending_badge_color(Color("C24738"))
	gameover_stat_icon.texture = _icon_textures[stat_key]
	gameover_stat_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gameover_stat_icon.offset_left = 16.0
	gameover_stat_icon.offset_top = 16.0
	gameover_stat_icon.offset_right = -16.0
	gameover_stat_icon.offset_bottom = -16.0
	var stat_name := str(EventData.STAT_LABELS[stat_key]).to_upper()
	gameover_reason_badge.text = "%s: %s" % [stat_name, "AUF 0" if side == "low" else "ÜBERLAUFEN"]
	gameover_title.text = str(ending["title"])
	gameover_text.text = str(ending["text"])

	var survived := _day
	var is_new_record := survived > _best_days
	if is_new_record:
		_best_days = survived
		best_label.text = "Rekord: %d" % _best_days

	_record_highscore(survived, _get_current_season(), str(ending["title"]))
	_save_data()
	_update_title_best()

	var tag_word := "Tag" if survived == 1 else "Tage"
	gameover_score.text = "Du hast %s %d %s geleitet." % [_farm_name, survived, tag_word]
	gameover_record_badge.visible = is_new_record or is_new_ending
	if is_new_record and is_new_ending:
		gameover_record_badge.text = "NEUER REKORD & NEUES ENDE!"
	elif is_new_record:
		gameover_record_badge.text = "NEUER REKORD!"
	elif is_new_ending:
		gameover_record_badge.text = "NEUES ENDE ENTDECKT!"

	gameover_endings_label.text = "Enden entdeckt: %d / %d" % [_unlocked_endings.size(), EventData.TOTAL_ENDINGS]

	gameover_overlay.modulate.a = 0.0
	gameover_overlay.visible = true
	var tw := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(gameover_overlay, "modulate:a", 1.0, 0.28)


func _show_story_ending(ending_id: String) -> void:
	if not EventData.STORY_ENDINGS.has(ending_id):
		return
	_state = GameState.GAME_OVER
	_has_danger = false
	sound_fx.play("victory")

	var ending: Dictionary = EventData.STORY_ENDINGS[ending_id]
	var is_new_ending := not _unlocked_endings.has(ending_id)
	if is_new_ending:
		_unlocked_endings.append(ending_id)

	_apply_ending_badge_color(Color("2E6F3A"))
	var portrait_key := str(ending.get("portrait", "mucki"))
	gameover_stat_icon.texture = _portrait_textures.get(portrait_key, _portrait_textures.get("mucki"))
	gameover_stat_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	gameover_stat_icon.offset_left = 4.0
	gameover_stat_icon.offset_top = 4.0
	gameover_stat_icon.offset_right = -4.0
	gameover_stat_icon.offset_bottom = -4.0
	gameover_reason_badge.text = "FESTES STORY-ENDE"
	gameover_title.text = str(ending["title"])
	gameover_text.text = str(ending["text"])

	var survived := _day
	var is_new_record := survived > _best_days
	if is_new_record:
		_best_days = survived
		best_label.text = "Rekord: %d" % _best_days

	_record_highscore(survived, _get_current_season(), str(ending["title"]))
	_save_data()
	_update_title_best()

	gameover_score.text = "Abgeschlossen an Tag %d (%s)." % [survived, _farm_name]
	gameover_record_badge.visible = is_new_record or is_new_ending
	if is_new_record and is_new_ending:
		gameover_record_badge.text = "NEUES FESTES ENDE & REKORD!"
	elif is_new_ending:
		gameover_record_badge.text = "NEUES FESTES ENDE FREIGESCHALTET!"
	elif is_new_record:
		gameover_record_badge.text = "NEUER REKORD!"

	gameover_endings_label.text = "Enden entdeckt: %d / %d" % [_unlocked_endings.size(), EventData.TOTAL_ENDINGS]

	gameover_overlay.modulate.a = 0.0
	gameover_overlay.visible = true
	var tw := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(gameover_overlay, "modulate:a", 1.0, 0.32)


func _apply_ending_badge_color(col: Color) -> void:
	var panels: Array[Control] = [gameover_icon_wrap, gameover_reason_panel]
	for panel_node in panels:
		var style: StyleBox = panel_node.get_theme_stylebox("panel")
		if style is StyleBoxFlat:
			var dup: StyleBoxFlat = (style as StyleBoxFlat).duplicate() as StyleBoxFlat
			dup.bg_color = col
			panel_node.add_theme_stylebox_override("panel", dup)


func _record_highscore(days_val: int, season: String, ending_title: String) -> void:
	_highscores.append({
		"days": days_val,
		"season": season,
		"farm": _farm_name,
		"ending": ending_title,
	})
	_highscores.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("days", 0)) > int(b.get("days", 0))
	)
	if _highscores.size() > MAX_HIGHSCORES:
		_highscores.resize(MAX_HIGHSCORES)


func _update_title_best() -> void:
	if _best_days > 0 or not _unlocked_endings.is_empty():
		var word := "Tag" if _best_days == 1 else "Tagen"
		title_best_label.text = "Rekord: %d %s  -  Album: %d/%d  -  Enden: %d/%d" % [_best_days, word, _unlocked_chars.size(), EventData.CHARACTER_ORDER.size(), _unlocked_endings.size(), EventData.TOTAL_ENDINGS]
		title_best_label.visible = true
	else:
		title_best_label.visible = false


func _load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		_best_days = int(cfg.get_value("progress", "best_days", 0))
		var saved_endings: Array = cfg.get_value("progress", "endings", [])
		_unlocked_endings.clear()
		for e in saved_endings:
			var eid := str(e)
			if not _unlocked_endings.has(eid):
				_unlocked_endings.append(eid)

		_unlocked_chars.clear()
		_unlocked_chars.append("mucki")
		var saved_chars: Array = cfg.get_value("progress", "characters", ["mucki"])
		for ch in saved_chars:
			var chid := str(ch)
			if EventData.CHARACTERS.has(chid) and not _unlocked_chars.has(chid):
				_unlocked_chars.append(chid)

		_highscores.clear()
		var saved_hs: Array = cfg.get_value("progress", "highscores", [])
		for h in saved_hs:
			if h is Dictionary:
				_highscores.append(h)
		# Migration älterer Speicherstände ohne Liste
		if _highscores.is_empty() and _best_days > 0:
			_highscores.append({"days": _best_days, "season": "Frühling", "ending": "Bisheriger Rekord"})

		_sound_enabled = bool(cfg.get_value("settings", "sound_enabled", true))
		_sound_volume = clampf(float(cfg.get_value("settings", "sound_volume", 0.8)), 0.0, 1.0)
		var saved_farm := str(cfg.get_value("settings", "farm_name", "")).strip_edges()
		if saved_farm != "":
			_farm_name = saved_farm
	else:
		_farm_name = EventData.FARM_NAMES[randi() % EventData.FARM_NAMES.size()]

	sound_fx.enabled = _sound_enabled
	sound_fx.set_volume(_sound_volume)


func _save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "best_days", _best_days)
	cfg.set_value("progress", "endings", _unlocked_endings)
	cfg.set_value("progress", "characters", _unlocked_chars)
	cfg.set_value("progress", "highscores", _highscores)
	cfg.set_value("settings", "sound_enabled", _sound_enabled)
	cfg.set_value("settings", "sound_volume", _sound_volume)
	cfg.set_value("settings", "farm_name", _farm_name)
	cfg.save(SAVE_PATH)
