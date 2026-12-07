extends Control

@onready var boton_jugar: Button = $boton_jugar

func _ready() -> void:
	boton_jugar.pressed.connect(_al_presionar_jugar)
	boton_jugar.grab_focus()

func _al_presionar_jugar() -> void:
	get_tree().change_scene_to_file("res://escenas/mundo.tscn")
