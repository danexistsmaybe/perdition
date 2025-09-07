extends Node2D

@onready var audio_manager : Node2D = $AudioManager


func _ready():
	# set up
	GlobalBus.set_world_manager_reference(self)

	# start audio
	start_ambiance()


func start_ambiance(fade : float = 2000.):
	for audio in ["CricketAmbiance", "ForestAmbiance"]:
		audio_manager.play(audio)
		audio_manager.pause(audio)
	
	for audio in ["Cicadas/Cicada1", "Cicadas/Cicada2", "Cicadas/Cicada3"]:
		audio_manager.play_surround_sound(audio, 45000, 3, 1000, .25, 2.)
	for audio in ["Cicadas/Cicada1", "Cicadas/Cicada2", "Cicadas/Cicada3"]:
		audio_manager.pause_surround_sound(audio)
	fade_in_ambiance(fade)

func fade_in_ambiance(fade : float = 2000.):
	for audio in ["CricketAmbiance", "ForestAmbiance"]:
		audio_manager.unpause(audio)
	
	for audio in ["Cicadas/Cicada1", "Cicadas/Cicada2", "Cicadas/Cicada3"]:
		audio_manager.unpause_surround_sound(audio)
	

func fade_out_ambiance(fade : float = 2000.):
	for audio in ["CricketAmbiance", "ForestAmbiance"]:
		audio_manager.pause(audio)
	for audio in ["Cicadas/Cicada1", "Cicadas/Cicada2", "Cicadas/Cicada3"]:
		audio_manager.pause_surround_sound(audio)
