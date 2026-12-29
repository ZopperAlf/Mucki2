class_name EventCard
extends Control
## Wischbare Ereigniskarte mit Pergament-Textur, dynamischem Schatten, Farb-Glow, Atmen und Flip-Eintritt.

signal preview_changed(direction: int)
signal drag_progress_changed(progress: float)
signal swiped(direction: int)

const SWIPE_THRESHOLD := 125.0
const FLICK_VELOCITY := 900.0
const MAX_ROTATION_DEG := 17.0
const MAX_DRAG_PREVIEW := 20.0
const BASE_SHADOW_OFFSET := Vector2(6.0, 16.0)
const COLOR_GLOW_LEFT := Color(0.84, 0.43, 0.28, 1.0)
const COLOR_GLOW_RIGHT := Color(0.32, 0.67, 0.39, 1.0)

const MOOD_BADGE_PATHS := {
	"angry": "res://assets/icons/mood_angry.svg",
	"sparkle": "res://assets/icons/mood_sparkle.svg",
	"alert": "res://assets/icons/mood_alert.svg",
}

@onready var card_shadow: Panel = $CardShadow
@onready var card_body: Panel = $CardBody
@onready var drag_glow: Panel = $CardBody/DragGlow
@onready var portrait_rect: TextureRect = $CardBody/Margin/VBox/PortraitFrame/PortraitRect
@onready var mood_badge: TextureRect = $CardBody/Margin/VBox/PortraitFrame/MoodBadge
@onready var left_stamp: PanelContainer = $CardBody/Margin/VBox/PortraitFrame/LeftStamp
@onready var left_stamp_label: Label = $CardBody/Margin/VBox/PortraitFrame/LeftStamp/LeftStampLabel
@onready var right_stamp: PanelContainer = $CardBody/Margin/VBox/PortraitFrame/RightStamp
@onready var right_stamp_label: Label = $CardBody/Margin/VBox/PortraitFrame/RightStamp/RightStampLabel
@onready var speaker_label: Label = $CardBody/Margin/VBox/HeaderRow/SpeakerPill/SpeakerLabel
@onready var tag_pill: PanelContainer = $CardBody/Margin/VBox/HeaderRow/TagPill
@onready var tag_label: Label = $CardBody/Margin/VBox/HeaderRow/TagPill/TagLabel
@onready var event_text_label: Label = $CardBody/Margin/VBox/EventTextLabel

var interactable: bool = false
var _card_data: Dictionary = {}
var _rest_position: Vector2 = Vector2.ZERO
var _base_scale: float = 1.0
var _is_dragging: bool = false
var _drag_start_pointer: Vector2 = Vector2.ZERO
var _drag_offset_x: float = 0.0
var _last_pointer_x: float = 0.0
var _last_pointer_time: int = 0
var _velocity_x: float = 0.0
var _current_preview_dir: int = 0
var _active_tween: Tween
var _nudge_tween: Tween
var _is_exiting: bool = false
var _is_entering: bool = false
var _breath_time: float = 0.0
var _mood_badge_tex := {}


func _ready() -> void:
	_rest_position = position
	pivot_offset = Vector2(size.x * 0.5, size.y * 1.15)
	for k in MOOD_BADGE_PATHS.keys():
		if ResourceLoader.exists(MOOD_BADGE_PATHS[k]):
			_mood_badge_tex[k] = load(MOOD_BADGE_PATHS[k]) as Texture2D
	_set_stamp_alpha(0.0, 0.0)
	_set_glow(0.0)


func _process(delta: float) -> void:
	# Sanftes lebendiges Schweben im Ruhezustand
	if interactable and not _is_dragging and not _is_exiting and not _is_entering:
		if _nudge_tween == null or not _nudge_tween.is_valid():
			_breath_time += delta * 1.65
			var bob_y := sin(_breath_time) * 4.0
			position = _rest_position + Vector2(0.0, bob_y)
			card_shadow.position = BASE_SHADOW_OFFSET + Vector2(0.0, -bob_y * 0.6)


func set_rest_position(pos: Vector2) -> void:
	_rest_position = pos
	position = pos
	pivot_offset = Vector2(size.x * 0.5, size.y * 1.15)


