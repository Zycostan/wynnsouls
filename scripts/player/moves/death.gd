extends Move

func on_enter_state():
	if humanoid.model.active_weapon:
		humanoid.model.active_weapon.is_attacking = false
	humanoid.velocity = Vector3.ZERO
	
	
	var player := humanoid as Player
	if player:
		player.on_dead_state_entered()

func default_lifecycle(_input : InputPackage):
	return "okay"
