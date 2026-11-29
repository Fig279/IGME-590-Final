class_name AmmoPickup
extends PickupItem
# Dropped ammo. Uses the same scene layout as PickupItem, just with this script on the root.
# The player body must be in the "player" group.

## How much ammo this pickup gives
@export var ammo_amount: int = 3:
	set(newAmount):
		ammo_amount = newAmount
		
		# Keep the label up to date if vision is on
		if is_node_ready() and Global.vision:
			update_information()

# Adds the ammo to the players inventory
# Returns true once all of it fit, otherwise the leftover stays in the world
func collect(manager: PlayerManagerInventory) -> bool:
	ammo_amount = manager.add_ammo(ammo_amount)
	return ammo_amount <= 0

# Ammo doesn't have an element, so show how much it gives instead
func update_information():
	_setup_visuals()
	overlay.albedo_color = element.get_color()
	
	if label != null:
		label.text = "Ammo x%s" % ammo_amount
