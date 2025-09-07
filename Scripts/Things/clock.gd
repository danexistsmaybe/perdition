extends Sprite2D

@export var clock := 0

@onready var tick_sound : AudioStreamPlayer2D = $TickSound


var ringing := false
var ticking := false
var time := 0.
var off_set : float
@onready var ring_map = [
	$ChimeSoundSimple, # black simple
	$AlarmSound, # alarm
	$GrandfatherSoundLong, # grandfather
	$ChimeSoundComposed, # wire
	$ChimeSoundSimple, # small
	$GrandfatherSoundShort, # wooden
]


func _ready():
	frame_coords.y = clock
	if clock == 2:
		$GrandfatherBase.visible = true
	else:
		$GrandfatherBase.visible = false
	
	off_set = 5*randf()



func _physics_process(delta):
	if ringing:
		if clock in [0,1,4]:
			position.x += sin(off_set + 10*time*PI)/10


	if ticking:
		if abs(fmod(time + off_set, 12./8.)) < delta:
			frame_coords.x = (frame_coords.x + 1) % 8
		if abs(fmod(time + off_set, .25)) < delta:
			$GrandfatherBase.frame_coords.x = ($GrandfatherBase.frame_coords.x + 1) % 8
	else:
		if time > off_set:
			ticking = true

	time += delta


func start_ticking():
	tick_sound.play(0.)

func stop_ticking():
	tick_sound.stop()

func ring():
	ringing = true
	ring_map[clock].play(randf())

func stop_ringing():
	ringing = false
	ring_map[clock].stop()

func _on_tick_sound_finished():
	tick_sound.play(10.09) 


func _on_chime_sound_composed_finished():
	ring_map[3].play()


func _on_chime_sound_simple_finished():
	ring_map[0].play()

func _on_alarm_sound_finished():
	ring_map[1].play()
