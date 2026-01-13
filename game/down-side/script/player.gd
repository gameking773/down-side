extends CharacterBody3D

@onready var camera_top: Camera3D = $"camera-top"
@onready var camera_side: Camera3D = $"camera-side"
@onready var sprite: AnimatedSprite3D = $sprite
@onready var animation_player: AnimationPlayer = $AnimationPlayer

@onready var pivot: Node3D = $pivot
@onready var sprite_top: AnimatedSprite3D = $pivot/sprite_top
@onready var ocarina: Sprite3D = $pivot/ocarina


const SPEED := 5
const SPEED_FRICTION := 1.0
const JUMP_VELOCITY := 4.5
const cooldown_dash := 1

var state_is2d := true
var in_action := false
var look_left := false
var can_dash := true

var spawnpoint := Vector3(0,0,0)

func _ready() -> void:
	ocarina.modulate.a = 0

func kill() -> void:
	position = spawnpoint

func set_spawn(pos) -> void:
	spawnpoint = pos
	print(pos)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor() and state_is2d and not in_action:
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	var input_dir := Vector2(0,0)
	if not in_action:
		input_dir = Input.get_vector("move-left", "move-right", "move-up", "move-down")
	
	# mouvement du joueur si 2d ou 3d
	if state_is2d:
		# translation mouvements gauche/droite à haut/bas
		input_dir.y = -input_dir.x
		# cancel des mouvements haut/bas
		input_dir.x = 0
	else:
		# dash du joueur
		if Input.is_action_just_pressed("dash") and can_dash:
			can_dash = false
			in_action = true
			velocity += -pivot.global_transform.basis.z * 27.0
			await get_tree().create_timer(0.4).timeout
			in_action = false
			# cooldown du dash
			await get_tree().create_timer(cooldown_dash).timeout
			can_dash = true
	
	# flip du sprite du joueur (à gauche ou à droite)
	if input_dir.y == 1: # plr va à gauche
		look_left = true
	elif input_dir.y == -1: # plr va à droite
		look_left = false
	
	# mouvement du joueur
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	# switch de la 2d - 3d et vice versa
	if Input.is_action_just_pressed("ocarina"):
		in_action = true
		
		animation_player.play("ocarina")
		await animation_player.current_animation_changed
		
		state_is2d = !state_is2d
		camera_top.current = !state_is2d
		camera_side.current = state_is2d
		sprite.visible = state_is2d
		sprite_top.visible = !state_is2d
		
		in_action = false
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		
		# rotation du joueur top down en fonction de là ou le joueur va
		if not state_is2d:
			pivot.rotation.y = atan2(direction.x, direction.z) + deg_to_rad(180)
	else:
		velocity.x = move_toward(velocity.x, 0, 1/SPEED_FRICTION)
		velocity.z = move_toward(velocity.z, 0, 1/SPEED_FRICTION)

	# handle animation du joueur
	if not in_action:
		if not is_on_floor():
			animation_player.play('airborne')
		elif velocity != Vector3(0.0, 0.0, 0.0):
			sprite_top.play("walk")
			animation_player.play('run')
		else:
			sprite_top.play("idle")
			animation_player.play('idle')
	
	sprite.flip_h = look_left
	
	# Pousser les objets
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		
		if collider is RigidBody3D:
			var push_dir = -collision.get_normal()
			push_dir.y = 0
			
			collider.apply_central_impulse(Vector3(push_dir.x, push_dir.y, push_dir.z)*2)
			
	move_and_slide()

func _input(_event: InputEvent) -> void:
	# DEBUG : ferme la fenêtre pour (aller plus vite)
	if Input.is_action_just_pressed("debug-leave"):
		get_tree().quit()
