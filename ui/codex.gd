extends Control

var custom_font = preload("res://fonts/PressStart2P-Regular.ttf")

@onready var btn_boosters = $Background/TabButtons/BtnBoosters
@onready var btn_enemies = $Background/TabButtons/BtnEnemies

@onready var boosters_grid = $Background/ContentArea/BoostersGrid
@onready var enemies_grid = $Background/ContentArea/EnemiesGrid

var tooltip_scene: PackedScene = preload("res://ui/tooltip.tscn")
var tooltip_instance: Control
var tooltip_title: Label
var tooltip_desc: Label
var tooltip_cost: Label 

var boosters_data = [
	{"id": "card_heal_ship", "icon": "res://sprites/heal_ship.png", "color": Color.GREEN, "title": "Ремонт Корабля", "desc": "Ремонтний дрон. Відновлює 20 одиниць міцності вашого корабля."},
	{"id": "card_heal_earth", "icon": "res://sprites/heal_earth.png", "color": Color.GREEN, "title": "Ремонт Землі", "desc": "Ремонтний модуль орбіти. Відновлює 20 одиниць міцності захисного купола Землі."},
	{"id": "card_shield_ship", "icon": "res://sprites/shield_ship.png", "color": Color.AQUA, "title": "Щит Корабля", "desc": "Додає 10 одиниць до локального енергетичного щита корабля."},
	{"id": "card_shield_earth", "icon": "res://sprites/shield_earth.png", "color": Color.AQUA, "title": "Орбітальний Щит", "desc": "Додає 10 одиниць до глобального захисного поля Землі."},
	{"id": "card_buff_speed", "icon": "res://sprites/buff_speed.png", "color": Color.RED, "title": "Форсаж", "desc": "Збільшує максимальну швидкість та маневреність корабля на 7 секунд."},
	{"id": "card_buff_fire_rate", "icon": "res://sprites/buff_fire_rate.png", "color": Color.RED, "title": "Перезавантаження Зброї", "desc": "Значно збільшує швидкострільність на 7 секунд."},
	{"id": "card_buff_damage", "icon": "res://sprites/buff_damage.png", "color": Color.RED, "title": "Підсилювач Шкоди", "desc": "Подвоює урон від усіх лазерних пострілів на 7 секунд."},
	{"id": "card_superweapon", "icon": "res://sprites/superweapon.png", "color": Color.ORANGE, "title": "Суперзброя", "desc": "Активує потужний віяловий залп на всі боки. Час дії: 5 секунд."},
	{"id": "card_freeze", "icon": "res://sprites/freeze.png", "color": Color.PURPLE, "title": "ЕМ-Імпульс", "desc": "Електромагнітний вибух, що миттєво знищує всі дрібні цілі на радарі."},
	{"id": "card_drones", "icon": "res://sprites/drones.png", "color": Color.DARK_BLUE, "title": "Захисні Дрони", "desc": "Викликає трьох автономних дронів, що кружляють навколо корабля і таранять ворогів."},
	{"id": "card_economy", "icon": "res://sprites/economy.png", "color": Color.DARK_GOLDENROD, "title": "Множник Очок", "desc": "Подвоює всі зароблені очки протягом 15 секунд."},
	{"id": "card_format_railgun", "icon": "res://sprites/laser-precision.png", "color": Color("#ff6600"), "title": "Рейлган", "desc": "Експериментальна зброя. Стріляє потужним вольфрамовим снарядом, що прошиває будь-яку броню наскрізь. Має дуже довгу перезарядку."},
	{"id": "card_format_lightning", "icon": "res://sprites/unstable-orb.png", "color": Color("#00ffff"), "title": "Ланцюгова Блискавка", "desc": "Випускає енергетичний імпульс, що перекидається на найближчих ворогів. Ідеальна зброя проти скупчень легких кораблів та метеоритів."},
	{"id": "card_format_spread", "icon": "res://sprites/triple-shot.png", "color": Color.YELLOW, "title": "Віяловий Постріл", "desc": "Модифікатор ствола. Випускає три лазерні промені одночасно під різними кутами, накриваючи широку зону ураження."},
	{"id": "card_format_split", "icon": "res://sprites/double-shot.png", "color": Color.ORANGE, "title": "Роздвоєна Лінза", "desc": "Випускає два паралельні промені замість одного. Значно розширює площу ураження без втрати швидкострільності."}
]

