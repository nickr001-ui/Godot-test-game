extends CanvasLayer

@onready var health_label = $MarginContainer/VBoxContainer/HealthLabel
@onready var wood_label = $MarginContainer/VBoxContainer/WoodLabel
@onready var stone_label = $MarginContainer/VBoxContainer/StoneLabel
@onready var gold_label = $MarginContainer/VBoxContainer/GoldLabel
@onready var weapon_label = $MarginContainer/VBoxContainer/WeaponLabel

func _ready():
	# Connect to the global signals so the UI updates instantly when things change
	GameState.inventory_changed.connect(update_ui)
	GameState.stats_changed.connect(update_ui)
	update_ui()

func update_ui():
	health_label.text = "Health: %d / %d" % [GameState.health, GameState.max_health]
	
	# We use .get() here so if the player hasn't picked up wood yet, it says 0 instead of crashing
	wood_label.text = "Wood: " + str(GameState.inventory.get("wood", 0))
	stone_label.text = "Stone: " + str(GameState.inventory.get("stone", 0))
	gold_label.text = "Gold: " + str(GameState.gold)
	
	var w_name = GameState.ITEMS[GameState.equipped_weapon]["name"]
	weapon_label.text = "Weapon: " + w_name
