extends Node

@export var LOOK_SENSIVITY:float = 0.001
@export var JUMP_VELOCITY:float = 1
@export var SPEED:float = 10
@export var ACCELERATION:float = 10

@export var player:CharacterBody3D
@export var camera:Camera3D

func _unhandled_input(event: InputEvent) -> void:
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			var rotation_y = player.rotation.y - event.relative.x * LOOK_SENSIVITY # tourne le perso sur l'axe droite/gauche
			var rotation_x = camera.rotation.x - event.relative.y * LOOK_SENSIVITY 	# tourne la caméra de haut en bas
			
			# contraint la rotation de la caméra pour éviter que le joueur puisse se tordre le cou
			rotation_x = clamp(rotation_x, deg_to_rad(-90), deg_to_rad(90))
			
			player.rotation.y = rotation_y
			camera.rotation.x = rotation_x

func _physics_process(delta: float) -> void:
	manage_input(delta)

func manage_input(delta:float) -> void :
	# Add the gravity.
	player.velocity += player.get_gravity() * delta
	
	# Handle jump.
	if Input.is_action_just_pressed("jump") and player.is_on_floor():
		player.velocity.y += JUMP_VELOCITY
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (player.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	# Move the player
	player.velocity.x = lerp(player.velocity.x, direction.x * SPEED, ACCELERATION * delta)
	player.velocity.z = lerp(player.velocity.z, direction.z * SPEED, ACCELERATION * delta)
	
	player.move_and_slide()
