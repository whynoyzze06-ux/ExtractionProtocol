extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var hud: CanvasLayer = $HUD
@onready var pause_menu: Control = $PauseMenu
@onready var heist_ui: Control = $HeistUI
@onready var inventory_ui: Control = $InventoryUI
@onready var hideout_ui: Control = $HideoutUI
@onready var notification_container: VBoxContainer = $NotificationContainer/VBoxContainer

var current_district: String = "downtown"

func _ready() -> void:
	_setup_districts()
	_setup_notifications()
	GameManager.district_lockdown.connect(_on_district_lockdown)
	AudioManager.play_music("ambient")
	_show_welcome()

func _setup_districts() -> void:
	var tilemap = $Background
	# Districts are marked by different tile patterns or just logical

func _setup_notifications() -> void:
	UIManager.show_notification.connect(_show_notification)

func _show_welcome() -> void:
	_show_notification("Extraction Protocol запущен", "success")
	_show_notification("WASD — движение, Shift — бег, E — взаимодействие", "info")
	_show_notification("Tab — смена роли, Q — выбросить предмет, Esc — меню", "info")
	_show_notification("Роли: Гражданский / Полиция / Криминальный (риск потери лута)", "info")

func _process(delta: float) -> void:
	_check_district_change()
	_handle_inputs()

func _check_district_change() -> void:
	if not player:
		return
	var pos = player.global_position
	var new_district = _get_district_at(pos)
	if new_district != current_district:
		current_district = new_district
		GameManager.current_district = new_district
		_show_notification("Район: %s" % new_district.capitalize(), "info")
		if GameManager.is_district_locked(new_district):
			_show_notification("ВНИМАНИЕ: Район в локдауне!", "warning")

func _get_district_at(pos: Vector2) -> String:
	# Simple district boundaries
	if pos.x < 400 and pos.y < 350:
		return "downtown"
	elif pos.x > 800 and pos.y > 400:
		return "industrial"
	elif pos.x < 400 and pos.y > 400:
		return "suburbs"
	elif pos.x < 300 and pos.y > 350:
		return "docks"
	elif pos.x > 1000 and pos.y < 300:
		return "financial"
	return "downtown"

func _handle_inputs() -> void:
	if Input.is_action_just_pressed("open_menu"):
		UIManager.toggle_pause()
	if Input.is_action_just_pressed("drop_item"):
		# Handled by player
		pass
	if Input.is_action_just_pressed("switch_role"):
		# Handled by player
		pass

func _on_district_lockdown(district: String, active: bool) -> void:
	if active:
		_show_notification("Район %s ЗАБЛОКИРОВАН!" % district.capitalize(), "warning")
		AudioManager.play_sfx("lockdown")
	else:
		_show_notification("Район %s разблокирован" % district.capitalize(), "success")

func _show_notification(text: String, type: String) -> void:
	var label = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.add_theme_constant_override("outline_size", 2)

	match type:
		"success":
			label.add_theme_color_override("font_color", Color(0.3, 1, 0.3))
			label.add_theme_color_override("font_outline_color", Color(0.1, 0.4, 0.1))
		"warning":
			label.add_theme_color_override("font_color", Color(1, 0.8, 0.2))
			label.add_theme_color_override("font_outline_color", Color(0.4, 0.3, 0.1))
		"error":
			label.add_theme_color_override("font_color", Color(1, 0.3, 0.3))
			label.add_theme_color_override("font_outline_color", Color(0.4, 0.1, 0.1))
		_:
			label.add_theme_color_override("font_color", Color(0.8, 0.8, 1))
			label.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.4))

	notification_container.add_child(label)

	var tween = create_tween()
	tween.tween_property(label, "position:x", 10, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(Callable(self, "_remove_notification").bind(label)).set_delay(4.0)
	tween.tween_property(label, "modulate:a", 0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

func _remove_notification(label: Label) -> void:
	if label.is_inside_tree():
		label.queue_free()

func _notification(text: String, type: String) -> void:
	_show_notification(text, type)