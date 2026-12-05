extends Control

@onready var grid: GridContainer = $PanelContainer/ScrollContainer/GridContainer
@onready var capacity_label: Label = $PanelContainer/CapacityLabel
@onready var total_value_label: Label = $PanelContainer/TotalValueLabel
@onready var close_btn: Button = $PanelContainer/CloseBtn

func _ready() -> void:
	close_btn.pressed.connect(_on_close)
	visible = false

func refresh() -> void:
	_clear_grid()
	var gm = GameManager
	capacity_label.text = "Рюкзак: %d/%d" % [gm.backpack.size(), gm.backpack_capacity]
	var total = 0
	for i in range(gm.backpack.size()):
		var item = gm.backpack[i]
		_add_item_slot(item, i)
		total += item.get("value", 0)
	total_value_label.text = "Общая стоимость: $%d" % total

func _clear_grid() -> void:
	for child in grid.get_children():
		child.queue_free()

func _add_item_slot(item: Dictionary, index: int) -> void:
	var panel = PanelContainer.new()
	panel.add_theme_constant_override("border_width", 2)

	var vbox = VBoxContainer.new()
	panel.add_child(vbox)

	var name_label = Label.new()
	name_label.text = item.get("name", "Unknown")
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(name_label)

	var value_label = Label.new()
	value_label.text = "$%d" % item.get("value", 0)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value_label.add_theme_color_override("font_color", Color(0.3, 1, 0.3))
	vbox.add_child(value_label)

	var type_label = Label.new()
	type_label.text = item.get("type", "item")
	type_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	type_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	vbox.add_child(type_label)

	var drop_btn = Button.new()
	drop_btn.text = "Выбросить"
	drop_btn.pressed.connect(_on_drop_item.bind(index))
	vbox.add_child(drop_btn)

	grid.add_child(panel)

func _on_drop_item(index: int) -> void:
	var item = GameManager.remove_from_backpack(index)
	if not item.is_empty():
		GameManager._spawn_world_item(item, get_tree().get_first_node_in_group("player").global_position)
		refresh()

func _on_close() -> void:
	UIManager.toggle_inventory()