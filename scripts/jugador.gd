extends CharacterBody2D

@export var velocidad: float = 200.0
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var ultima_direccion: String = "abajo"

func _physics_process(_delta: float) -> void:
	var dir_x := Input.get_axis("ui_left", "ui_right")
	var dir_y := Input.get_axis("ui_up", "ui_down")
	
	# Soporte extra para teclas WASD sin configurar Input Map
	if dir_x == 0:
		dir_x = int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A))
	if dir_y == 0:
		dir_y = int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))

	var direccion := Vector2(dir_x, dir_y).normalized()
	velocity = direccion * velocidad
	move_and_slide()
	
	actualizar_animacion(direccion)

func actualizar_animacion(dir: Vector2) -> void:
	if dir == Vector2.ZERO:
		anim.stop()
		anim.frame = 0
		return

	if abs(dir.x) > abs(dir.y):
		if dir.x > 0:
			ultima_direccion = "derecha"
		else:
			ultima_direccion = "izquierda"
	else:
		if dir.y > 0:
			ultima_direccion = "abajo"
		else:
			ultima_direccion = "arriba"

	anim.play("caminar_" + ultima_direccion)
