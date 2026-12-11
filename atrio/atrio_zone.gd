# res://atrio/atrio_zone.gd
class_name AtrioZone
extends Interactable

signal stone_placed(placed: int, total: int)

@export var total_stones_needed: int = 120
@export var columns: int = 8
@export var cell: Vector2 = Vector2(16, 12)

var placed: int = 0

func _ready() -> void:
	prompt = "Colocar piedra"

func can_interact(who: Cantuna) -> bool:
	return enabled and who.carrying

func interact(who: Cantuna) -> void:
	who.drop_stone()
	placed += 1
	queue_redraw()
	stone_placed.emit(placed, total_stones_needed)

func _draw() -> void:
	var rows: int = ceili(float(total_stones_needed) / columns)
	draw_rect(Rect2(Vector2(0, -rows * cell.y), Vector2(columns * cell.x, rows * cell.y)), Color(1, 1, 1, 0.18), false, 1.0)
	for i in placed:
		var col: int = i % columns
		@warning_ignore("integer_division")
		var row: int = i / columns
		var pos := Vector2(col * cell.x, -(row + 1) * cell.y)
		draw_rect(Rect2(pos, cell - Vector2(2, 2)), Color(0.58, 0.52, 0.46))
