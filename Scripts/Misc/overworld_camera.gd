extends Camera2D

var jump := false

func _ready():
	GlobalBus.set_overworld_camera_reference(self)
	zoom = Vector2(.75, .75)

func _physics_process(_delta):
	position = GlobalBus.get_player_reference().position
	if jump:
		#position_smoothing_enabled = true
		jump = false

func jump_to_player():
	position_smoothing_enabled = false
	position = GlobalBus.get_player_reference().position
	await get_tree().process_frame
	position_smoothing_enabled = true
