class_name Cantuna
extends CharacterBody2D

signal stone_picked_up
signal stone_dropped

@export var speed_free: float = 150.0
@export var speed_loaded: float = 55.0
@export var accel_free: float = 900.0
@export var accel_loaded: float = 140.0
@export var pickup_time: float = 0.6
@export_range(0.0, 0.1) var fatigue_per_stone: float = 0.025
@export_range(0.0, 0.8) var max_fatigue: float = 0.45

var carrying: bool = false
var input_enabled: bool = true
var fatigue: float = 0.0

var _busy: bool = false
var _bob_time: float = 0.0
var _nearby: Array[Interactable] = []

@onready var visual: Node2D = $Visual
@onready var body: AnimatedSprite2D = $Visual/Body
@onready var carried_stone: Node2D = $Visual/CarriedStone
@onready var detector: Area2D = $InteractionDetector
@onready var prompt_label: Label = $PromptLabel


func _ready() -> void:
	carried_stone.visible = false
	detector.area_entered.connect(_on_area_entered)
	detector.area_exited.connect(_on_area_exited)


func _physics_process(delta: float) -> void:
	var dir := Vector2.ZERO
	if input_enabled and not _busy:
		dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")

	var top_speed: float = speed_free
	var accel: float = accel_free
	if carrying:
		top_speed = speed_loaded * (1.0 - fatigue)
		accel = accel_loaded

	velocity = velocity.move_toward(dir * top_speed, accel * delta)
	move_and_slide()
	_animate(delta, top_speed)


func _process(_delta: float) -> void:
	var target := _best_interactable()
	prompt_label.visible = target != null and input_enabled and not _busy
	if target:
		prompt_label.text = "[E] " + target.prompt


func _unhandled_input(event: InputEvent) -> void:
	if not input_enabled or _busy:
		return
	if event.is_action_pressed("interact"):
		var target := _best_interactable()
		if target:
			target.interact(self)
			get_viewport().set_input_as_handled()


func pick_stone() -> void:
	if carrying or _busy:
		return
	_busy = true
	carrying = true
	carried_stone.visible = true
	carried_stone.scale = Vector2(0.3, 0.3)
	var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(carried_stone, "scale", Vector2.ONE, pickup_time)
	await tw.finished
	_busy = false
	stone_picked_up.emit()


func drop_stone() -> void:
	if not carrying:
		return
	carrying = false
	carried_stone.visible = false
	fatigue = minf(fatigue + fatigue_per_stone, max_fatigue)
	stone_dropped.emit()


func _animate(delta: float, top_speed: float) -> void:
	var moving: bool = velocity.length() > 5.0
	if moving:
		if absf(velocity.x) > absf(velocity.y):
			body.play("walk_right" if velocity.x > 0.0 else "walk_left")
		else:
			body.play("walk_down" if velocity.y > 0.0 else "walk_up")

		_bob_time += delta * (5.0 if carrying else 10.0)
		var amp: float = 2.0 if carrying else 1.0
		visual.position.y = -absf(sin(_bob_time)) * amp
	else:
		body.stop()
		body.frame = 0
		visual.position.y = lerpf(visual.position.y, 0.0, 10.0 * delta)

	var lean: float = 0.0
	if carrying and top_speed > 0.0:
		lean = clampf(velocity.x / top_speed, -1.0, 1.0) * 0.08
	visual.rotation = lerp_angle(visual.rotation, lean, 8.0 * delta)


func _best_interactable() -> Interactable:
	var best: Interactable = null
	var best_dist: float = INF
	for it: Interactable in _nearby:
		if not it.can_interact(self):
			continue
		var d: float = global_position.distance_squared_to(it.global_position)
		if d < best_dist:
			best = it
			best_dist = d
	return best


func _on_area_entered(area: Area2D) -> void:
	if area is Interactable:
		_nearby.append(area)


func _on_area_exited(area: Area2D) -> void:
	if area is Interactable:
		_nearby.erase(area)
