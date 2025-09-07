extends Area2D

@export var send_to := Vector2(0,0)

var frame_timer := -1

func _physics_process(_delta):

	if frame_timer == 0:
		GlobalBus.get_player_reference().position = send_to
		GlobalBus.get_overworld_camera_reference().jump_to_player()
		
		

	frame_timer -= 1

func _on_body_entered(_body : Node2D):
	if has_node("SoundEffect"):
		$SoundEffect.play(0)
	frame_timer = 30
	#GlobalBus.get_fx_manager_reference().fade_to_and_from_black(500, 1000, 500)
	var effect = GlobalBus.get_fx_manager_reference().create_dark_tendrils(.2, false)
	GlobalBus.get_fx_manager_reference().set_effect_z_index(effect[0], 50, effect[1])
	GlobalBus.get_fx_manager_reference().interpolate_shader_parameter_over_time(
		effect[0], "strength", 1.5, 500, effect[1]
	)
	GlobalBus.get_fx_manager_reference().create_action_timer(
		Callable(
			GlobalBus.get_fx_manager_reference(),
			"interpolate_shader_parameter_over_time"
		).bind(effect[0], "strength", 0, 1500, effect[1]),
		1000
	)
	GlobalBus.get_fx_manager_reference().create_action_timer(
		Callable(
			GlobalBus.get_fx_manager_reference(),
			"remove_effect"
		).bind(effect[0], effect[1]),
		3000
	)