var enemies_data = [
	{
		"id": "card_meteor", 
		"icon": "res://sprites/meteor.png", 
		"color": Color.ORANGE, 
		"title": "Астероїд", 
		"stats": "ХП: 2\nУрон: 20",
		"desc": "Холодний уламок мертвої планети, що мандрує космосом. Деякі з них випромінюють лазурне сяйво — їх можна просканувати для отримання ресурсів, але будьте обережні, іноді це пастка."
	},
	{
		"id": "card_scout", 
		"icon": "res://sprites/scout.png", 
		"color": Color("a58af3"), 
		"title": "Скаут Прибульців", 
		"stats": "ХП: 1\nУрон: 20",
		"desc": "Легкий розвідувальний дрон. Його штучний інтелект запрограмований на знищення ворожих кораблів шляхом тарану. Обшивка надзвичайно тонка, але маневреність і кількість компенсують цей недолік."
	},
	{
		"id": "card_hunter", 
		"icon": "res://sprites/hunter-ship.png", 
		"color": Color.ORANGE, 
		"title": "Ворожий Стрілець", 
		"stats": "ХП: 3\nУрон: 20",
		"desc": "Бойовий корабель підтримки. Замість прямого тарану він зупиняється на орбіті та веде прицільний вогонь лазерами по Землі. Пріоритетна ціль для знищення."
	},
	{
		"id": "card_tank", 
		"icon": "res://sprites/interceptor-ship.png", 
		"color": Color.DARK_GRAY, 
		"title": "Броньований Танк", 
		"stats": "ХП: 20\nУрон: 40",
		"desc": "Важкий штурмовий корабель. Захищений товстими плитами броні, які дуже важко пробити звичайним лазером. Його завдання — протаранити Землю за будь-яку ціну."
	},
	{
		"id": "card_boss", 
		"icon": "res://sprites/boss_ship.png", 
		"color": Color.CRIMSON, 
		"title": "Материнський Корабель", 
		"stats": "ХП: 500\nУрон: 25",
		"desc": "Флагман ворожого флоту. Кажуть, його генератори щитів живляться енергією захоплених зірок. Випускає ворожі дрони та здатен перетворити цілу планету на попіл своїми лазерними установками."
	}
]

var lore_database = {}

func _generate_boosters() -> void:
	for data in boosters_data:
		lore_database[data["id"]] = {
			"title": data["title"],
			"desc": data["desc"]
		}
		
		var btn = Button.new()
		btn.name = data["id"]
		btn.custom_minimum_size = Vector2(100, 100) 
		
		var style_normal = StyleBoxFlat.new()
		style_normal.bg_color = Color(0, 0, 0, 0.4) 
		style_normal.border_width_left = 2
		style_normal.border_width_right = 2
		style_normal.border_width_top = 2
		style_normal.border_width_bottom = 2
		style_normal.border_color = Color("#008b8b")
		style_normal.corner_radius_top_left = 5 
		style_normal.corner_radius_top_right = 5
		style_normal.corner_radius_bottom_left = 5
		style_normal.corner_radius_bottom_right = 5
		
		var style_hover = style_normal.duplicate()
		style_hover.bg_color = Color(0.1, 0.1, 0.1, 0.7) 
		style_hover.border_color = Color("#00ffcc") 
		
		btn.add_theme_stylebox_override("normal", style_normal)
		btn.add_theme_stylebox_override("hover", style_hover)
		btn.add_theme_stylebox_override("pressed", style_hover)
		btn.add_theme_stylebox_override("focus", style_hover) 
		
		var icon = TextureRect.new()
		
		if ResourceLoader.exists(data["icon"]):
			icon.texture = load(data["icon"])
		
		icon.modulate = data["color"]
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		icon.offset_left = 15
		icon.offset_top = 15
		icon.offset_right = -15
		icon.offset_bottom = -15
		
		btn.add_child(icon)
		boosters_grid.add_child(btn)

