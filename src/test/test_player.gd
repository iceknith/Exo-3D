extends CharacterBody3D

@export var LOOK_SENSIVITY:float = 0.001
@export var JUMP_VELOCITY:float = 1
@export var SPEED:float = 10
@export var ACCELERATION:float = 10


func _init() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			
			var rotation_y = rotation.y - event.relative.x * LOOK_SENSIVITY # tourne le perso sur l'axe droite/gauche
			var rotation_x = %Camera3D.rotation.x - event.relative.y * LOOK_SENSIVITY 	# tourne la caméra de haut en bas
			
			# contraint la rotation de la caméra pour éviter que le joueur puisse se tordre le cou
			rotation_x = clamp(rotation_x, deg_to_rad(-90), deg_to_rad(90))
			
			rotation.y = rotation_y
			%Camera3D.rotation.x = rotation_x

func _physics_process(delta: float) -> void:
	manage_input(delta)

func manage_input(delta:float) -> void :
	# Add the gravity.
	velocity += get_gravity() * delta
	
	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y += JUMP_VELOCITY
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	# Move the player
	velocity.x = lerp(velocity.x, direction.x * SPEED, ACCELERATION * delta)
	velocity.z = lerp(velocity.z, direction.z * SPEED, ACCELERATION * delta)
	
	move_and_slide()