func set_base_scale(s: float) -> void:
	_base_scale = s
	scale = Vector2(_base_scale, _base_scale)


func load_card(data: Dictionary, portrait_tex: Texture2D) -> void:
	_card_data = data
	speaker_label.text = str(data.get("speaker", "Hof")).to_upper()
	event_text_label.text = str(data.get("text", ""))
	left_stamp_label.text = str(data.get("left_label", "Links"))
	right_stamp_label.text = str(data.get("right_label", "Rechts"))
	portrait_rect.texture = portrait_tex
	_apply_portrait_variant(data)

	var tag_text := str(data.get("tag", ""))
	if tag_text != "":
		tag_pill.visible = true
		tag_label.text = tag_text
		var style := tag_pill.get_theme_stylebox("panel")
		if style is StyleBoxFlat:
			var dup := (style as StyleBoxFlat).duplicate() as StyleBoxFlat
			dup.bg_color = EventData.TAG_STYLES.get(tag_text, Color("7D4E9E"))
			tag_pill.add_theme_stylebox_override("panel", dup)
	else:
		tag_pill.visible = false

	reset_visuals()


func reset_visuals() -> void:
	_kill_tweens()
	_is_dragging = false
	_is_exiting = false
	_is_entering = false
	_drag_offset_x = 0.0
	_velocity_x = 0.0
	_current_preview_dir = 0
	position = _rest_position
	rotation = 0.0
	scale = Vector2(_base_scale, _base_scale)
	modulate = Color.WHITE
	card_shadow.position = BASE_SHADOW_OFFSET
	_set_stamp_alpha(0.0, 0.0)
	_set_glow(0.0)
	emit_signal("preview_changed", 0)
	emit_signal("drag_progress_changed", 0.0)


func play_enter_animation(from_back_pos: Vector2, from_scale: float = 0.93) -> void:
	_kill_tweens()
	_is_exiting = false
	_is_entering = true
	position = from_back_pos
	scale = Vector2(0.18 * _base_scale, from_scale * _base_scale)
	rotation = 0.0
	modulate = Color(0.95, 0.92, 0.87, 1.0)
	card_shadow.position = BASE_SHADOW_OFFSET
	_set_stamp_alpha(0.0, 0.0)
	_set_glow(0.0)

	_active_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_active_tween.tween_property(self, "position", _rest_position, 0.28)
	_active_tween.parallel().tween_property(self, "scale", Vector2(_base_scale, _base_scale), 0.28)
	_active_tween.parallel().tween_property(self, "modulate", Color.WHITE, 0.22)
	_active_tween.tween_callback(func() -> void: _is_entering = false)


func play_nudge_hint() -> void:
	if not interactable or _is_dragging or _is_exiting:
		return
	if _nudge_tween and _nudge_tween.is_valid():
		_nudge_tween.kill()
	_nudge_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_nudge_tween.tween_interval(0.55)
	_nudge_tween.tween_property(self, "position", _rest_position + Vector2(-26.0, 3.0), 0.26)
	_nudge_tween.parallel().tween_property(self, "rotation", deg_to_rad(-3.2), 0.26)
	_nudge_tween.tween_property(self, "position", _rest_position + Vector2(26.0, 3.0), 0.42)
	_nudge_tween.parallel().tween_property(self, "rotation", deg_to_rad(3.2), 0.42)
	_nudge_tween.tween_property(self, "position", _rest_position, 0.28)
	_nudge_tween.parallel().tween_property(self, "rotation", 0.0, 0.28)


func commit_swipe(direction: int) -> void:
	if _is_exiting or direction == 0:
		return
	_is_exiting = true
	_is_entering = false
	_is_dragging = false
	interactable = false
	_kill_tweens()

	var target_x := _rest_position.x + float(direction) * 760.0
	var target_y := _rest_position.y + 115.0
	var target_rot := deg_to_rad(float(direction) * 26.0)

	_set_stamp_alpha(1.0 if direction < 0 else 0.0, 1.0 if direction > 0 else 0.0)
	_set_glow(float(direction))
	emit_signal("preview_changed", 0)
	emit_signal("drag_progress_changed", float(direction))

	_active_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_active_tween.tween_property(self, "position", Vector2(target_x, target_y), 0.26)
	_active_tween.parallel().tween_property(self, "rotation", target_rot, 0.26)
	_active_tween.parallel().tween_property(self, "modulate:a", 0.0, 0.24)
	_active_tween.tween_callback(func() -> void: emit_signal("swiped", direction))


