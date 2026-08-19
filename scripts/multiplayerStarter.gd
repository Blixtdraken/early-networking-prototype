extends Node

var amServer: bool

func _ready() -> void:


	amServer = OS.get_cmdline_args().has("--am-server")
	Dbg.pr("Started")
	var peer = ENetMultiplayerPeer.new()
	if amServer:
		# Create server.
		peer.create_server(2113, 16)
		Dbg.pr("Server created")
	else:
		# Create client.
		peer.create_client("127.0.0.1", 2113)
		Dbg.pr("Client created")

	multiplayer.multiplayer_peer = peer

	multiplayer.connected_to_server.connect(_on_connect)
	multiplayer.connection_failed.connect(_on_failed_connect)
	multiplayer.server_disconnected.connect(_on_disconnect)
	pass

func _on_connect():
	Dbg.pr("Connected")

func _on_disconnect():
	Dbg.pr("Disconnected")


func _on_failed_connect():
	Dbg.pr("Connection failed")
