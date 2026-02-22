extends Control

@export var line_length: float = 10.0
@export var line_width: float = 2.0
@export var color: Color = Color.WHITE

func _ready() -> void:
	# гарантируем перерисовку каждый кадр
	set_process(true)

func _process(delta: float) -> void:
	queue_redraw()

func _draw():
	var center := size / 2.0
	# можно слегка сместить на полпикселя для чёткости, но сначала попробуй без этого
	draw_line(center + Vector2(-line_length, 0), center + Vector2(line_length, 0), color, line_width)
	draw_line(center + Vector2(0, -line_length), center + Vector2(0, line_length), color, line_width)
