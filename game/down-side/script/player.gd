extends CharacterBody3D

@onready var camera_top: Camera3D = $"camera-top"
@onready var camera_side: Camera3D = $"camera-side"

@onready var sprite: AnimatedSprite3D = $sprite
@onready var sprite_top: AnimatedSprite3D = $"sprite_top"
@onready var animation_player: AnimationPlayer = $AnimationPlayer

const SPEED:int = 5
const SPEED_FRICTION:float = 1.0
const JUMP_VELOCITY:float = 4.5

var state_is2d:bool = true
var look_left:bool = false

func _ready() -> void:
	$ocarina.modulate.a = 0

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor() and state_is2d:
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	var input_dir := Input.get_vector("move-left", "move-right", "move-up", "move-down")
	
	# mouvement du joueur si 2d ou 3d
	if state_is2d:
		# translation mouvements gauche/droite à haut/bas
		input_dir.y = -input_dir.x
		# cancel des mouvements haut/bas
		input_dir.x = 0
	
	# flip du sprite du joueur (à gauche ou à droite)
	if input_dir.y == 1: # plr va à gauche
		look_left = true
	elif input_dir.y == -1: # plr va à droite
		look_left = false
	
	# handle animation du joueur
	if not is_on_floor():
		animation_player.play('airborne')
	elif velocity != Vector3(0.0, 0.0, 0.0):
		animation_player.play('run')
	else:
		animation_player.play('idle')
	
	sprite.flip_h = look_left
	
	# mouvement du joueur
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		
		# rotation du joueur top down en fonction de là ou le joueur va
		if not state_is2d:
			sprite_top.rotation.y = atan2(direction.x, direction.z) + deg_to_rad(180)
	else:
		velocity.x = move_toward(velocity.x, 0, 1/SPEED_FRICTION)
		velocity.z = move_toward(velocity.z, 0, 1/SPEED_FRICTION)

	move_and_slide()
	
	# Pousser les objets
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		
		if collider is RigidBody3D:
			var push_dir = -collision.get_normal()
			push_dir.y = 0
			
			collider.apply_central_impulse(Vector3(push_dir.x, push_dir.y, push_dir.z)*2)

func _input(_event: InputEvent) -> void:
	# switch de la 2d - 3d et vice versa
	if Input.is_action_just_pressed("ocarina"):
		animation_player.play("ocarina") # le changement est trop rapide faudrait faire un await ou qlq chose
		state_is2d = !state_is2d
		camera_top.current = !state_is2d
		camera_side.current = state_is2d
		sprite.visible = state_is2d
		sprite_top.visible = !state_is2d
		
	
	# DEBUG : ferme la fenêtre pour (aller plus vite)
	if Input.is_action_just_pressed("debug-leave"):
		get_tree().quit()
