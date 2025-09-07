extends Node2D

var entered = false

func _ready():
	for child in $Eyes.get_children():
		child.visible = false

func _on_zone_body_entered(body):
	if "player" in body.get_groups():

		for clock in $Clocks.get_children():
			clock.start_ticking()

		GlobalBus.get_world_manager_reference().fade_out_ambiance()

		create_effects()

		if entered == true:
			open_eyes()
			$StaticObjects/StoneBrickFireplace.dialogue = "Head feels hot presure as if it were about to burst. Only the flames are able to offer a verdict: anything thrown in will have relief, at the price of permanent absolution."

func _on_zone_body_exited(body):
	if "player" in body.get_groups():

		for clock in $Clocks.get_children():
			clock.stop_ticking()
			clock.stop_ringing()

		GlobalBus.get_world_manager_reference().fade_in_ambiance()

		remove_effects()
		
		GlobalBus.get_fx_manager_reference().remove_darkness()
		
		entered = true


func open_eyes():
	for child in $Eyes.get_children():
		child.force_closed()
		child.visible = true

	for child in $Clocks.get_children():
		child.ring()


func create_effects():
	if entered:
		var warp_id = GlobalBus.get_fx_manager_reference().create_warp(0)
		GlobalBus.get_fx_manager_reference().interpolate_shader_parameter_over_time(warp_id[0], "strength", .7, 15000, warp_id[1])
		var edge_warp = GlobalBus.get_fx_manager_reference().create_edge_warp(Color(1,0,1,1), 500*PI, 0., .5)
		GlobalBus.get_fx_manager_reference().interpolate_shader_parameter_over_time(edge_warp[0], "strength", .5, 15000, edge_warp[1])
		edge_warp = GlobalBus.get_fx_manager_reference().create_edge_warp(Color(0,1,1,1), 0., 0., .8)
		GlobalBus.get_fx_manager_reference().interpolate_shader_parameter_over_time(edge_warp[0], "strength", .5, 15000, edge_warp[1])
		var gradient = GlobalBus.get_fx_manager_reference().create_radial_gradient(Color(.2,.2,.2,0), Color(1,0,0,0), .8, 1.4)
		GlobalBus.get_fx_manager_reference().interpolate_shader_parameter_over_time(gradient[0], "outer_color",Color(1,0,0,1), 4000, gradient[1])

	#else:
	GlobalBus.get_fx_manager_reference().create_action_timer(
		Callable(GlobalBus.get_fx_manager_reference(), "create_darkness").bind(.2),
		500
	)
		


func remove_effects():
	if entered:
		GlobalBus.get_fx_manager_reference().remove_warp()
		GlobalBus.get_fx_manager_reference().remove_edge_warp()
		GlobalBus.get_fx_manager_reference().remove_radial_gradient()
	#else:
	GlobalBus.get_fx_manager_reference().remove_darkness()
	#	$FireLight.visible = false
