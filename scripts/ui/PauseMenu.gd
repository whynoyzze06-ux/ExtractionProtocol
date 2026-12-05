extends Control

@onready var resume_btn: Button = $PanelContainer/VBoxContainer/ResumeBtn
@onready var save_btn: Button = $PanelContainer/VBoxContainer/SaveBtn
@onready var settings_btn: Button = $PanelContainer/VBoxContainer/SettingsBtn
@onready var quit_btn: Button = $PanelContainer/VBoxContainer/QuitBtn
@onready var title_label: Label = $PanelContainer/VBoxContainer/TitleLabel

func _ready() -> void:
	resume_btn.pressed.connect(_on_resume)
	save_btn.pressed.connect(_on_save)
	settings_btn.pressed.connect(_on_settings)
	quit_btn.pressed.connect(_on_quit)
	title_label.text = "Extraction Protocol\nWHYNOYZZE PRODUCTION"

func _on_resume() -> void:
	UIManager.toggle_pause()

func _on_save() -> void:
	GameManager.save_game()
	UIManager.show_notification("Игра сохранена", "success")

func _on_settings() -> void:
	UIManager.show_notification("Настройки в разработке", "info")

func _on_quit() -> void:
	get_tree().quit()