extends Node2D

@onready var sprite = $Sprite2D
@onready var animator = $AnimationPlayer

enum States {
	CLOSED,
	LOOKING,
	SEIZURE
}

var state : States
var animating := false


func _ready():
	state = States.CLOSED

func _physics_process(delta):
	process_state()

func process_state():
	var chaos = randf()
	if state == States.CLOSED:
		if chaos < 1./(60*12):
			chaos = randf()
			if chaos < 0:
				set_state(States.SEIZURE)
			else:
				set_state(States.LOOKING)
	elif state == States.SEIZURE:
		if not animating:
			animator.play("seizure")
			animating = true
		if chaos < 1./(60*3):
			chaos = randf()
			if chaos < 1./8:
				set_state(States.CLOSED)
			else:
				set_state(States.LOOKING)
	elif state == States.LOOKING:
		if not animating:
			look()
		if chaos < 1./(60*90):
			set_state(States.SEIZURE)
		elif chaos > 1 - 1./(60*24):
			set_state(States.CLOSED)
		

func set_state(new_state : States):
	var prev_state = state
	state = new_state

	if prev_state == States.CLOSED:
		animator.play("open")
		animating = true

	if state == States.CLOSED:
		animator.play_backwards("open")
		animating = true

	if state == States.SEIZURE:
		animator.play("roll")
		animating = true

func look():
	# directions are frames 15-20, down -> clockwise
	var player_direction = (GlobalBus.get_player_reference().global_position - global_position).angle() + PI
	#print(player_direction/PI)
	var segment_constant = PI/4
	var pupil_direction = round(player_direction/segment_constant)*segment_constant
	#print(pupil_direction/segment_constant)
	match int(pupil_direction/segment_constant):
		0:
			sprite.frame = 17
		1:
			sprite.frame = 18
		2:
			sprite.frame = 19
		3:
			sprite.frame = 20
		4:
			sprite.frame = 21
		5:
			sprite.frame = 22
		6:
			sprite.frame = 15
		7:
			sprite.frame = 16
		8:
			sprite.frame = 17



func _on_animation_finished(_name : StringName):
	animating = false


func force_closed():
	state = States.CLOSED
	sprite.frame = 1