func _generate_enemies() -> void:
	for data in enemies_data:
		lore_database[data["id"]] = {
			"title": data["title"],
			"desc": data["desc"]
		}
		
		var btn = Button.new()
		btn.name = data["id"]
		btn.custom_minimum_size = Vector2(240, 260) 
		
		var style_normal = StyleBoxFlat.new()
		style_normal.bg_color = Color(0, 0, 0, 0.4) 
		style_normal.border_width_left = 2
		style_normal.border_width_right = 2
		style_normal.border_width_top = 2
		style_normal.border_width_bottom = 2
		style_normal.border_color = Color("#8b0000") 
		style_normal.corner_radius_top_left = 5 
		style_normal.corner_radius_top_right = 5
		style_normal.corner_radius_bottom_left = 5
		style_normal.corner_radius_bottom_right = 5
		
		var style_hover = style_normal.duplicate()
		style_hover.bg_color = Color(0.2, 0, 0, 0.7) 
		style_hover.border_color = Color.RED 
		
		btn.add_theme_stylebox_override("normal", style_normal)
		btn.add_theme_stylebox_override("hover", style_hover)
		btn.add_theme_stylebox_override("pressed", style_hover)
		btn.add_theme_stylebox_override("focus", style_hover)
		
		var vbox = VBoxContainer.new()
		vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox.add_theme_constant_override("separation", 15) 
		btn.add_child(vbox)
		
		var icon = TextureRect.new()
		if ResourceLoader.exists(data["icon"]):
			icon.texture = load(data["icon"])
		icon.modulate = data["color"]
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(80, 80) 
		icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER 
		vbox.add_child(icon)
		
		var title_label = Label.new()
		title_label.text = data["title"]
		title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_label.autowrap_mode = TextServer.AUTOWRAP_WORD 
		title_label.custom_minimum_size = Vector2(230, 0) 
		
		if custom_font:
			title_label.add_theme_font_override("font", custom_font)
		
		vbox.add_child(title_label)
		
		var stats_label = Label.new()
		stats_label.text = data["stats"]
		stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stats_label.modulate = Color("#ff6600") 
		stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD 
		stats_label.custom_minimum_size = Vector2(230, 0)
		
		var label_settings = LabelSettings.new()
		label_settings.shadow_color = Color.BLACK
		label_settings.shadow_offset = Vector2(2, 2)
		
		if custom_font:
			label_settings.font = custom_font
			
		stats_label.label_settings = label_settings
		
		vbox.add_child(stats_label)
		
		enemies_grid.add_child(btn)

func _ready() -> void:
	tooltip_instance = tooltip_scene.instantiate()
	add_child(tooltip_instance) 
	tooltip_instance.hide()
	
	tooltip_title = tooltip_instance.get_node("VBoxContainer/TitleLabel")
	tooltip_desc = tooltip_instance.get_node("VBoxContainer/DescriptionLabel")
	tooltip_cost = tooltip_instance.get_node("VBoxContainer/CostLabel")
	
	if tooltip_cost:
		tooltip_cost.hide()
		
	_generate_boosters()
	_generate_enemies()
	
	_on_btn_boosters_pressed()
	
	btn_boosters.pressed.connect(_on_btn_boosters_pressed)
	btn_enemies.pressed.connect(_on_btn_enemies_pressed)
	
	_connect_cards(boosters_grid)
	_connect_cards(enemies_grid)

func _connect_cards(grid: Container) -> void:
	for card in grid.get_children():
		if card is BaseButton:
			card.mouse_entered.connect(_on_card_hovered.bind(card.name))
			card.mouse_exited.connect(_on_card_unhovered)

func _on_btn_boosters_pressed() -> void:
	boosters_grid.show()
	enemies_grid.hide()
	btn_boosters.disabled = true 
	btn_enemies.disabled = false
	MusicController.play_click()

func _on_btn_enemies_pressed() -> void:
	boosters_grid.hide()
	enemies_grid.show()
	btn_boosters.disabled = false
	btn_enemies.disabled = true
	MusicController.play_click()

func _process(_delta: float) -> void:
	if tooltip_instance != null and tooltip_instance.visible:
		var mouse_pos = get_global_mouse_position()
		var offset = Vector2(20, 20) 
		var target_pos = mouse_pos + offset
		
		var screen_size = get_viewport_rect().size
		var t_size = tooltip_instance.size
		
		if target_pos.x + t_size.x > screen_size.x:
			target_pos.x = mouse_pos.x - t_size.x - offset.x
			
		if target_pos.y + t_size.y > screen_size.y:
			target_pos.y = mouse_pos.y - t_size.y - offset.y
			
		tooltip_instance.global_position = target_pos

func _on_card_hovered(card_id: String) -> void:
	if lore_database.has(card_id):
		var data = lore_database[card_id]
		tooltip_title.text = data["title"]
		tooltip_desc.text = data["desc"]
		
		tooltip_desc.custom_minimum_size.x = 500 
		tooltip_desc.custom_minimum_size.y = 100 
		tooltip_instance.size = Vector2(500, 100)
		
		tooltip_instance.show()

func _on_card_unhovered() -> void:
	if tooltip_instance:
		tooltip_instance.hide()

func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://ui/main_menu.tscn")
	MusicController.play_click()
