extends Control

@onready var level_label: Label = $PanelContainer/VBoxContainer/LevelLabel
@onready var laundry_label: Label = $PanelContainer/VBoxContainer/LaundryLabel
@onready var dirty_money_label: Label = $PanelContainer/VBoxContainer/DirtyMoneyLabel
@onready var secure_money_label: Label = $PanelContainer/VBoxContainer/SecureMoneyLabel
@onready var upgrade_btn: Button = $PanelContainer/VBoxContainer/UpgradeBtn
@onready var upgrade_cost_label: Label = $PanelContainer/VBoxContainer/UpgradeCostLabel
@onready var capacity_label: Label = $PanelContainer/VBoxContainer/CapacityLabel
@onready var close_btn: Button = $PanelContainer/VBoxContainer/CloseBtn

func _ready() -> void:
	upgrade_btn.pressed.connect(_on_upgrade)
	close_btn.pressed.connect(_on_close)
	visible = false

func refresh() -> void:
	var gm = GameManager
	level_label.text = "Убежище: Уровень %d" % gm.hideout_level
	laundry_label.text = "Скорость отмывания: %.1fx" % gm.laundry_speed
	dirty_money_label.text = "Грязные деньги: $%d" % gm.get_dirty_money()
	secure_money_label.text = "Чистые деньги: $%d" % gm.secure_money
	capacity_label.text = "Вместимость рюкзака: %d" % gm.backpack_capacity

	var cost = gm.hideout_level * 5000
	upgrade_cost_label.text = "Апгрейд (Ур. %d): $%d" % [gm.hideout_level + 1, cost]
	upgrade_btn.disabled = gm.secure_money < cost

func _on_upgrade() -> void:
	if GameManager.upgrade_hideout():
		refresh()
		UIManager.show_notification("Убежище улучшено до Ур. %d!" % GameManager.hideout_level, "success")
		AudioManager.play_sfx("upgrade")
	else:
		UIManager.show_notification("Недостаточно чистых денег!", "warning")

func _on_close() -> void:
	UIManager.hide_hideout()