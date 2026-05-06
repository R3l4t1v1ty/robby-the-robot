extends CharacterBody3D


const SPEED = 2.0
@export var direction := Vector3(0,0,1)
var flag = false

var old_direction = Vector3.ZERO

func _physics_process(delta: float) -> void:
	direction = direction.normalized()
	velocity.x = SPEED*direction.x
	velocity.z = SPEED*direction.z

	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	move_and_slide()
	
	if is_on_wall() and not flag:
		flag = true
		turn_around()
		
	if not is_on_wall():
		flag = false

func turn_around():
	old_direction = direction
	direction = Vector3.ZERO
	var turn_tween = create_tween()
	turn_tween.tween_property(self,"rotation",Vector3(0,PI,0),0.75).as_relative()
	await get_tree().create_timer(0.75).timeout
	
	direction.x = -old_direction.x
	direction.z = -old_direction.z
	direction = direction.normalized()


func _on_sides_checker_body_entered(body: Node3D) -> void:
	get_tree().call_deferred("reload_current_scene")


func _on_top_checker_body_entered(body: Node3D) -> void:
	body.bounce()
	$TopChecker.set_collision_mask_value(1,false)
	$SidesChecker.set_collision_mask_value(1,false)
	direction = Vector3.ZERO
	old_direction = Vector3.ZERO
	$AnimationPlayer.play("squash")
	await get_tree().create_timer(0.75).timeout
	queue_free()
