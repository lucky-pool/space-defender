extends Button

@export var upgrade_id: String = "node_id"
@export var upgrade_name: String = "Назва покращення"
@export_multiline var description: String = "Опис того, що воно робить"
@export var cost: int = 50

@export var prerequisite_id: String = "" 
@export var connection_line: Line2D 

@export var is_weapon_format: bool = false

var locked_color: Color = Color("#344055")
var available_color: Color = Color("#88c0d0")
var purchased_color: Color = Color("#00ffcc")
var equipped_color: Color = Color("#ffd700")

signal node_hovered(title: String, desc: String, price: int, is_purchased: bool, id: String, is_weapon: bool)
signal node_unhovered
signal try_buy_node(id: String, price: int)
signal try_equip_format(id: String)

func _ready() -> void:
	mouse_entered.connect(_on_hover)
	mouse_exited.connect(_on_unhover)
	pressed.connect(_on_click)
	update_state()

func update_state() -> void:
	var is_purchased = SaveManager.unlocked_upgrades.has(upgrade_id)
	var is_prerequisite_met = prerequisite_id == "" or SaveManager.unlocked_upgrades.has(prerequisite_id)
	
	var is_equipped = is_weapon_format and SaveManager.active_weapon_format == upgrade_id
	
	if is_equipped:
		disabled = false
		modulate = equipped_color 
		if connection_line:
			connection_line.default_color = equipped_color 
			connection_line.z_index = 2
	if is_purchased:
		disabled = false
		modulate = purchased_color 
		if connection_line:
			connection_line.default_color = purchased_color 
			connection_line.z_index = 1 
			
	elif is_prerequisite_met:
		disabled = false
		modulate = available_color 
		if connection_line:
			connection_line.default_color = locked_color 
			connection_line.z_index = 0 
			
	else:
		disabled = true
		modulate = locked_color 
		if connection_line:
			connection_line.default_color = locked_color 
			connection_line.z_index = 0 

func _on_hover() -> void:
	var is_purchased = SaveManager.unlocked_upgrades.has(upgrade_id)
	node_hovered.emit(upgrade_name, description, cost, is_purchased, upgrade_id, is_weapon_format)

func _on_unhover() -> void:
	node_unhovered.emit()

func _on_click() -> void:
	if not SaveManager.unlocked_upgrades.has(upgrade_id):
		try_buy_node.emit(upgrade_id, cost)
	elif is_weapon_format:
		try_equip_format.emit(upgrade_id)
