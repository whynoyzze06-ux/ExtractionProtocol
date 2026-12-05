extends Area2D

class_name Hideout

@onready var interaction_area: Area2D = $InteractionArea
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	interaction_area.monitoring = true
	interaction_area.monitorable = false
	sprite.modulate = Color(0.2, 0.6, 0.9)
	sprite.texture = _create_texture(Vector2(64, 64), sprite.modulate)

func _create_texture(size: Vector2, color: Color) -> ImageTexture:
	var img = Image.create(int(size.x), int(size.y), false, Image.FORMAT_RGBA8)
	img.fill(color)
	return ImageTexture.create_from_image(img)

func interact(player: Node) -> void:
	UIManager.show_hideout()
	animation_player.play("activate")
	AudioManager.play_sfx("hideout_enter")