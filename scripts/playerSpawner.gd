extends MultiplayerSpawner

class PlayerData:
	var id: int = 1

@export var playerScene: PackedScene

@onready var amServer = OS.get_cmdline_args().has("--am-server")
func _ready() -> void:
	spawn_function = _on_spawn_req

	if amServer:
		multiplayer.peer_connected.connect(_on_peer_connected)

#Only done on server
func _on_peer_connected(id: int):
	var newPlayer: Player = playerScene.instantiate()
	newPlayer.name = str(id)
	newPlayer.set_multiplayer_authority(id)
	get_node(spawn_path).add_child.call_deferred(newPlayer)
	newPlayer.position = Vector3.ZERO

func _on_spawn_req(data: Variant):
	Dbg.pr(data)
	pass
