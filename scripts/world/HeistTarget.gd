extends Area2D

class_name HeistTarget

@export var heist_type: String = "safe"
@export var district: String = "downtown"
@export var base_payout: int = 5000
@export var heat_gain: int = 15
@export var interaction_time: float = 5.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var progress_bar: ProgressBar = $ProgressBar
@onready var interaction_area: Area2D = $InteractionArea
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var current_interactor: Node = null
var progress: float = 0.0
var is_completed: bool = false
var cooldown_timer: float = 0.0
const COOLDOWN: float = 300.0

func _ready() -> void:
	_setup_visual()
	interaction_area.monitoring = true
	interaction_area.monitorable = false
	progress_bar.visible = false

func _setup_visual() -> void:
	match heist_type:
		"safe":
			sprite.modulate = Color(0.8, 0.6, 0.1)
		"alarm":
			sprite.modulate = Color(1.0, 0.2, 0.2)
		"cargo":
			sprite.modulate = Color(0.3, 0.7, 0.3)
		"fence":
			sprite.modulate = Color(0.5, 0.3, 0.8)
	sprite.texture = _create_texture(Vector2(48, 48), sprite.modulate)

func _create_texture(size: Vector2, color: Color) -> ImageTexture:
	var img = Image.create(int(size.x), int(size.y), false, Image.FORMAT_RGBA8)
	img.fill(color)
	return ImageTexture.create_from_image(img)

func interact(player: Node) -> void:
	if is_completed or cooldown_timer > 0.0:
		return
	if heist_type == "fence":
		_sell_loot(player)
	else:
		_start_heist(player)

func _start_heist(player: Node) -> void:
	current_interactor = player
	progress = 0.0
	progress_bar.visible = true
	progress_bar.value = 0.0
	animation_player.play("glow")

func _sell_loot(player: Node) -> void:
	var gm = GameManager
	var total_value = 0
	for item in gm.backpack:
		total_value += item.get("value", 100)
	if total_value > 0:
		gm.add_money(total_value, true)
		gm.backpack.clear()
		UIManager.show_notification("Продано на $%d" % total_value, "success")
		AudioManager.play_sfx("cash_register")
	else:
		UIManager.show_notification("Рюкзак пуст", "warning")

func _process(delta: float) -> void:
	if cooldown_timer > 0.0:
		cooldown_timer -= delta
		return

	if current_interactor:
		progress += delta / interaction_time
		progress_bar.value = progress * 100.0
		if progress >= 1.0:
			_complete_heist()

func _complete_heist() -> void:
	is_completed = true
	cooldown_timer = COOLDOWN
	progress_bar.visible = false
	animation_player.play("completed")
	current_interactor = null

	var loot = {
		"name": heist_type.capitalize() + " Loot",
		"value": base_payout / 2,
		"color": sprite.modulate,
		"type": "loot"
	}
	GameManager.add_to_backpack(loot)

	GameManager.start_heist({
		"type": heist_type,
		"district": district,
		"base_payout": base_payout,
		"heat_gain": heat_gain
	})

	UIManager.show_notification("Добыча получена! Бегите!", "success")
	AudioManager.play_sfx("heist_complete")

	call_deferred("_reset_after_delay")

func _reset_after_delay() -> void:
	await get_tree().create_timer(COOLDOWN).timeout
	is_completed = false
	animation_player.play("reset")