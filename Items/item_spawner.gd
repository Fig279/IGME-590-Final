extends Button

# all current item prefabs
const inventoryItems : Array[PackedScene] = [preload("res://Items/ItemScenes/inventory_item_gunther.tscn"), preload("res://Items/ItemScenes/inventory_item_hornet.tscn"),preload("res://Items/ItemScenes/inventory_item_labubu.tscn"),preload("res://Items/ItemScenes/inventory_item_lego.tscn"),preload("res://Items/ItemScenes/inventory_item_magnet.tscn")]
const elementalItem = preload("res://Items/ItemScenes/inventory_elemental_item.tscn")
@export var playerManager : PlayerManagerInventory


# give a random item to the player to hold
# doesn't work if the player is already holding something
func _on_item_spawner_pressed() -> void:
	if playerManager.heldItem == null:
		
		var newItem = inventoryItems[randi_range(0, inventoryItems.size() - 1)].instantiate()
		playerManager.PickupSpawnedItem(newItem)

func _on_elemental_spawner_press() -> void:
	if playerManager.heldItem == null:
		
		#var newItem = inventoryItems[randi_range(0, inventoryItems.size() - 1)].instantiate()
		var newItem = elementalItem.instantiate()
		newItem.generate_shape_cell(77)
		newItem.generate_texture()
		playerManager.PickupSpawnedItem(newItem)
