extends Control

@onready var heist_name: Label = $PanelContainer/VBoxContainer/HeistName
@onready var district_label: Label = $PanelContainer/VBoxContainer/DistrictLabel
@onready var payout_label: Label = $PanelContainer/VBoxContainer/PayoutLabel
@onready var heat_label: Label = $PanelContainer/VBoxContainer/HeatLabel
@onready var stage_label: Label = $PanelContainer/VBoxContainer/StageLabel
@onready var timer_label: Label = $PanelContainer/VBoxContainer/TimerLabel
@onready var abort_btn: Button = $PanelContainer/VBoxContainer/AbortBtn

var current_heist: Dictionary = {}
var start_time: int = 0

func _ready() -> void:
	abort_btn.pressed.connect(_on_abort)
	visible = false

func update_heist(heist_data: Dictionary) -> void:
	current_heist = heist_data
	start_time = Time.get_unix_time_from_system()
	heist_name.text = "Налёт: %s" % heist_data.type.capitalize()
	district_label.text = "Район: %s" % heist_data.district.capitalize()
	payout_label.text = "Оплата: $%d" % heist_data.base_payout
	heat_label.text = "Риск: +%d%% розыска" % heist_data.heat_gain
	stage_label.text = "Этап: Проникновение"

func _process(delta: float) -> void:
	if not current_heist or current_heist.is_empty():
		return
	var elapsed = Time.get_unix_time_from_system() - start_time
	var minutes = elapsed / 60
	var seconds = elapsed % 60
	timer_label.text = "Время: %02d:%02d" % [minutes, seconds]

	if GameManager.active_heist.has("stage"):
		stage_label.text = "Этап: %s" % GameManager.active_heist.stage.capitalize()

func _on_abort() -> void:
	GameManager.end_heist(false)
	UIManager.hide_heist_ui()
	UIManager.show_notification("Налёт отменён", "warning")