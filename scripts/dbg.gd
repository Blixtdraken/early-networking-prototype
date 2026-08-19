extends Node

var amServer = OS.get_cmdline_args().has("--am-server")

func pr(value: Variant):
	if amServer:
		print("Server: ", value)
	else:
		print("Client - ", multiplayer.get_unique_id(), ": ", value)
