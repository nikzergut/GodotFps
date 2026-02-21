extends CharacterBody3D

@export var speed: float = 10.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002
@export var fov_min: float = 60.0
@export var fov_max: float = 110.0
@export var fov_sensitivity: float = 2.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var coyote_timer: float = 0.0
@export var coyote_time: float = 1
var can_jump: bool = true  # Блокировка повторных прыжков

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

func _ready():
	if head == null or camera == null:
		push_error("Head or Camera3D missing!")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float):
	floor_snap_length = 0.2
	
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Coyote time
	if is_on_floor():
		coyote_timer = coyote_time
		can_jump = true  # Разблокировка на земле
	else:
		coyote_timer -= delta

	# Прыжок: только если разрешено
	if Input.is_action_just_pressed("ui_accept") and can_jump and (is_on_floor() or coyote_timer > 0):
		velocity.y = jump_velocity
		can_jump = false  # БЛОКИРУЕМ повторные прыжки
		coyote_timer = 0.0

	# Движение относительно камеры
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if input_dir != Vector2.ZERO:
		var cam_forward = head.global_transform.basis.z.normalized()
		cam_forward.y = 0
		cam_forward = cam_forward.normalized()
		
		var cam_right = head.global_transform.basis.x.normalized()
		cam_right.y = 0
		cam_right = cam_right.normalized()
		
		var direction := (cam_right * input_dir.x + cam_forward * input_dir.y).normalized()
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()

func _input(event: InputEvent):
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		head.rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

	# FOV колёсиком
	if event is InputEventMouseButton and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera.fov = clamp(camera.fov - fov_sensitivity, fov_min, fov_max)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera.fov = clamp(camera.fov + fov_sensitivity, fov_min, fov_max)

	if Input.is_action_just_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
