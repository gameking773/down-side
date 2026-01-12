extends CharacterBody3D

@onready var camera_top: Camera3D = $"camera-top"
@onready var camera_side: Camera3D = $"camera-side"

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

var is2d:bool = true

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor() and is2d:
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	var input_dir := Input.get_vector("move-left", "move-right", "move-up", "move-down")
	print(input_dir)
	
	
	if is2d:
		# translation mouvements gauche/droite à haut/bas
		input_dir.y = -input_dir.x
		# cancel des mouvements haut/bas
		input_dir.x = 0
		
	
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	print(camera_top.current, camera_side.current)

	move_and_slide()

func _input(event: InputEvent) -> void:
	# switch de la 2d - 3d et vice versa
	if Input.is_action_just_pressed("ocarina"):
		is2d = !is2d
		camera_top.current = !is2d
		camera_side.current = is2d
