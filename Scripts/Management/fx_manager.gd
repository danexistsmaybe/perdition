extends Node2D


# All available effects that are in the form of nodes

# All available effects that are in the form of shaders
@export var Mist : Material
@export var SlideIn : Material
@export var SlideOut : Material

@export var Warp : Material
@export var EdgeWarp : Material
@export var DarkTendrils : Material

@export var RadialGradient : Material
@export var LinearGradient : Material



# All available sprites
@export var PixelUnitSprite : PackedScene # a black 1x1 pixel


# Options
@export var debug := false


# Constant
var FRAME_DELTA := 1000./60.


# Children
@onready var canvas_modulate : CanvasModulate = $CanvasModulate


# State variables
var effects := {}				# map effect names to all instances
var timers := {}				# map of all timers
var action_timers := {}			# map of timer names to callables
var lifetime_timers := []		# a list of all timer names that correspond to lifetimes
var behaviors := {}				# a map of effects to a queue of behavior functions


var time_since_creation := 0.



func _ready():
	GlobalBus.set_fx_manager_reference(self)
	if debug:
		debug_logic()

func _physics_process(_delta):
	behave()
	process_timers()
	time_since_creation += 1000./60.

func behave():
	for effect in behaviors:
		# if effect has been removed for whatever reason
		if not is_instance_valid(effect):
			behaviors.erase(effect)
			continue
		
		# prepare to remove completed behaviors
		var to_remove = []

		# call each behavior
		for behavior in behaviors[effect]:
			if not behavior.call():
				to_remove.append(behavior)
		
		# remove completed behaviors
		for behavior in to_remove:
			behaviors[effect].erase(behavior)

func debug_logic():
	create_warp()
	#create_action_timer(Callable(self, "create_slide_in_and_out").bind(1000,2000,1000, PI), 2000)
	#create_action_timer(Callable(self, "create_slide_in_and_out").bind(1000,2000,1000, PI), 10000)
	#create_action_timer(Callable(self, "create_slide_in_and_out").bind(1000,2000,1000, PI), 20000)

	



# ======================== EFFECT API =============================

# Making and Removing Effects
# Mist
func create_mist_default():
	var sprite = instantiate_screen_sprite_overworld()
	sprite.material = Mist
	return register_effect("mist", sprite)
	
func create_mist_custom(strength : float = .4, flow_speed_1 : float = .01, flow_speed_2 : float = .005, flow_direction_1 : Vector2 = Vector2(.5,.5), flow_direction_2 : Vector2 = Vector2(.2,-.8), color_resolution : float = 15.) -> Array:
	var sprite = instantiate_screen_sprite_overworld()
	sprite.material = Mist.duplicate()
	sprite.material.set("shader_parameter/strength", strength)
	sprite.material.set("shader_parameter/flow_speed_1", flow_speed_1)
	sprite.material.set("shader_parameter/flow_speed_2", flow_speed_2)
	sprite.material.set("shader_parameter/flow_direction_1", flow_direction_1)
	sprite.material.set("shader_parameter/flow_direction_2", flow_direction_2)
	sprite.material.set("shader_parameter/color_resolution", color_resolution)
	return register_effect("mist", sprite)

func remove_mist(index : int = -1):
	remove_effect("mist", index)


# Slide In/Out
"""func create_slide_in(time : float, _rotation : float):
	print("a")
	#print(time, ' ', rotation)
	var sprite = instantiate_screen_sprite_overworld()
	sprite.rotation = _rotation
	sprite.material = SlideIn.duplicate()
	sprite.material.set("shader_parameter/time", time/1000.)
	sprite.material.set("shader_parameter/start_time", (Time.get_ticks_msec() - floor(Time.get_ticks_msec()/3600)*3600)/1000.)
	return register_effect("slide_in", sprite)

func remove_slide_in(index : int = -1):
	remove_effect("slide_in", index)

func create_slide_out(time : float, _rotation : float):
	var sprite = instantiate_screen_sprite_overworld()
	sprite.rotation = _rotation
	sprite.material = SlideOut.duplicate()
	sprite.material.set("shader_parameter/time", time/1000.)
	sprite.material.set("shader_parameter/start_time", Time.get_ticks_msec()/1000.)
	var id = register_effect("slide_out", sprite)[1]
	create_action_timer(Callable(self, "remove_slide_out").bind(id), time + 1000)
	return ["slide_out", id]

func remove_slide_out(index : int = -1):
	remove_effect("slide_out", index)

func create_slide_in_and_out(in_duration : float, out_time : float, out_duration : float, _rotation : float):
	var id = create_slide_in(in_duration, _rotation)[1]
	#create_action_timer(Callable(self, "remove_slide_in").bind(id), out_time)
	#create_action_timer(Callable(self, "create_slide_out").bind(out_duration,_rotation), out_time)"""


