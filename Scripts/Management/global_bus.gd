# This is the script that contains all global variables. I expect it will get pretty long, so
# consider splitting it up and reformatting things as it goes on.
extends Node2D


var player_reference : Node2D
var world_manager_reference : Node2D
var dialogue_reference : Node2D
var fx_manager_reference : Node2D
var overworld_camera_reference : Camera2D


var dialoguing : bool = false
var OVERWORLD_RESOLUTION := Vector2(320,180)

func set_player_reference(ref):
	player_reference = ref

func get_player_reference():
	if player_reference: 
		return player_reference
	else:
		return null

func set_world_manager_reference(ref):
	world_manager_reference = ref

func get_world_manager_reference():
	if world_manager_reference: 
		return world_manager_reference
	else:
		return null

func set_dialogue_reference(ref):
	dialogue_reference = ref

func get_dialogue_reference():
	if dialogue_reference: 
		return dialogue_reference
	else:
		return null

func set_fx_manager_reference(ref):
	fx_manager_reference = ref

func get_fx_manager_reference():
	if fx_manager_reference: 
		return fx_manager_reference
	else:
		return null


func set_overworld_camera_reference(ref):
	overworld_camera_reference = ref

func get_overworld_camera_reference():
	if overworld_camera_reference: 
		return overworld_camera_reference
	else:
		return null