class_name Interactable
extends Area2D

@export var prompt: String = "Interactuar"
@export var enabled: bool = true


func can_interact(_who: Cantuna) -> bool:
	return enabled


func interact(_who: Cantuna) -> void:
	pass
