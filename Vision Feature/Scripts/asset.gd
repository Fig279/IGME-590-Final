class_name Asset

extends StaticBody3D

var element: Element = Element.new()
var assetName: String
var value: int
var overlay: StandardMaterial3D # This is the material where the color will display
var label: Label3D # Label that contains the asset's information

@export var reactionElement : Element.State = Element.new().State.Fire

# The small pickup version 
@export var drop_scene: PackedScene          

## Ammo pickup that also drops when this breaks (clear it for no ammo)
@export var ammo_drop_scene: PackedScene
## How much ammo the ammo pickup gives
@export var ammo_drop_amount: int = 3
## How far apart the item drop and the ammo drop spawn from each other
@export var drop_spacing: float = 1.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	element.currentState = randi_range(0, 7) # Randomize element
	reactionElement = element.currentState
	
	# Initialize the information and making it invisible
	assetName = name
	value = randi() % 100
	label = $Label3D
	label.visible = false
	
	# Creating the overlay
	overlay = StandardMaterial3D.new()
	
	# Setting the transparency of this material to be the same as the alpha of the albedo_color
	overlay.albedo_color = Color(0, 0, 0, 0)
	overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA 
	
	$MeshInstance3D.material_overlay = overlay


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# Toggle vision mode
	if Input.is_action_just_pressed("vision") and !Global.isPaused:
		elementalVision()
	pass

# Toggle vision mode
func elementalVision():
	# Make hidden information visible when entering vision mode
	if Global.vision:
		update_information()
		label.visible = true
		
	# Hide information when leaving vision mode
	else:
		overlay.albedo_color = Color(0, 0, 0, 0)
		label.visible = false

# Change the assets element
func change_element(newElement: Element):
	element.currentState = newElement.currentState
	
	# if we just changed to reaction element, react by breaking
	if reactionElement == element.currentState:
		break_object()
	
	# Change reaction element afterward so it doesn't immediately break
	reactionElement = element.currentState

	
# Update the material and label information
func update_information():
	# Changing the color of the material overlay
	overlay.albedo_color = element.get_color()
		
	# Making label information
	var text = "Name: %s \n" % assetName
	text += "Element: %s \n" % Element.State.keys()[element.currentState]
	text += "Value: %s" % value
	label.text = text


## Spawns the inventory object and ammo, then destroys this object.
func break_object() -> void:
	var world := get_tree().current_scene
	var drop: PickupItem = null
	
	# When both drop, they spawn on opposite sides of this asset so they don't land on each other
	var offset := Vector3.ZERO
	if drop_scene != null and ammo_drop_scene != null:
		offset = Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * (drop_spacing / 2.0)
	
	if drop_scene == null:
		push_warning("%s has no drop_scene assigned." % name)
	else:
		drop = drop_scene.instantiate() as PickupItem
		world.add_child(drop)  
		drop.global_position = global_position + offset
		drop.element.currentState = element.currentState
		
		# Pass this asset's information on to the pickup
		drop.set_values(element, assetName, value)
	
	# Also drop ammo if this asset has any, even if it has no item to drop
	if ammo_drop_scene != null:
		var ammoDrop := ammo_drop_scene.instantiate() as AmmoPickup
		
		if ammoDrop == null:
			push_warning("%s's ammo_drop_scene doesn't have the AmmoPickup script on its root." % name)
		else:
			world.add_child(ammoDrop)
			ammoDrop.global_position = global_position - offset
			ammoDrop.ammo_amount = ammo_drop_amount
	
	queue_free()
