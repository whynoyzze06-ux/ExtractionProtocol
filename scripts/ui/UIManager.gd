extends Node

class_name UIManager

signal show_notification(text: String, type: String)

@onready var hud: CanvasLayer = get_tree().current_scene.get_node_or_null("HUD")
@onready var pause_menu: Control = get_tree().current_scene.get_node_or_null("PauseMenu")
@onready var heist_ui: Control = get_tree().current_scene.get_node_or_null("HeistUI")
@onready var inventory_ui: Control = get_tree().current_scene.get_node_or_null("InventoryUI")
@onready var hideout_ui: Control = get_tree().current_scene.get_node_or_null("HideoutUI")

var current_ui: String = ""

func _ready() -> void:
	hide_all_ui()
	show_hud()

func show_hud() -> void:
	if hud:
		hud.visible = true
	current_ui = "hud"

func hide_hud() -> void:
	if hud:
		hud.visible = false

func toggle_pause() -> void:
	if pause_menu:
		pause_menu.visible = not pause_menu.visible
		get_tree().paused = pause_menu.visible
		if pause_menu.visible:
			current_ui = "pause"
		else:
			current_ui = "hud"

func show_heist_ui(heist_data: Dictionary) -> void:
	if heist_ui:
		heist_ui.visible = true
		heist_ui.update_heist(heist_data)
		current_ui = "heist"

func hide_heist_ui() -> void:
	if heist_ui:
		heist_ui.visible = false
	current_ui = "hud"

func toggle_inventory() -> void:
	if inventory_ui:
		inventory_ui.visible = not inventory_ui.visible
		if inventory_ui.visible:
			inventory_ui.refresh()
			current_ui = "inventory"
		else:
			current_ui = "hud"

func show_hideout() -> void:
	if hideout_ui:
		hideout_ui.visible = true
		hideout_ui.refresh()
		current_ui = "hideout"

func hide_hideout() -> void:
	if hideout_ui:
		hideout_ui.visible = false
	current_ui = "hud"

func hide_all_ui() -> void:
	if hud: hud.visible = false
	if pause_menu: pause_menu.visible = false
	if heist_ui: heist_ui.visible = false
	if inventory_ui: inventory_ui.visible = false
	if hideout_ui: hideout_ui.visible = false

func show_notification(text: String, type: String = "info") -> void:
	show_notification.emit(text, type)

func update_hud(money: int, secure_money: int, heat: float, role: int, backpack_count: int, backpack_capacity: int) -> void:
	if hud:
		hud.update_values(money, secure_money, heat, role, backpack_count, backpack_capacity)

func update_minimap(player_pos: Vector2, district: String, district_status: Dictionary) -> void:
	if hud:
		hud.update_minimap(player_pos, district, district_status)