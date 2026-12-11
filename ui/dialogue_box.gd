class_name DialogueBox
extends Control

signal finished
signal _advance_requested

@export var chars_per_second: float = 38.0

@onready var name_label: Label = %NameLabel
@onready var text_label: RichTextLabel = %TextLabel
@onready var next_icon: Label = %NextIcon

var _typing: bool = false
var _tween: Tween


func _ready() -> void:
	visible = false
	set_process_unhandled_input(false)


func play(lines: Array[Dictionary]) -> void:
	visible = true
	set_process_unhandled_input(true)
	for line: Dictionary in lines:
		await _show_line(str(line.get("speaker", "")), str(line.get("text", "")))
	visible = false
	set_process_unhandled_input(false)
	finished.emit()


func _show_line(speaker: String, text: String) -> void:
	name_label.text = speaker
	text_label.text = text
	text_label.visible_ratio = 0.0
	next_icon.visible = false
	_typing = true

	_tween = create_tween()
	_tween.tween_property(text_label, "visible_ratio", 1.0, maxf(text.length() / chars_per_second, 0.1))
	_tween.tween_callback(_finish_typing)

	await _advance_requested


func _finish_typing() -> void:
	_typing = false
	text_label.visible_ratio = 1.0
	next_icon.visible = true


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact"):
		return
	get_viewport().set_input_as_handled()
	if _typing:
		_tween.kill()
		_finish_typing()
	else:
		_advance_requested.emit()
