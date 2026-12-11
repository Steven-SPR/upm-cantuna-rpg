class_name Atrio
extends Node2D

signal arrived_at_friar
signal despair_reached
signal invocation_requested

const NIGHT_COLOR := Color(0.22, 0.26, 0.48)
const MUTTERS: Dictionary = {
	3: "Pesan más de lo que imaginaba.",
	6: "Apenas se nota lo que he hecho...",
	9: "No me alcanzará la noche.",
}

@export var stones_to_despair: int = 10
@export var max_work_seconds: float = 120.0
@export var entry_start_pos: Vector2 = Vector2(220, 847)
@export var friar_talk_pos: Vector2 = Vector2(389, 847)
@export var walk_arrive_threshold: float = 80.0

@onready var player: Cantuna = $Cantuna
@onready var zone: AtrioZone = $AtrioZone
@onready var bonfire: Bonfire = $Bonfire
@onready var friar: Node2D = $Friar
@onready var devil: Node2D = $Devil
@onready var night: CanvasModulate = $NightTint
@onready var camera: Camera2D = $Cantuna/Camera2D
@onready var hud: CanvasLayer = $HUD
@onready var progress: ProgressBar = %Progress
@onready var progress_label: Label = %ProgressLabel
@onready var hint_label: Label = %HintLabel

var _despair_fired: bool = false
var _hint_tween: Tween
var _waiting_for_friar: bool = false
var _friar_notified: bool = false


func _ready() -> void:
	zone.stone_placed.connect(_on_stone_placed)
	player.stone_dropped.connect(func() -> void: _shake_camera(0.12, 1.5))
	bonfire.invocation_requested.connect(func() -> void: invocation_requested.emit())
	bonfire.premature_interaction.connect(func() -> void: show_hint("Aún me quedan fuerzas. Debo seguir."))

	devil.visible = false
	devil.modulate.a = 0.0
	friar.visible = true
	hint_label.modulate.a = 0.0
	progress.max_value = zone.total_stones_needed
	progress.value = 0
	_update_progress_label(0, zone.total_stones_needed)
	hud.visible = false
	set_player_enabled(false)


func _process(_delta: float) -> void:
	if not _waiting_for_friar or _friar_notified:
		return
	if player.global_position.distance_to(friar_talk_pos) <= walk_arrive_threshold:
		_friar_notified = true
		_waiting_for_friar = false
		arrived_at_friar.emit()


func set_player_enabled(value: bool) -> void:
	player.input_enabled = value


func set_night(on: bool, duration: float = 0.0) -> void:
	var target: Color = NIGHT_COLOR if on else Color.WHITE
	if duration <= 0.0:
		night.color = target
	else:
		create_tween().tween_property(night, "color", target, duration)


func begin_entrance_walk() -> void:
	_waiting_for_friar = true
	_friar_notified = false
	friar.visible = true
	player.global_position = entry_start_pos
	player.velocity = Vector2.ZERO
	set_player_enabled(true)
	show_hint("Te llamaron al atrio. Muévete con WASD / Flechas hacia el Fraile.", 4.5)


func begin_work() -> void:
	_waiting_for_friar = false
	friar.visible = false
	hud.visible = true
	set_player_enabled(true)
	get_tree().create_timer(max_work_seconds).timeout.connect(_fire_despair)


func arm_bonfire() -> void:
	bonfire.arm()
	show_hint("La fogata te llama...", 3.0)


func play_invocation() -> void:
	hud.visible = false
	bonfire.turn_infernal()
	_shake_camera(1.2, 4.0)
	devil.visible = true
	var tw := create_tween()
	tw.tween_interval(0.8)
	tw.tween_property(devil, "modulate:a", 1.0, 1.5)
	await tw.finished


func show_hint(text: String, seconds: float = 2.5) -> void:
	if _hint_tween:
		_hint_tween.kill()
	hint_label.text = text
	hint_label.modulate.a = 1.0
	_hint_tween = create_tween()
	_hint_tween.tween_interval(seconds)
	_hint_tween.tween_property(hint_label, "modulate:a", 0.0, 0.6)


func _on_stone_placed(placed: int, total: int) -> void:
	create_tween().tween_property(progress, "value", float(placed), 0.25)
	_update_progress_label(placed, total)
	if MUTTERS.has(placed):
		show_hint(MUTTERS[placed])
	if placed >= stones_to_despair:
		_fire_despair()


func _update_progress_label(placed: int, total: int) -> void:
	progress_label.text = "Atrio: %d / %d" % [placed, total]


func _fire_despair() -> void:
	if _despair_fired:
		return
	_despair_fired = true
	despair_reached.emit()


func _shake_camera(duration: float, strength: float) -> void:
	var tw := create_tween()
	var steps: int = maxi(int(duration / 0.04), 1)
	for i in steps:
		var off := Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
		tw.tween_property(camera, "offset", off, 0.04)
	tw.tween_property(camera, "offset", Vector2.ZERO, 0.05)
