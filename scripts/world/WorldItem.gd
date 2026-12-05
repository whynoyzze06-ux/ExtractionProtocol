extends Area2D

class_name WorldItem

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var pickup_area: Area2D = $PickupArea
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var item_data: Dictionary = {}
var bob_timer: float = 0.0

func setup(data: Dictionary, position: Vector2) -> void:
	item_data = data
	global_position = position
	_sprite_from_data()
	pickup_area.monitoring = true
	pickup_area.monitorable = false
	animation_player.play("bob")

func _sprite_from_data() -> void:
	var color = item_data.get("color", Color.WHITE)
	var size = item_data.get("size", Vector2(24, 24))
	sprite.modulate = color
	sprite.texture = _create_texture(size, color)

func _create_texture(size: Vector2, color: Color) -> ImageTexture:
	var img = Image.create(int(size.x), int(size.y), false, Image.FORMAT_RGBA8)
	img.fill(color)
	var tex = ImageTexture.create_from_image(img)
	return tex

func _on_pickup_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if GameManager.add_to_backpack(item_data):
			AudioManager.play_sfx("pickup")
			queue_free()
		else:
			UIManager.show_notification("Рюкзак полон!", "warning")

func _process(delta: float) -> void:
	bob_timer += delta * 2.0
	position.y = sin(bob_timer) * 3.0