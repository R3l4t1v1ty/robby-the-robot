extends AnimatableBody3D

@export var pos: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]
@export var duration: float = 2.0
@export var pause: float = 1.0
var flag = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$MoveTimer.wait_time = duration
	$PauseTimer.wait_time = pause
	$PauseTimer.start()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func move(target_pos):
	var move_tween = create_tween()
	move_tween.tween_property(self,"position",target_pos,duration)
	


func _on_move_timer_timeout() -> void:
	
	$PauseTimer.start()
	


func _on_pause_timer_timeout() -> void:
	$MoveTimer.start()
	move(pos[int(flag)]) 
	flag = not flag
