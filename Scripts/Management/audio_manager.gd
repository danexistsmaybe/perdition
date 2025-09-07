extends Node2D

var timers := {}				# name: time (counts down)
var action_timers := {}			# name: action (each name is also associated with a timer)
var paused_timers := []			# list of names
var timer_tags := {}			# tag: [list of timer names]

var groups := {}





func _physics_process(_delta):
	process_timers()

# API

func play(_path : String):
	get_reference(_path).play()


func pause(_path : String):
	get_reference(_path).stream_paused = true

func unpause(_path : String):
	get_reference(_path).stream_paused = false

func fade_out(_path : String, duration : float = 1000.):
	# Save the volume
	var volume = get_reference(_path).volume_db

	# Create the fade tween
	var fade = create_tween()
	fade.tween_property(get_reference(_path), "volume_db", -80, duration/1000.)
	fade.tween_property(get_reference(_path), "volume_db", volume, .01)

	# Pause after fade out is complete
	create_action_timer(Callable(self, "pause").bind(_path), duration)

func fade_in(_path : String, duration : float = 1000.):
	# Get the volume, set to mute
	#var volume = get_reference(_path).volume_db
	get_reference(_path).volume_db = -80.

	# Unpause
	unpause(_path)

	# Create the fade tween
	var fade = create_tween()
	fade.tween_property(get_reference(_path), "volume_db", 0., duration/1000.)


func play_surround_sound(_path : String, max_time : float, voices : int, max_distance : float = 0., pitch_scale_range : float = 0., volume_range : float = 0.):
	for voice in voices:
		var player = get_reference(_path).duplicate()
		add_child(player)

		var timer = create_action_timer(
			Callable(self, "emit_sound_and_start_timer").bind(
				_path,
				player,
				max_time,
				max_distance,
				pitch_scale_range,
				volume_range
			), 
			max_time*randf()
		)

		add_timer_tag(timer, _path)

func pause_surround_sound(_path):
	for timer in timer_tags[_path]:
		pause_timer(timer)

func unpause_surround_sound(_path):
	for timer in timer_tags[_path]:
		unpause_timer(timer)


func set_volume(_path : String, db : float):
	get_reference(_path).volume_db = db



# INTERNAL
func get_reference(_path : String) -> AudioStreamPlayer2D:
	var player : AudioStreamPlayer2D = get_node(_path)
	return player

func emit_sound_and_start_timer(tag : String, player : AudioStreamPlayer2D, max_time : float, max_distance : float = 0., pitch_scale_range : float = 0., volume_range : float = 0.):
	player.position = GlobalBus.get_player_reference().position + Vector2(2*max_distance*randf() - max_distance, 2*max_distance*randf() - max_distance)
	player.pitch_scale = 1 + 2*pitch_scale_range*randf() - pitch_scale_range
	player.volume_db = 0 + 2*volume_range*randf() - volume_range

	player.play()

	var timer = create_action_timer(
			Callable(self, "emit_sound_and_start_timer").bind(
				tag,
				player,
				max_time,
				max_distance,
				pitch_scale_range,
				volume_range
			), 
			max_time*randf()
		)

	add_timer_tag(timer, tag)






# ======================= TIMERS =====================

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

func pause_timer(_name):
	paused_timers.append(_name)

func unpause_timer(_name : String):
	paused_timers.erase(_name)

func add_timer_tag(_name, tag):
	if timer_tags.get(tag) == null:
		timer_tags[tag] = []

	if not _name in timer_tags[tag]:
		timer_tags[tag].append(_name)
	
	# This is to clean up memory, but it could cause issues if the list is really long
	for timer in timer_tags[tag]:
		if not timer in timers:
			remove_timer_tag(timer, tag)

func remove_timer_tag(_name, tag):
	if _name in timer_tags[tag]:
		timer_tags[tag].erase(_name)
	

func check_timer(_name, read_null_as = false) -> bool:
	if timers.get(_name) == null:
		return read_null_as
	if timers.get(_name) <= 0.:
		return true
	return false

func rm_timer(_name):
	timers.erase(_name)
	paused_timers.erase(_name)

func process_timers():
	for timer in timers:
		if not timer in paused_timers:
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
