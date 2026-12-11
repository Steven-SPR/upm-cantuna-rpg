extends Node

signal scenario_finished

@onready var atrio: Atrio = %Atrio
@onready var dialogue: DialogueBox = %DialogueBox
@onready var fade: ColorRect = %Fade
@onready var card: Label = %CardLabel


func _ready() -> void:
	fade.color = Color.BLACK
	fade.modulate.a = 1.0
	card.modulate.a = 0.0
	atrio.set_player_enabled(false)

	await _phase_intro()
	await _phase_walk_and_friar()
	await _phase_last_night()
	await _phase_pact()
	await _phase_end()
	scenario_finished.emit()


func _phase_intro() -> void:
	await _show_card("Quito, época colonial.\nEl atrio de San Francisco no avanza.", 2.5)


func _phase_walk_and_friar() -> void:
	atrio.set_night(false)
	await _fade_to(0.0, 0.8)
	atrio.begin_entrance_walk()
	await atrio.arrived_at_friar
	atrio.set_player_enabled(false)
	await dialogue.play(Dialogues.FRAILE)
	await _fade_to(1.0, 0.8)


func _phase_last_night() -> void:
	atrio.friar.visible = false
	atrio.set_night(true)
	await _show_card("La última noche", 1.5)
	await _fade_to(0.0, 1.0)

	atrio.begin_work()
	await atrio.despair_reached
	atrio.set_player_enabled(false)
	await dialogue.play(Dialogues.DESESPERO)
	atrio.arm_bonfire()
	atrio.set_player_enabled(true)

	await atrio.invocation_requested
	atrio.set_player_enabled(false)
	await atrio.play_invocation()


func _phase_pact() -> void:
	await dialogue.play(Dialogues.PACTO)


func _phase_end() -> void:
	await _fade_to(1.0, 1.5)
	await _show_card("Antes del alba...", 2.5)


func _fade_to(alpha: float, duration: float) -> void:
	var tw := create_tween()
	tw.tween_property(fade, "modulate:a", alpha, duration)
	await tw.finished


func _show_card(text: String, hold: float) -> void:
	card.text = text
	card.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(card, "modulate:a", 1.0, 0.8)
	tw.tween_interval(hold)
	tw.tween_property(card, "modulate:a", 0.0, 0.8)
	await tw.finished
