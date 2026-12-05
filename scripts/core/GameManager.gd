extends Node

class_name GameManager

signal role_changed(role: String)
signal money_changed(amount: int)
signal reputation_changed(faction: String, amount: int)
signal district_lockdown(district_id: String, active: bool)
signal game_over(won: bool)

enum Role { CIVILIAN, POLICE, CRIMINAL }
enum DistrictStatus { CALM, ALERT, LOCKDOWN }

const ROLE_COLORS = {
	Role.CIVILIAN: Color(0.3, 0.8, 0.3),
	Role.POLICE: Color(0.3, 0.5, 1.0),
	Role.CRIMINAL: Color(1.0, 0.3, 0.3)
}

const ROLE_NAMES = {
	Role.CIVILIAN: "Гражданский",
	Role.POLICE: "Полиция",
	Role.CRIMINAL: "Криминальный"
}

var current_role: Role = Role.CIVILIAN
var current_district: String = "downtown"
var money: int = 0
var secure_money: int = 0
var backpack: Array[Dictionary] = []
var backpack_capacity: int = 20
var reputation: Dictionary = {
	"police": 0,
	"criminals": 0,
	"civilians": 0
}
var hideout_level: int = 1
var laundry_speed: float = 1.0
var laundry_timer: float = 0.0
var dirty_money_pending: int = 0

var district_status: Dictionary = {}
var active_heist: Dictionary = {}
var heat_level: int = 0
var max_heat: int = 100

func _ready() -> void:
	initialize_districts()
	_load_save()

func initialize_districts() -> void:
	district_status = {
		"downtown": DistrictStatus.CALM,
		"industrial": DistrictStatus.CALM,
		"suburbs": DistrictStatus.CALM,
		"docks": DistrictStatus.CALM,
		"financial": DistrictStatus.CALM
	}

func set_role(new_role: Role) -> void:
	if current_role == Role.CRIMINAL and new_role != Role.CRIMINAL:
		_drop_all_backpack()
	current_role = new_role
	role_changed.emit(ROLE_NAMES[new_role])
	_update_heat_on_role_change()

func _update_heat_on_role_change() -> void:
	match current_role:
		Role.CRIMINAL:
			heat_level = max(heat_level, 20)
		Role.POLICE:
			heat_level = max(0, heat_level - 30)
		Role.CIVILIAN:
			heat_level = max(0, heat_level - 10)

func add_money(amount: int, dirty: bool = true) -> void:
	if dirty:
		dirty_money_pending += amount
	else:
		money += amount
	money_changed.emit(money + secure_money)

func add_secure_money(amount: int) -> void:
	secure_money += amount
	money_changed.emit(money + secure_money)

func can_carry_more() -> bool:
	return backpack.size() < backpack_capacity

func add_to_backpack(item: Dictionary) -> bool:
	if not can_carry_more():
		return false
	backpack.append(item)
	return true

func remove_from_backpack(index: int) -> Dictionary:
	if index >= 0 and index < backpack.size():
		return backpack.remove_at(index)
	return {}

func _drop_all_backpack() -> void:
	if backpack.is_empty():
		return
	var drop_position = _get_player_position()
	for item in backpack:
		_spawn_world_item(item, drop_position)
	backpack.clear()

func _get_player_position() -> Vector2:
	var player = get_tree().get_first_node_in_group("player")
	return player.global_position if player else Vector2.ZERO

func _spawn_world_item(item: Dictionary, position: Vector2) -> void:
	var scene = preload("res://scenes/world/WorldItem.tscn").instantiate()
	scene.setup(item, position)
	get_tree().current_scene.add_child(scene)

func start_heist(heist_data: Dictionary) -> void:
	active_heist = heist_data
	active_heist.start_time = Time.get_unix_time_from_system()
	active_heist.stage = "infiltration"
	heat_level += heist_data.heat_gain
	_set_district_status(heist_data.district, DistrictStatus.ALERT)

func complete_heist_stage(stage: String) -> void:
	if not active_heist:
		return
	active_heist.stage = stage
	match stage:
		"loot":
			heat_level += 15
		"escape":
			heat_level += 25
			_set_district_status(active_heist.district, DistrictStatus.LOCKDOWN)

func end_heist(success: bool) -> void:
	if not active_heist:
		return
	if success:
		var payout = active_heist.base_payout
		add_money(payout, true)
		reputation_changed.emit("criminals", 10)
	else:
		heat_level += 40
		reputation_changed.emit("police", -15)
	active_heist = {}
	_set_district_status(current_district, DistrictStatus.CALM)

func _set_district_status(district: String, status: DistrictStatus) -> void:
	if district_status.has(district):
		district_status[district] = status
		district_lockdown.emit(district, status == DistrictStatus.LOCKDOWN)

func process_laundry(delta: float) -> void:
	if dirty_money_pending <= 0:
		return
	laundry_timer += delta * laundry_speed
	if laundry_timer >= 10.0:
		var amount = min(100 * hideout_level, dirty_money_pending)
		dirty_money_pending -= amount
		add_secure_money(amount)
		laundry_timer = 0.0

func upgrade_hideout() -> bool:
	var cost = hideout_level * 5000
	if secure_money < cost:
		return false
	secure_money -= cost
	hideout_level += 1
	laundry_speed *= 1.5
	backpack_capacity += 5
	money_changed.emit(money + secure_money)
	return true

func get_heat_percentage() -> float:
	return heat_level / max_heat

func is_district_locked(district: String) -> bool:
	return district_status.get(district, DistrictStatus.CALM) == DistrictStatus.LOCKDOWN

func get_total_money() -> int:
	return money + secure_money

func get_dirty_money() -> int:
	return dirty_money_pending

func _process(delta: float) -> void:
	process_laundry(delta)
	_decay_heat(delta)

func _decay_heat(delta: float) -> void:
	if heat_level > 0 and active_heist.is_empty():
		heat_level = max(0, heat_level - int(5 * delta))

func _load_save() -> void:
	if SaveSystem.has_save():
		var data = SaveSystem.load()
		current_role = data.get("role", Role.CIVILIAN)
		money = data.get("money", 0)
		secure_money = data.get("secure_money", 0)
		backpack = data.get("backpack", [])
		hideout_level = data.get("hideout_level", 1)
		laundry_speed = data.get("laundry_speed", 1.0)
		reputation = data.get("reputation", reputation)
		heat_level = data.get("heat_level", 0)

func save_game() -> void:
	var data = {
		"role": current_role,
		"money": money,
		"secure_money": secure_money,
		"backpack": backpack,
		"hideout_level": hideout_level,
		"laundry_speed": laundry_speed,
		"reputation": reputation,
		"heat_level": heat_level
	}
	SaveSystem.save(data)