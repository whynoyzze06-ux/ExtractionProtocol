extends CharacterBody2D

class_name Player

@export var base_speed: float = 300.0
@export var sprint_multiplier: float = 1.7
@export var interaction_range: float = 50.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var interaction_area: Area2D = $InteractionArea
@onready var light_2d: Light2D = $Light2D

var current_velocity: Vector2 = Vector2.ZERO
var is_sprinting: bool = false
var stamina: float = 100.0
var max_stamina: float = 100.0
var stamina_regen: float = 15.0
var stamina_drain: float = 25.0
var last_move_direction: Vector2 = Vector2.RIGHT

signal interacted_with(target: Node)
signal stamina_changed(current: float, max: float)

func _ready() -> void:
	add_to_group("player")
	interaction_area.monitoring = true
	interaction_area.monitorable = false
	_setup_animations()

func _setup_animations() -> void:
	animated_sprite.animation = "idle_down"

func _physics_process(delta: float) -> void:
	_handle_movement(delta)
	_handle_stamina(delta)
	velocity = current_velocity
	move_and_slide()

func _handle_movement(delta: float) -> void:
	var input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	is_sprinting = Input.is_action_pressed("sprint") and stamina > 10.0 and input_dir != Vector2.ZERO

	var speed = base_speed * (sprint_multiplier if is_sprinting else 1.0)
	current_velocity = input_dir * speed

	if input_dir != Vector2.ZERO:
		last_move_direction = input_dir
		_update_animation(input_dir, is_sprinting)
	else:
		animated_sprite.animation = "idle_" + _get_direction_suffix(last_move_direction)

func _update_animation(dir: Vector2, running: bool) -> void:
	var suffix = _get_direction_suffix(dir)
	var prefix = "run_" if running else "walk_"
	animated_sprite.animation = prefix + suffix

func _get_direction_suffix(dir: Vector2) -> String:
	if abs(dir.x) > abs(dir.y):
		return "right" if dir.x > 0 else "left"
	return "down" if dir.y > 0 else "up"

func _handle_stamina(delta: float) -> void:
	if is_sprinting:
		stamina = max(0.0, stamina - stamina_drain * delta)
	else:
		stamina = min(max_stamina, stamina + stamina_regen * delta)
	stamina_changed.emit(stamina, max_stamina)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_E:
				_try_interact()
			KEY_Q:
				_drop_current_item()
			KEY_TAB:
				GameManager.set_role(GameManager.Role((GameManager.current_role + 1) % 3))

func _try_interact() -> void:
	var overlapping = interaction_area.get_overlapping_bodies()
	for body in overlapping:
		if body.has_method("interact"):
			body.interact(self)
			interacted_with.emit(body)
			return

func _drop_current_item() -> void:
	var backpack = GameManager.backpack
	if backpack.is_empty():
		return
	var item = backpack.pop_back()
	GameManager._spawn_world_item(item, global_position)

func take_damage(amount: int) -> void:
	if GameManager.current_role == GameManager.Role.CRIMINAL:
		GameManager._drop_all_backpack()
	get_tree().reload_current_scene()

func get_interaction_target() -> Node:
	var overlapping = interaction_area.get_overlapping_bodies()
	for body in overlapping:
		if body.has_method("interact"):
			return body
	return null