func get_current_data() -> Dictionary:
	return _card_data


func _gui_input(event: InputEvent) -> void:
	if not interactable or _is_exiting:
		return

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_begin_drag(mb.global_position)
			accept_event()
		elif _is_dragging:
			_end_drag()
			accept_event()
	elif event is InputEventMouseMotion and _is_dragging:
		var mm := event as InputEventMouseMotion
		_update_drag(mm.global_position)
		accept_event()


func _begin_drag(global_pos: Vector2) -> void:
	_kill_tweens()
	_is_entering = false
	_is_dragging = true
	_drag_start_pointer = global_pos
	_last_pointer_x = global_pos.x
	_last_pointer_time = Time.get_ticks_msec()
	_velocity_x = 0.0


func _update_drag(global_pos: Vector2) -> void:
	var now := Time.get_ticks_msec()
	var dt := maxf(0.004, float(now - _last_pointer_time) / 1000.0)
	var inst_vel := (global_pos.x - _last_pointer_x) / dt
	_velocity_x = lerpf(_velocity_x, inst_vel, 0.45)
	_last_pointer_x = global_pos.x
	_last_pointer_time = now

	_drag_offset_x = global_pos.x - _drag_start_pointer.x
	_apply_drag_transform(_drag_offset_x)


func _end_drag() -> void:
	_is_dragging = false
	var should_commit := false
	var dir := 0

	if absf(_drag_offset_x) >= SWIPE_THRESHOLD:
		should_commit = true
		dir = 1 if _drag_offset_x > 0.0 else -1
	elif absf(_drag_offset_x) >= 48.0 and absf(_velocity_x) >= FLICK_VELOCITY and signf(_velocity_x) == signf(_drag_offset_x):
		should_commit = true
		dir = 1 if _velocity_x > 0.0 else -1

	if should_commit:
		commit_swipe(dir)
	else:
		_spring_back()


func _apply_drag_transform(offset_x: float) -> void:
	var clamped_x := clampf(offset_x, -260.0, 260.0)
	var progress := clampf(offset_x / SWIPE_THRESHOLD, -1.0, 1.0)
	var arc_y := absf(clamped_x) * 0.085

	position = _rest_position + Vector2(clamped_x, arc_y)
	rotation = deg_to_rad(progress * MAX_ROTATION_DEG)
	card_shadow.position = BASE_SHADOW_OFFSET + Vector2(-progress * 18.0, 10.0 * absf(progress))

	var left_alpha := clampf((-offset_x - MAX_DRAG_PREVIEW) / 70.0, 0.0, 1.0)
	var right_alpha := clampf((offset_x - MAX_DRAG_PREVIEW) / 70.0, 0.0, 1.0)
	_set_stamp_alpha(left_alpha, right_alpha)
	_set_glow(progress)

	var new_dir := 0
	if offset_x <= -MAX_DRAG_PREVIEW:
		new_dir = -1
	elif offset_x >= MAX_DRAG_PREVIEW:
		new_dir = 1

	if new_dir != _current_preview_dir:
		_current_preview_dir = new_dir
		emit_signal("preview_changed", _current_preview_dir)

	emit_signal("drag_progress_changed", progress)


func _spring_back() -> void:
	_kill_tweens()
	_drag_offset_x = 0.0
	_velocity_x = 0.0
	if _current_preview_dir != 0:
		_current_preview_dir = 0
		emit_signal("preview_changed", 0)
	emit_signal("drag_progress_changed", 0.0)

	_active_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_active_tween.tween_property(self, "position", _rest_position, 0.28)
	_active_tween.parallel().tween_property(self, "rotation", 0.0, 0.28)
	_active_tween.parallel().tween_property(card_shadow, "position", BASE_SHADOW_OFFSET, 0.28)
	_active_tween.parallel().tween_property(left_stamp, "modulate:a", 0.0, 0.14)
	_active_tween.parallel().tween_property(right_stamp, "modulate:a", 0.0, 0.14)
	_active_tween.parallel().tween_property(drag_glow, "modulate:a", 0.0, 0.18)


