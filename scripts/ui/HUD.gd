extends CanvasLayer

@onready var money_label: Label = $MoneyContainer/MoneyLabel
@onready var secure_money_label: Label = $MoneyContainer/SecureMoneyLabel
@onready var dirty_money_label: Label = $MoneyContainer/DirtyMoneyLabel
@onready var heat_bar: ProgressBar = $HeatContainer/HeatBar
@onready var heat_label: Label = $HeatContainer/HeatLabel
@onready var role_label: Label = $RoleContainer/RoleLabel
@onready var backpack_label: Label = $BackpackContainer/BackpackLabel
@onready var minimap: TextureRect = $MinimapContainer/Minimap
@onready var stamina_bar: ProgressBar = $StaminaContainer/StaminaBar
@onready var district_label: Label = $DistrictContainer/DistrictLabel

var minimap_texture: ImageTexture
var minimap_image: Image

func _ready() -> void:
	_setup_minimap()
	GameManager.money_changed.connect(_on_money_changed)
	GameManager.role_changed.connect(_on_role_changed)
	GameManager.district_lockdown.connect(_on_district_lockdown)
	_update_all()

func _setup_minimap() -> void:
	minimap_image = Image.create(200, 200, false, Image.FORMAT_RGBA8)
	minimap_image.fill(Color(0.1, 0.1, 0.15, 0.9))
	minimap_texture = ImageTexture.create_from_image(minimap_image)
	minimap.texture = minimap_texture

func _process(delta: float) -> void:
	_update_minimap()
	_update_stamina()

func _update_all() -> void:
	var gm = GameManager
	_update_money(gm.get_total_money(), gm.get_dirty_money())
	_update_heat(gm.get_heat_percentage())
	_update_role(gm.current_role)
	_update_backpack(gm.backpack.size(), gm.backpack_capacity)
	_update_district(gm.current_district)

func update_values(money: int, secure_money: int, heat: float, role: int, backpack_count: int, backpack_capacity: int) -> void:
	_update_money(money, GameManager.get_dirty_money())
	_update_heat(heat)
	_update_role(role)
	_update_backpack(backpack_count, backpack_capacity)

func _update_money(total: int, dirty: int) -> void:
	money_label.text = "$%s" % _format_number(total)
	secure_money_label.text = "Чистые: $%s" % _format_number(GameManager.secure_money)
	dirty_money_label.text = "Грязные: $%s" % _format_number(dirty)
	dirty_money_label.visible = dirty > 0

func _update_heat(percentage: float) -> void:
	heat_bar.value = percentage * 100
	heat_label.text = "Уровень розыска: %d%%" % (percentage * 100)
	if percentage > 0.7:
		heat_bar.modulate = Color(1, 0.2, 0.2)
	elif percentage > 0.4:
		heat_bar.modulate = Color(1, 0.6, 0.2)
	else:
		heat_bar.modulate = Color(0.2, 1, 0.2)

func _update_role(role: int) -> void:
	var names = ["Гражданский", "Полиция", "Криминальный"]
	var colors = [Color(0.3, 0.8, 0.3), Color(0.3, 0.5, 1), Color(1, 0.3, 0.3)]
	role_label.text = "Роль: %s" % names[role]
	role_label.add_theme_color_override("font_color", colors[role])

func _update_backpack(count: int, capacity: int) -> void:
	backpack_label.text = "Рюкзак: %d/%d" % [count, capacity]
	if count >= capacity:
		backpack_label.add_theme_color_override("font_color", Color(1, 0.2, 0.2))
	else:
		backpack_label.add_theme_color_override("font_color", Color.WHITE)

func _update_district(district: String) -> void:
	var status = GameManager.district_status.get(district, GameManager.DistrictStatus.CALM)
	var status_text = ""
	var color = Color.WHITE
	match status:
		GameManager.DistrictStatus.CALM:
			status_text = "Спокоен"
			color = Color(0.3, 1, 0.3)
		GameManager.DistrictStatus.ALERT:
			status_text = "Тревога!"
			color = Color(1, 0.8, 0.2)
		GameManager.DistrictStatus.LOCKDOWN:
			status_text = "ЛОКДАУН!"
			color = Color(1, 0.2, 0.2)
	district_label.text = "Район: %s [%s]" % [district.capitalize(), status_text]
	district_label.add_theme_color_override("font_color", color)

func _update_minimap() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return

	minimap_image.fill(Color(0.1, 0.1, 0.15, 0.9))

	var districts = {
		"downtown": Rect2(40, 20, 60, 50),
		"industrial": Rect2(110, 60, 70, 70),
		"suburbs": Rect2(20, 120, 80, 60),
		"docks": Rect2(10, 60, 50, 70),
		"financial": Rect2(130, 10, 50, 50)
	}

	for name in districts:
		var rect = districts[name]
		var status = GameManager.district_status.get(name, GameManager.DistrictStatus.CALM)
		var color = Color(0.3, 0.3, 0.4)
		match status:
			GameManager.DistrictStatus.CALM: color = Color(0.2, 0.5, 0.2)
			GameManager.DistrictStatus.ALERT: color = Color(0.7, 0.5, 0.1)
			GameManager.DistrictStatus.LOCKDOWN: color = Color(0.7, 0.1, 0.1)
		minimap_image.fill_rect(rect, color)

	var px = (player.global_position.x / 1280.0) * 200.0
	var py = (player.global_position.y / 720.0) * 200.0
	minimap_image.fill_rect(Rect2(px - 2, py - 2, 4, 4), Color(1, 1, 0))

	minimap_texture.update(minimap_image)

func _update_stamina() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player and player.has_method("get_stamina_ratio"):
		stamina_bar.value = player.get_stamina_ratio() * 100

func _format_number(num: int) -> String:
	if num >= 1000000:
		return "%.1fM" % (num / 1000000.0)
	elif num >= 1000:
		return "%.1fK" % (num / 1000.0)
	return str(num)

func _on_money_changed(amount: int) -> void:
	_update_money(amount, GameManager.get_dirty_money())

func _on_role_changed(role_name: String) -> void:
	_update_role(GameManager.current_role)

func _on_district_lockdown(district: String, active: bool) -> void:
	_update_district(GameManager.current_district)