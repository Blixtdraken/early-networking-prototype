extends Node3D



# References
@onready var thisPlayer: Player = get_parent()



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#Only handle gun logic like this if on local
	if thisPlayer.is_multiplayer_authority() and Input.is_action_just_pressed("action_shoot"):
		var space_state = get_world_3d().direct_space_state
		#Raycast 100 m in front of where camera is looking.
		var query = PhysicsRayQueryParameters3D.create(
			thisPlayer.playerCamera.global_position,
			thisPlayer.playerCamera.global_position + thisPlayer.playerCamera.global_basis.z*-100
		)

		var result = space_state.intersect_ray(query)

		if result:
			#Directly if collider is a player register hit. In otherwords just a hit scan
			if result.collider is Player:
				var hitPlayer: Player = result.collider
				hitPlayer._on_shot.rpc(thisPlayer.get_multiplayer_authority())
				DebugDraw3D.draw_sphere(result.position, 0.2, Color.GREEN)
			else:
				DebugDraw3D.draw_sphere(result.position, 0.2, Color.RED)
		pass
