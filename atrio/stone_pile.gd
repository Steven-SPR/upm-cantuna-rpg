# res://atrio/stone_pile.gd
class_name StonePile
extends Interactable

func _ready() -> void:
	prompt = "Cargar piedra"

func can_interact(who: Cantuna) -> bool:
	return enabled and not who.carrying

func interact(who: Cantuna) -> void:
	who.pick_stone()