func _set_stamp_alpha(left_a: float, right_a: float) -> void:
	left_stamp.modulate.a = left_a
	right_stamp.modulate.a = right_a


func _set_glow(progress: float) -> void:
	var mag := clampf((absf(progress) - 0.12) / 0.88, 0.0, 1.0)
	if mag <= 0.0:
		drag_glow.modulate.a = 0.0
		return
	var col := COLOR_GLOW_LEFT if progress < 0.0 else COLOR_GLOW_RIGHT
	drag_glow.modulate = Color(col.r, col.g, col.b, mag * 0.85)


func _kill_tweens() -> void:
	if _active_tween and _active_tween.is_valid():
		_active_tween.kill()
	if _nudge_tween and _nudge_tween.is_valid():
		_nudge_tween.kill()


func _apply_portrait_variant(data: Dictionary) -> void:
	# Standard-Ansicht für Nicht-Mucki-Bilder
	var portrait_key := str(data.get("portrait", ""))
	var is_mucki := portrait_key == "mucki" or portrait_key == "mucki_evil"

	var p_size := portrait_rect.size if portrait_rect.size.x > 10.0 else Vector2(488.0, 405.0)
	portrait_rect.pivot_offset = p_size * 0.5
	portrait_rect.rotation = 0.0
	portrait_rect.scale = Vector2.ONE
	portrait_rect.flip_h = false
	portrait_rect.modulate = Color.WHITE
	mood_badge.visible = false

	if not is_mucki:
		return

	var variant := str(data.get("portrait_variant", ""))
	if variant == "":
		var cid := str(data.get("id", ""))
		var h := absi(cid.hash()) % 3
		if portrait_key == "mucki_evil":
			variant = ["angry", "sneaky", "dramatic"][h]
		else:
			variant = ["normal", "innocent", "closeup"][h]

	match variant:
		"mirrored":
			portrait_rect.flip_h = true
			portrait_rect.scale = Vector2(1.06, 1.06)
		"closeup":
			portrait_rect.pivot_offset = Vector2(p_size.x * 0.28, p_size.y * 0.34)
			portrait_rect.scale = Vector2(1.38, 1.38)
			_show_mood_badge("sparkle")
		"innocent":
			portrait_rect.scale = Vector2(1.04, 1.04)
			portrait_rect.modulate = Color(1.04, 1.02, 0.96, 1.0)
			_show_mood_badge("sparkle")
		"sneaky":
			portrait_rect.flip_h = true
			portrait_rect.pivot_offset = Vector2(p_size.x * 0.72, p_size.y * 0.34)
			portrait_rect.scale = Vector2(1.28, 1.28)
			portrait_rect.rotation = deg_to_rad(-2.8)
			portrait_rect.modulate = Color(0.96, 0.89, 0.82, 1.0)
			_show_mood_badge("alert")
		"angry":
			portrait_rect.pivot_offset = Vector2(p_size.x * 0.28, p_size.y * 0.32)
			portrait_rect.scale = Vector2(1.42, 1.42)
			portrait_rect.rotation = deg_to_rad(3.2)
			portrait_rect.modulate = Color(1.04, 0.84, 0.8, 1.0)
			_show_mood_badge("angry")
		"dramatic":
			portrait_rect.flip_h = true
			portrait_rect.pivot_offset = Vector2(p_size.x * 0.72, p_size.y * 0.34)
			portrait_rect.scale = Vector2(1.34, 1.34)
			portrait_rect.rotation = deg_to_rad(2.2)
			portrait_rect.modulate = Color(0.9, 0.88, 0.96, 1.0)
			_show_mood_badge("alert")
		_:
			portrait_rect.scale = Vector2.ONE


func _show_mood_badge(badge_key: String) -> void:
	if _mood_badge_tex.has(badge_key):
		mood_badge.texture = _mood_badge_tex[badge_key]
		mood_badge.visible = true
