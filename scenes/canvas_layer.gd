extends Control

@export var line_length: float = 10.0
@export var line_width: float = 2.0
@export var color: Color = Color.WHITE

func _draw():
	var center = size / 2
	# Горизонтальная линия
	draw_line(center + Vector2(-line_length, 0), center + Vector2(line_length, 0), color, line_width)
	# Вертикальная
	draw_line(center + Vector2(0, -line_length), center + Vector2(0, line_length), color, line_width)
