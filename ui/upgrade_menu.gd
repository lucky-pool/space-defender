extends Control

@onready var balance_label = $BalanceLabel

@onready var tooltip = $Tooltip
@onready var tooltip_title = $Tooltip/VBoxContainer/TitleLabel
@onready var tooltip_desc = $Tooltip/VBoxContainer/DescriptionLabel
@onready var tooltip_cost = $Tooltip/VBoxContainer/CostLabel

func _ready() -> void:
	MusicController.play_menu_music()
	tooltip.hide()
	update_balance()
	
	var nodes = get_tree().get_nodes_in_group("upgrade_nodes")
	for node in nodes:
		node.try_buy_node.connect(_on_try_buy_node)
		node.node_hovered.connect(_on_node_hovered)
		node.node_unhovered.connect(_on_node_unhovered)
		if node.has_signal("try_equip_format"):
			node.try_equip_format.connect(_on_node_try_equip_format)

func _process(_delta: float) -> void:
	if tooltip.visible:
		var mouse_pos = get_global_mouse_position()
		var offset = Vector2(20, 20) 
		var target_pos = mouse_pos + offset
		
		var screen_size = get_viewport_rect().size
		var tooltip_size = tooltip.size
		
		if target_pos.x + tooltip_size.x > screen_size.x:
			target_pos.x = mouse_pos.x - tooltip_size.x - offset.x
			
		if target_pos.y + tooltip_size.y > screen_size.y:
			target_pos.y = mouse_pos.y - tooltip_size.y - offset.y
			
		tooltip.global_position = target_pos

func update_balance() -> void:
	balance_label.text = "БАЛАНС: " + str(SaveManager.total_score)

func _on_try_buy_node(id: String, price: int) -> void:
	if SaveManager.total_score >= price:
		SaveManager.total_score -= price
		SaveManager.unlocked_upgrades.append(id)
		
		if id.begins_with("format_"):
			SaveManager.active_weapon_format = id
			
		SaveManager.save_game()
		
		MusicController.play_powerup()
		update_balance()
		
		var nodes = get_tree().get_nodes_in_group("upgrade_nodes")
		for node in nodes:
			node.update_state()
			
		tooltip_cost.text = "КУПЛЕНО"
		tooltip_cost.modulate = Color("#00ffcc")
		tooltip_cost.label_settings.shadow_color = Color.BLACK 

func _on_node_hovered(title: String, desc: String, price: int, is_purchased: bool, id: String, is_weapon: bool) -> void:
	tooltip_title.text = title
	tooltip_desc.text = desc
	
	if is_purchased:
		var is_equipped = (is_weapon and SaveManager.active_weapon_format == id)
		
		if is_equipped:
			tooltip_cost.text = "ЕКІПІРОВАНО"
			tooltip_cost.modulate = Color("#ffd700")
			tooltip_cost.label_settings.shadow_color = Color.RED 
		else:
			tooltip_cost.text = "КУПЛЕНО"
			tooltip_cost.modulate = Color("#00ffcc")
			tooltip_cost.label_settings.shadow_color = Color.BLACK 
	else:
		tooltip_cost.text = "Ціна: " + str(price)
		tooltip_cost.modulate = Color.YELLOW
		if SaveManager.total_score >= price:
			tooltip_cost.label_settings.shadow_color = Color("009943ff") 
		else:
			tooltip_cost.label_settings.shadow_color = Color.RED 
	
	tooltip_desc.custom_minimum_size.x = 500 
	tooltip_desc.custom_minimum_size.y = 100 
	tooltip.show()
	tooltip.size = Vector2(500, 100)

func _on_node_unhovered() -> void:
	tooltip.hide()

func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://ui/main_menu.tscn")
	MusicController.play_click()

func _on_node_try_equip_format(id: String) -> void:
	SaveManager.active_weapon_format = id
	SaveManager.save_game() 
	
	MusicController.play_click() 
	
	var all_nodes = get_tree().get_nodes_in_group("upgrade_nodes") 
	for node in all_nodes:
		if node.has_method("update_state"):
			node.update_state()
			
	tooltip_cost.text = "ЕКІПІРОВАНО"
	tooltip_cost.modulate = Color("#ffd700")
	tooltip_cost.label_settings.shadow_color = Color.RED
