extends Node3D

@export var damage: int = 25
@export var fire_rate: float = 0.1
@export var max_distance: float = 1000.0

# базовая прибавка к отдаче за выстрел (в пикселях)
@export var base_recoil_up: float = 4.0
@export var base_recoil_side: float = 3.0

# максимальная сила отдачи
@export var max_recoil_up: float = 16.0
@export var max_recoil_side: float = 12.0

@export var recoil_return_speed: float = 12.0

@onready var head: Node3D = get_parent()
@onready var camera: Camera3D = head.get_node("Camera3D") as Camera3D
@onready var gun_model: Node3D = $GunModel
@onready var gun_aim: Control = $GunAim
@onready var fire_timer: Timer = Timer.new()

var exclude_rids: Array[RID] = []
var is_firing_held: bool = false

var aim_offset: Vector2 = Vector2.ZERO

# накопленная мощность отдачи (растёт пока шмаляешь, с лимитом)
var current_recoil_up: float = 0.0
var current_recoil_side: float = 0.0

func _ready() -> void:
	var player := head.get_parent()
	if player and player is CollisionObject3D:
		exclude_rids.append(player.get_rid())
	exclude_rids = exclude_rids.filter(func(r): return r.is_valid())
	
	add_child(fire_timer)
	fire_timer.one_shot = false
	fire_timer.wait_time = fire_rate
	fire_timer.timeout.connect(_on_fire_timer_timeout)

	_center_gun_aim()

func _process(delta: float) -> void:
	# всегда плавно возвращаем прицел к центру
	aim_offset = aim_offset.lerp(Vector2.ZERO, recoil_return_speed * delta)
	_update_gun_aim_position()

func shoot_once() -> void:
	if camera == null or gun_aim == null:
		return
	
	var space_state := get_world_3d().direct_space_state
	
	# экранная позиция второго прицела
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var aim_screen_pos: Vector2 = gun_aim.position + gun_aim.size * 0.5
	aim_screen_pos.x = clamp(aim_screen_pos.x, 0.0, viewport_size.x)
	aim_screen_pos.y = clamp(aim_screen_pos.y, 0.0, viewport_size.y)
	
	# луч из камеры через экранную точку GunAim
	var origin: Vector3 = camera.project_ray_origin(aim_screen_pos)
	var dir: Vector3 = camera.project_ray_normal(aim_screen_pos).normalized()
	var end: Vector3 = origin + dir * max_distance
	
	var query := PhysicsRayQueryParameters3D.create(origin, end)
	query.exclude = exclude_rids
	query.collide_with_bodies = true
	query.collide_with_areas = false
	
	var result := space_state.intersect_ray(query)
	if result:
		var collider = result.collider
		if collider and collider.has_method("take_damage"):
			collider.take_damage(damage)
		print("Hit: ", collider, " at ", result.position)
	
	_apply_visual_recoil()

func _apply_visual_recoil() -> void:
	# 1) накапливаем мощность отдачи с лимитом
	current_recoil_up = clamp(current_recoil_up + base_recoil_up, 0.0, max_recoil_up)
	current_recoil_side = clamp(current_recoil_side + base_recoil_side, 0.0, max_recoil_side)
	
	# 2) смещение с рандомом вокруг накопленных значений
	var vert_factor := randf_range(0.6, 1.0)
	var horiz_factor := randf_range(0.4, 1.0)
	var side_dir: float = -1.0 if randf() < 0.5 else 1.0
	
	aim_offset.y -= current_recoil_up * vert_factor
	aim_offset.x += current_recoil_side * horiz_factor * side_dir

func _center_gun_aim() -> void:
	if gun_aim == null:
		return
	var viewport_size := get_viewport().get_visible_rect().size
	var half_size := gun_aim.size / 2.0
	gun_aim.position = viewport_size * 0.5 - half_size
	aim_offset = Vector2.ZERO
	current_recoil_up = 0.0
	current_recoil_side = 0.0

func _update_gun_aim_position() -> void:
	if gun_aim == null:
		return
	var viewport_size := get_viewport().get_visible_rect().size
	var half_size := gun_aim.size / 2.0
	var base_pos := viewport_size * 0.5 - half_size
	var pos := base_pos + aim_offset
	pos.x = round(pos.x)
	pos.y = round(pos.y)
	gun_aim.position = pos
	gun_aim.queue_redraw()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot"):
		is_firing_held = true
		shoot_once()
		fire_timer.stop()
		fire_timer.wait_time = fire_rate
		fire_timer.start()
	
	if event.is_action_released("shoot"):
		is_firing_held = false
		fire_timer.stop()
		# после паузы можно сбросить накопленную мощность, чтобы новая очередь начиналась мягко
		current_recoil_up = 0.0
		current_recoil_side = 0.0

func _on_fire_timer_timeout() -> void:
	if is_firing_held:
		shoot_once()
