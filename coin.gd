extends Area3D

const ANGULAR_SPEED = 2
@export var hud: CanvasLayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	rotate(Vector3.UP,ANGULAR_SPEED*delta)
	


func _on_body_entered(body: Node3D) -> void:
	set_collision_layer_value(3,false)
	set_collision_mask_value(1,false)
	$AnimationPlayer.play("bounce")
	print("coin collected")

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "bounce":
		queue_free()
		Global.coins += 1
		hud.get_node("Panel/CoinsNumLabel").text = str(Global.coins)
		if Global.coins >= Global.WIN_COINS:
			get_tree().call_deferred("reload_current_scene")
			
