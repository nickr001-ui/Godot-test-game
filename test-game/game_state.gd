extends Node

# --- Signals ---
signal inventory_changed
signal stats_changed

# --- Core Stats ---
var health: float = 100.0
var max_health: float = 100.0
var stamina: float = 100.0
var max_stamina: float = 100.0
var world_seed: int = 0

# --- Economy & Reputation ---
var gold: int = 0
var town_reputation: int = 0 # Goes up by helping townsfolk, lets you hire warriors
var king_reputation: int = 0 # Goes up by doing his bidding, lowers guard aggression

# --- Dynamic Inventory ---
# Instead of hardcoded variables, we use a dictionary. 
# It starts with 0 of everything, but can hold anything.
var inventory: Dictionary = {
	"wood": 0,
	"stone": 0,
	"iron_ore": 0,
	"raw_fish": 0
}

# --- Equipment ---
var equipped_weapon: String = "wooden_stick"
var equipped_armor: String = "cloth_tunic"

# --- Item Database ---
# This defines the properties of EVERY item in the game.
const ITEMS = {
	# Resources
	"wood": {"name": "Wood", "type": "resource", "value": 1},
	"stone": {"name": "Stone", "type": "resource", "value": 2},
	"iron_ore": {"name": "Iron Ore", "type": "resource", "value": 5},
	"raw_fish": {"name": "Raw Fish", "type": "food", "heal": 10, "value": 3},
	
	# Weapons
	"wooden_stick": {"name": "Wooden Stick", "type": "weapon", "damage": 10, "swing_speed": 0.6},
	"iron_sword": {"name": "Iron Sword", "type": "weapon", "damage": 25, "swing_speed": 0.4},
	"steel_blade": {"name": "Steel Blade", "type": "weapon", "damage": 45, "swing_speed": 0.3},
	
	# Armor
	"cloth_tunic": {"name": "Cloth Tunic", "type": "armor", "defense": 0},
	"leather_armor": {"name": "Leather Armor", "type": "armor", "defense": 5},
}

# --- Inventory Functions ---
func add_item(item_name: String, amount: int):
	if item_name in inventory:
		inventory[item_name] += amount
	else:
		inventory[item_name] = amount
	inventory_changed.emit()

func remove_item(item_name: String, amount: int) -> bool:
	if inventory.get(item_name, 0) >= amount:
		inventory[item_name] -= amount
		inventory_changed.emit()
		return true
	return false

func has_item(item_name: String, amount: int) -> bool:
	return inventory.get(item_name, 0) >= amount

# --- Stat Functions ---
func get_weapon_damage() -> int:
	if equipped_weapon in ITEMS:
		return ITEMS[equipped_weapon]["damage"]
	return 1

func get_armor_defense() -> int:
	if equipped_armor in ITEMS:
		return ITEMS[equipped_armor]["defense"]
	return 0

func take_damage(amount: float):
	var final_damage = max(0, amount - get_armor_defense())
	health -= final_damage
	stats_changed.emit()
	if health <= 0:
		die()

func heal(amount: float):
	health = min(max_health, health + amount)
	stats_changed.emit()

func die():
	print("You died!")
	# We will handle respawning later
	health = max_health

# --- Save/Load ---
func save_game():
	var save_data = {
		"health": health,
		"gold": gold,
		"inventory": inventory,
		"equipped_weapon": equipped_weapon,
		"equipped_armor": equipped_armor,
		"town_reputation": town_reputation
	}
	var file = FileAccess.open("user://savegame.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(save_data))
	file.close()
	print("Game Saved!")

func load_game() -> bool:
	if not FileAccess.file_exists("user://savegame.json"):
		return false
	
	var file = FileAccess.open("user://savegame.json", FileAccess.READ)
	var json = JSON.parse_string(file.get_as_text())
	file.close()
	
	if json:
		health = json.get("health", 100.0)
		gold = json.get("gold", 0)
		inventory = json.get("inventory", inventory)
		equipped_weapon = json.get("equipped_weapon", "wooden_stick")
		equipped_armor = json.get("equipped_armor", "cloth_tunic")
		town_reputation = json.get("town_reputation", 0)
		inventory_changed.emit()
		stats_changed.emit()
		return true
	return false
