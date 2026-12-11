# res://atrio/bonfire.gd
class_name Bonfire
extends Interactable

signal invocation_requested
signal premature_interaction

var armed: bool = false
var _pulse: Tween
@onready var flame: Node2D = $Flame

func _ready() -> void:
	prompt = "Calentarse"

func arm() -> void:
	armed = true
	prompt = "Invocar"
	_pulse = create_tween().set_loops()
	_pulse.tween_property(flame, "scale", Vector2(1.2, 1.2), 0.5)
	_pulse.tween_property(flame, "scale", Vector2.ONE, 0.5)

func interact(_who: Cantuna) -> void:
	if armed:
		enabled = false
		invocation_requested.emit()
	else:
		premature_interaction.emit()

func turn_infernal() -> void:
	if _pulse:
		_pulse.kill()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(flame, "modulate", Color(0.75, 0.2, 1.0), 0.8)
	tw.tween_property(flame, "scale", Vector2(1.8, 1.8), 0.8)
