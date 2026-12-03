extends Node

var player
var vision: bool = false # Other scripts use this to know if vision is on or off
var label: Label

var isPaused: bool = false
var pauseMenu: Control

func _ready() -> void:
	player = $"/root/Node3D/Character"
	label = $"/root/Node3D/Control/VisionText"
	label.text = "Vision: %s" % vision
	
	pauseMenu = $"/root/Node3D/Inventory"
	
func _process(delta: float) -> void:
	# Turn vision on or off on button press
	if Input.is_action_just_pressed("vision") and !isPaused:
		vision = !vision
		label.text = "Vision: %s" % vision
	
	if Input.is_action_just_pressed("pause"):
		_on_toggle_paused()


func _on_character_toggle_paused(_isPaused: bool) -> void:
	isPaused = _isPaused
	print(isPaused)

func _on_toggle_paused() -> void:
	pauseMenu.visible = !pauseMenu.visible 
	isPaused = pauseMenu.visible
	
	player.isPaused = isPaused
	
	# show cursor if pausing
	if isPaused:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	# hide cursor if unpasuing
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	pass