func fade_to_black(duration : float):
	if "blackout" in effects:
		remove_effect("blackout")
	var black = instantiate_screen_sprite_overworld()
	black.modulate.a = 0.
	var id = register_effect("blackout", black)
		
	fade_in_effect("blackout", duration)
	return id

func fade_in_from_black(duration : float):
	if "blackout" in effects:
		remove_effect("blackout")
	var black = instantiate_screen_sprite_overworld()
	black.modulate.a = 1.
	var id = register_effect("blackout", black)[1]
	fade_out_effect("blackout", duration, id)
	#create_action_timer(Callable(self, "remove_effect").bind("blackout", id[1]), duration + 500.)

func fade_to_and_from_black(to_black_duration : float, from_black_time : float, from_black_duration : float):
	fade_to_black(to_black_duration)
	set_action_timer("fade_in_from_black", Callable(self, "fade_in_from_black").bind(from_black_duration), from_black_time)

func create_modulate(color : Color):
	canvas_modulate.color = color
	canvas_modulate.visible = true
	canvas_modulate.reparent(get_parent().get_parent())

func remove_modulate():
	canvas_modulate.visible = false
	canvas_modulate.reparent(self)

func create_darkness(amount : float = .5):
	create_modulate(Color(amount, amount, amount, 1))

func remove_darkness():
	remove_modulate()

func create_radial_gradient(inner_color : Color, outer_color : Color, linear_scale : float = 1., exp_scale : float = 1.):
	var sprite = instantiate_screen_sprite_overworld()
	sprite.material = RadialGradient.duplicate()
	sprite.material.set("shader_parameter/inner_color", inner_color)
	sprite.material.set("shader_parameter/outer_color", outer_color)
	sprite.material.set("shader_parameter/linear_scale", linear_scale)
	sprite.material.set("shader_parameter/exp_scale", exp_scale)
	return register_effect("radial_gradient", sprite)

func remove_radial_gradient(index : int = -1):
	remove_effect("radial_gradient", index)

# trippy effects

func create_warp(strength : float = .7):
	var sprite = instantiate_screen_sprite_overworld()
	sprite.material = Warp.duplicate()
	sprite.material.set("shader_parameter/noise", create_new_noise_texture())
	sprite.material.set("shader_parameter/strength", strength)
	return register_effect("warp", sprite)

func remove_warp():
	remove_effect("warp")

func create_edge_warp(edge_color : Color = Color(1,1,1,1), _seed : float = 0, strength : float = .8, zoom_factor : float = 1.):
	var sprite = instantiate_screen_sprite_overworld()
	sprite.material = EdgeWarp.duplicate()
	sprite.material.set("shader_parameter/noise", create_new_noise_texture())
	sprite.material.set("shader_parameter/edge_color", edge_color)
	sprite.material.set("shader_parameter/seed", _seed)
	sprite.material.set("shader_parameter/strength", strength)
	sprite.material.set("shader_parameter/zoom_factor", zoom_factor)
	return register_effect("edge_warp", sprite)

func remove_edge_warp():
	remove_effect("edge_warp")

func create_dark_tendrils(strength : float = 1, enable_pulse : bool = false):
	var sprite = instantiate_screen_sprite_overworld()
	sprite.material = DarkTendrils.duplicate()
	sprite.material.set("shader_parameter/noise", create_new_noise_texture())
	sprite.material.set_shader_parameter("strength", strength)
	sprite.material.set("shader_parameter/enable_pulse", enable_pulse)
	return register_effect("dark_tendrils", sprite)

func remove_dark_tendrils():
	remove_effect("dark_tendrils")




# Affecting effects: transitions and behavior
func fade_effect(_name : String, alpha : float, time : float, index : int = -1):
	if -1 < index and index < len(effects[_name]):
		var delta = FRAME_DELTA*(alpha - effects[_name][index].modulate.a)/time
		var behavior = Callable(self,"change_alpha").bind(effects[_name][index], delta, alpha)
		add_behavior(effects[_name][index], behavior)
	else:
		for effect : Node2D in effects[_name]:
			var delta = FRAME_DELTA*(alpha - effect.modulate.a)/time
			var behavior = Callable(self,"change_alpha").bind(effect, delta, alpha)
			add_behavior(effect, behavior)

func fade_in_effect(_name : String, time : float = 1000, index : int = -1):
	fade_effect(_name, 1., time, index)

func fade_out_effect(_name : String, time : float = 1000, index : int = -1):
	fade_effect(_name, 0., time, index)

