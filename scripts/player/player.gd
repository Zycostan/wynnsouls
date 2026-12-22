extends CharacterBody3D
class_name Player

signal died
signal respawned

const respawn_delay := 3.5

@onready var input_gatherer = $Input as InputGatherer
@onready var model = $Model as PlayerModel
@onready var visuals = $Visuals as PlayerVisuals
@onready var camera_mount = $Cam
@onready var collider = $collider

var inventory : Inventory = Inventory.new()
var is_dead : bool = false
var respawn_form : Transform3D
var dead_gen : int = 0

func _ready() -> void:
	respawn_form = global_transform
	visuals.accept_model(model)

func _physics_process(delta):
	if is_dead:
		return
	
	var input = input_gatherer.gather_input()
	model.update(input, delta)
	
	input.queue_free()

func on_dead_state_entered() -> void:
	if is_dead:
		return
	
	is_dead = true
	velocity = Vector3.ZERO
	collider.set_deferred("disabled", true)
	dead_gen += 1
	var death_generation := dead_gen
	var death_timer := get_tree().create_timer(respawn_delay)
	death_timer.timeout.connect(on_respawn_timeout.bind(death_generation))
	died.emit()

func on_respawn_timeout(death_generation: int) -> void:
	if is_dead and death_generation == dead_gen:
		respawn()

func set_respawn_point(point: Transform3D) -> void:
	respawn_form = point

func respawn() -> void:
	if not is_dead:
		return
	
	dead_gen += 1
	global_transform = respawn_form
	velocity = Vector3.ZERO
	model.resources.health = model.resources.max_health
	model.resources.stamina = model.resources.max_stamina
	model.resources.clear_effects()
	model.resources.statuses.clear()
	model.switch_to("idle")
	collider.set_deferred("disabled", false)
	is_dead = false
	print(dead_gen)

func on_item_picked_up(item: Item):
	if item is Consumable:
		item = item.duplicate() # change per copy not tres
	inventory.add_item(item)

func toggle_equip(item: Item):
	if item is Consumable:
		inventory.equip_consumable(null if item == inventory.equipped_consumable else item)
		return
	if not (item is WeaponItem):
		return
	if not model.can_change_weapon():
		return
	if item == inventory.equipped_weapon:
		inventory.unequip_weapon()
		model.unequip_weapon()
		visuals.clear_weapon_visuals()
	else:
		inventory.equip_weapon(item)
		model.equip_weapon(item)
		visuals.show_weapon_visuals(item)

func use_quick_item() -> bool:
	var item := inventory.equipped_consumable
	if item == null:
		return false
	var used = item.use(self)
	if used:
		inventory.changed.emit() # refresh display
	return used
