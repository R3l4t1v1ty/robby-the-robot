extends CharacterBody3D


const SPEED = 5.0
const JUMP_VELOCITY = 12
const ANGULAR_VELOCITY = PI/60

var xform: Transform3D
var jumped: int = 0
func _physics_process(delta: float) -> void:
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_action_pressed("move_forward"):
		input_dir[1] = -1
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		$AnimationPlayer.play("jump")
	elif is_on_floor() and input_dir != Vector2.ZERO:
		$AnimationPlayer.play("run")
	elif is_on_floor() and input_dir == Vector2.ZERO:
		$AnimationPlayer.play("idle")
		
	if Input.is_action_pressed("cam_left"):
		$CameraController.rotate_y(ANGULAR_VELOCITY)
	if Input.is_action_pressed("cam_right"):
		$CameraController.rotate_y(-ANGULAR_VELOCITY)
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
	# Get the input direction and handle the movement/deceleration.
	 
	var direction = ($CameraController.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if input_dir != Vector2.ZERO:
		$Armature.rotation.y = $CameraController.rotation.y - input_dir.angle() - PI/2
		
	if is_on_floor() and (input_dir!=Vector2.ZERO or jumped != 0):
		jumped -= 1
		align_with_floor($RayCast3D.get_collision_normal())
		global_transform = global_transform.interpolate_with(xform,0.33)
	elif not is_on_floor():
		jumped = 5
		align_with_floor(Vector3.UP)
		global_transform = global_transform.interpolate_with(xform,0.33)
		
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()

	$CameraController.position = lerp($CameraController.position,position,0.16)
	
func align_with_floor(fnormal):
	xform = global_transform
	xform.basis.y = fnormal
	xform.basis.x = -xform.basis.z.cross(fnormal)
	xform.basis = xform.basis.orthonormalized()


func _on_fall_zone_body_entered(body: Node3D) -> void:
	call_deferred("queue_free")
	get_tree().call_deferred("reload_current_scene")
	
func bounce():
	velocity.y = JUMP_VELOCITY*0.75