# Like a tween for shader parameters. Still need to pass in effect id. Goal can be whatever
func interpolate_shader_parameter_over_time(_name : String, parameter : String, goal, time : float, index : int = -1):
	if -1 < index and index < len(effects[_name]):
		var delta = FRAME_DELTA*(goal - effects[_name][index].material.get_shader_parameter(parameter))/time
		var behavior = Callable(self,"change_shader_parameter").bind(effects[_name][index], parameter, delta, goal)
		add_behavior(effects[_name][index], behavior)
	else:
		for effect : Node2D in effects[_name]:
			var delta = FRAME_DELTA*(goal - effect.material.get_shader_parameter(parameter))/time
			var behavior = Callable(self,"change_shader_parameter").bind(effect, parameter, delta, goal)
			add_behavior(effect, behavior)


func set_effect_z_index(_name : String, z : int, index : int = -1):
	if -1 < index and index < len(effects[_name]):
		get_effect(_name, index).z_index = z
	else:
		for effect : Node2D in effects[_name]:
			effect.z_index = z



# ====================== INTERNAL =========================
func create_new_noise_texture(seamless : bool = true):
	var texture := NoiseTexture2D.new()
	var noise := FastNoiseLite.new()

	texture.noise = noise
	texture.seamless = seamless
	return texture




# ======================= VESSELS ===========================
func instantiate_screen_sprite_overworld(z : int = 0) -> Sprite2D:
	var pixel_unit_sprite = PixelUnitSprite.instantiate()
	pixel_unit_sprite.z_index = z
	pixel_unit_sprite.scale = GlobalBus.OVERWORLD_RESOLUTION
	add_child(pixel_unit_sprite)
	return pixel_unit_sprite




# ====================== STATE LOGIC ===========================
func register_effect(_name : String, instance : Node2D):
	if effects.get(_name) == null:
		effects[_name] = []
	effects[_name].append(instance)

	return [_name, len(effects[_name]) - 1]

func get_effect(_name : String, index : int):
	return effects[_name][index]


func remove_effect(_name, index = -1):
	if -1 < index and index < len(effects[_name]):
		effects[_name][index].queue_free()
		#effects[_name].remove_at(index)
	else:
		for instance in effects[_name]:
			instance.queue_free()
		effects[_name] = []


	
# ======================= EFFECT BEHAVIOR ==========================
#	behaviors return whether or not to continue; true if still going, false if they need to be stopped

func change_alpha(effect : Node2D, delta : float, stop : float):
	effect.modulate.a += delta
	if (delta > 0 and effect.modulate.a > stop) or (delta < 0 and effect.modulate.a < stop):
		effect.modulate.a = stop
		return false
	return true

func change_shader_parameter(effect : Node2D, parameter : String, delta, goal):
	var new_value = effect.material.get_shader_parameter(parameter) + delta
	effect.material.set_shader_parameter(
		parameter, 
		new_value
	)

	# I wanted this method to be compatible with all sorts of data types. Ugh
	# This one is for vectors, using dot product:
	if typeof(delta) in [TYPE_VECTOR2, TYPE_VECTOR3]:
		if delta.dot(goal - (new_value - delta)) < 0:
			effect.material.set_shader_parameter(
				parameter, 
				goal
			)
			return false
	# Same thing but for colors:
	elif typeof(delta) == TYPE_COLOR:
		var delta_v = Vector4(delta.r, delta.g, delta.b, delta.a)
		var goal_v = Vector4(goal.r, goal.g, goal.b, goal.a) - (Vector4(new_value.r, new_value.g,new_value.b,new_value.a) - delta_v)
		if delta_v.dot(goal_v) < 0:
			effect.material.set_shader_parameter(
				parameter, 
				goal
			)
			return false
	# And this one is the basic one for floats:
	else:
		if (delta > 0 and new_value > goal) or (delta < 0 and new_value < goal):
			effect.material.set_shader_parameter(
				parameter, 
				goal
			)
			return false
	return true


func add_behavior(effect : Node2D, behavior : Callable):
	if behaviors.get(effect) == null:
		behaviors[effect] = []
	behaviors[effect].push_back(behavior)



# ======================== TIMING ==============================

func set_timer(_name, value):
	timers[_name] = value

func set_action_timer(_name, action, value):
	set_timer(_name, value)
	action_timers[_name] = action

func create_action_timer(action, value):
	var _name = str(randi())
	while _name in action_timers:
		_name = str(randi())
	set_timer(_name, value)
	action_timers[_name] = action
	return _name

func check_timer(_name, read_null_as = false) -> bool:
	if timers.get(_name) == null:
		return read_null_as
	if timers.get(_name) <= 0.:
		return true
	return false

func rm_timer(_name):
	timers.erase(_name)

func process_timers():
	for timer in timers:
		timers[timer] -= 1000./60.

	# Action timers
	var to_remove = []
	for timer in action_timers:
		if check_timer(timer):
			action_timers[timer].call()
			rm_timer(timer)
			to_remove.append(timer)
	for timer in to_remove:
		action_timers.erase(timer)


# TODO: 
	# SOLVE PROBLEM WHERE TIMERS GET OVERRIDDEN 
	# WHY WOULD YOU INDEX THEM BY METHOD UGHHHHHHH
