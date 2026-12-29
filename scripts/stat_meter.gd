class_name StatMeter
extends VBoxContainer
## Ein einzelner Reigns-Statuswert mit Medaillon-Rahmen, gefülltem Icon, Vorschau-Punkt und Partikel-Burst.

const ICON_SIZE := 62.0
const COLOR_NORMAL := Color("FDF3DC")
const COLOR_BG_ICON := Color(0.24, 0.14, 0.08, 0.48)
const COLOR_UP := Color("88E08A")
const COLOR_DOWN := Color("FF7E67")
const COLOR_DANGER := Color("FF6B5A")
const COLOR_DOT_NORMAL := Color("FFF6E0")

@onready var preview_slot: Control = $PreviewSlot
@onready var preview_dot: Panel = $PreviewSlot/PreviewDot
@onready var medallion: Panel = $Medallion
@onready var icon_frame: Control = $Medallion/IconFrame
@onready var bg_icon: TextureRect = $Medallion/IconFrame/BgIcon
@onready var fill_clip: Control = $Medallion/IconFrame/FillClip
@onready var fg_icon: TextureRect = $Medallion/IconFrame/FillClip/FgIcon
@onready var burst_particles: CPUParticles2D = $Medallion/BurstParticles
@onready var mini_bar_bg: ColorRect = $MiniBarBg
@onready var mini_bar_fill: ColorRect = $MiniBarBg/MiniBarFill
@onready var name_label: Label = $NameLabel

var stat_key: String = ""
var current_value: float = 50.0
var _display_value: float = 50.0
var _value_tween: Tween
var _flash_tween: Tween
var _dot_tween: Tween
var _pulse_time: float = 0.0
var _in_danger: bool = false


func _ready() -> void:
	preview_dot.scale = Vector2.ZERO
	preview_dot.pivot_offset = preview_dot.size * 0.5
	preview_dot.modulate.a = 0.0
	_apply_fill(_display_value)


func setup(key: String, label_text: String, icon_tex: Texture2D, particle_tex: Texture2D = null) -> void:
	stat_key = key
	name_label.text = label_text
	bg_icon.texture = icon_tex
	fg_icon.texture = icon_tex
	bg_icon.modulate = COLOR_BG_ICON
	fg_icon.modulate = COLOR_NORMAL
	if particle_tex != null:
		burst_particles.texture = particle_tex
	_apply_fill(current_value)


func set_value(new_val: float, animate: bool = true) -> void:
	var old_val := current_value
	current_value = clampf(new_val, 0.0, 100.0)
	_in_danger = (current_value <= 20.0 or current_value >= 80.0)

	if _value_tween and _value_tween.is_valid():
		_value_tween.kill()

	if animate:
		_value_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_value_tween.tween_method(_apply_fill, _display_value, current_value, 0.42)
		var delta_val := current_value - old_val
		if absf(delta_val) >= 0.5:
			_flash_change(delta_val > 0.0, absf(delta_val) >= 12.0)
	else:
		_apply_fill(current_value)
		fg_icon.modulate = COLOR_NORMAL
		mini_bar_fill.color = COLOR_NORMAL
		medallion.scale = Vector2.ONE


func set_preview_strength(abs_delta: int) -> void:
	if _dot_tween and _dot_tween.is_valid():
		_dot_tween.kill()

	_dot_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if abs_delta <= 0:
		_dot_tween.tween_property(preview_dot, "scale", Vector2.ZERO, 0.14)
		_dot_tween.parallel().tween_property(preview_dot, "modulate:a", 0.0, 0.12)
	else:
		var target_scale := 1.05 if abs_delta >= 15 else 0.62
		preview_dot.modulate = COLOR_DOT_NORMAL
		_dot_tween.tween_property(preview_dot, "scale", Vector2(target_scale, target_scale), 0.18)
		_dot_tween.parallel().tween_property(preview_dot, "modulate:a", 1.0, 0.14)


func set_danger_highlight(active: bool) -> void:
	if active:
		fg_icon.modulate = COLOR_DANGER
		mini_bar_fill.color = COLOR_DANGER
	else:
		fg_icon.modulate = COLOR_NORMAL
		mini_bar_fill.color = COLOR_NORMAL


func _process(delta: float) -> void:
	if _in_danger:
		_pulse_time += delta * 5.2
		var pulse := 0.5 + 0.5 * sin(_pulse_time)
		medallion.pivot_offset = medallion.size * 0.5
		var s := 1.0 + pulse * 0.065
		medallion.scale = Vector2(s, s)
		if _flash_tween == null or not _flash_tween.is_valid():
			fg_icon.modulate = COLOR_NORMAL.lerp(COLOR_DANGER, pulse * 0.6)
			mini_bar_fill.color = fg_icon.modulate
	elif _flash_tween == null or not _flash_tween.is_valid():
		medallion.scale = medallion.scale.lerp(Vector2.ONE, minf(1.0, delta * 12.0))


func _apply_fill(val: float) -> void:
	_display_value = clampf(val, 0.0, 100.0)
	var ratio := _display_value / 100.0
	var fill_h := ICON_SIZE * ratio
	var top_offset := ICON_SIZE - fill_h

	fill_clip.position = Vector2(0.0, top_offset)
	fill_clip.size = Vector2(ICON_SIZE, fill_h)
	fg_icon.position = Vector2(0.0, -top_offset)
	fg_icon.size = Vector2(ICON_SIZE, ICON_SIZE)

	var bar_w := mini_bar_bg.size.x if mini_bar_bg.size.x > 0.0 else mini_bar_bg.custom_minimum_size.x
	var bar_h := mini_bar_bg.size.y if mini_bar_bg.size.y > 0.0 else mini_bar_bg.custom_minimum_size.y
	mini_bar_fill.size = Vector2(bar_w * ratio, bar_h)


func _flash_change(is_positive: bool, big_change: bool) -> void:
	if _flash_tween and _flash_tween.is_valid():
		_flash_tween.kill()

	var flash_col := COLOR_UP if is_positive else COLOR_DOWN
	medallion.pivot_offset = medallion.size * 0.5
	_flash_tween = create_tween()
	_flash_tween.tween_property(fg_icon, "modulate", flash_col, 0.1)
	_flash_tween.parallel().tween_property(mini_bar_fill, "color", flash_col, 0.1)
	_flash_tween.parallel().tween_property(medallion, "scale", Vector2(1.16 if big_change else 1.1, 1.16 if big_change else 1.1), 0.12)
	_flash_tween.tween_property(fg_icon, "modulate", COLOR_NORMAL, 0.36)
	_flash_tween.parallel().tween_property(mini_bar_fill, "color", COLOR_NORMAL, 0.36)
	_flash_tween.parallel().tween_property(medallion, "scale", Vector2.ONE, 0.25)

	burst_particles.color = flash_col
	burst_particles.amount = 10 if big_change else 5
	burst_particles.restart()
	burst_particles.emitting = true
