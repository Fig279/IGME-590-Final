class_name PickupItem
extends RigidBody3D
# The player body must be in the "player" group.

## The 2D InventoryItem scene for the grid inventory
@export var inventory_item_scene: PackedScene   
## Prevents instant pickup the moment it spawns
@export var pickup_delay: float = 0.5           

@onready var pickup_area: Area3D = $PickupArea

@export_group("Float Animation")
## Resting height above the body
@export var hover_height: float = 0.25          
 ## How far it moves up and down
@export var bob_amount: float = 0.1            
@export var bob_speed: float = 2.0
@export var spin_speed: float = 1.5             

@onready var visual: Node3D = get_node_or_null("Visual")
@onready var mesh: MeshInstance3D = get_node_or_null("Visual/MeshInstance3D")
@onready var label: Label3D = get_node_or_null("Label3D") # Label that contains the pickup's information

var element: Element = Element.new()
var assetName: String
var value: int
var overlay: StandardMaterial3D # This is the material where the color will display

var _time: float = 0.0
var _retryTime: float = 0.0
var collected: bool = false # Stops the same pickup from being collected twice

signal toggle_pause()


func _ready() -> void:
	
	# Keep the body upright so it doesn't tumble; only the visual spins
	axis_lock_angular_x = true
	axis_lock_angular_y = true
	axis_lock_angular_z = true
	
	_setup_visuals()
	
	# Labels are hidden unless vision is already on
	elementalVision()
	
	pickup_area.monitoring = false
	pickup_area.body_entered.connect(_on_body_entered)
	get_tree().create_timer(pickup_delay).timeout.connect(_enable_pickup)
	
	toggle_pause.connect(Global._on_toggle_paused)

# Creates the overlay material and hides the label
# Safe to call more than once, anything that uses the overlay calls this first
func _setup_visuals() -> void:
	if overlay != null:
		return
	
	# Initialize the information and making it invisible
	if label != null:
		label.visible = false
	
	# Creating the overlay
	overlay = StandardMaterial3D.new()
	
	# Setting the transparency of this material to be the same as the alpha of the albedo_color
	overlay.albedo_color = Color(0, 0, 0, 0)
	overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	
	if mesh != null:
		mesh.material_overlay = overlay

func _process(delta: float) -> void:
	
	# slowly bob, rotate
	_time += delta
	if visual != null:
		visual.rotate_y(spin_speed * delta)
		visual.position.y = hover_height + sin(_time * bob_speed) * bob_amount
	
	# Toggle vision mode
	if Input.is_action_just_pressed("vision") and !Global.isPaused:
		elementalVision()
	
	# Keep trying to collect while the player is in range (for example if the inventory was full)
	if pickup_area.monitoring:
		_retryTime += delta
		if _retryTime >= 0.5:
			_retryTime = 0.0
			for body in pickup_area.get_overlapping_bodies():
				_on_body_entered(body)

# Called by the Asset that dropped this pickup so it keeps the same information
func set_values(newElement: Element, newName: String, newValue: int) -> void:
	element.currentState = newElement.currentState
	assetName = newName
	value = newValue
	
	# If vision is already on when this is dropped, show the information right away
	if Global.vision:
		elementalVision()

# Toggle vision mode
func elementalVision():
	_setup_visuals()
	
	# Make hidden information visible when entering vision mode
	if Global.vision:
		update_information()
		if label != null:
			label.visible = true
		
	# Hide information when leaving vision mode
	else:
		overlay.albedo_color = Color(0, 0, 0, 0)
		if label != null:
			label.visible = false

# Update the material and label information
func update_information():
	_setup_visuals()
	
	# Changing the color of the material overlay
	overlay.albedo_color = element.get_color()
	
	if label == null:
		return
		
	# Making label information
	var text = "Name: %s \n" % assetName
	text += "Element: %s \n" % Element.State.keys()[element.currentState]
	text += "Value: %s" % value
	label.text = text

func _enable_pickup() -> void:
	pickup_area.monitoring = true
	# Catch bodies already standing inside the area when it turned on
	for body in pickup_area.get_overlapping_bodies():
		_on_body_entered(body)

func _on_body_entered(body: Node3D) -> void:
	if collected or not is_inside_tree() or not body.is_in_group("player"):
		return

	var manager := PlayerManagerInventory.playerManagerInventory
	# No manager in the scene, leave this in the world
	if manager == null:
		return
	
	# If everything was added to the inventory this pickup is done, otherwise it stays in the world
	if collect(manager):
		collected = true
		queue_free()
	else:
		#emit_signal("toggle_pause")
		pickup_area.monitoring = false
		pass

# Adds the item to the players inventory, returns true if it was fully collected
# AmmoPickup overrides this
func collect(manager: PlayerManagerInventory) -> bool:
	if inventory_item_scene == null:
		push_warning("%s has no inventory_item_scene assigned." % name)
		return false

	var item := inventory_item_scene.instantiate() as InventoryItem
	
	# Keep the information from the asset this was dropped from
	item.element.currentState = element.currentState
	item.assetName = assetName
	item.value = value
	
	# Scenes without a texture build one in code (like the elemental item)
	if item.texture == null:
		item.generate_shape_cell(element.currentState)
		item.generate_texture()

	
	# No room in the inventory, throw the item away and keep this pickup in the world
	if not manager.AddItemToInventory(item):
		# item.queue_free()
		pickup_area.get_node("CollisionShape3D").set_deferred("disabled", true)
		emit_signal("toggle_pause")
		#manager.PickupSpawnedItem(item)
		
		return false
	
	return true
