class_name Player
extends CharacterBody3D

#Configurables
@export_category("Movement")
@export var walkSpeed: float = 10.0
@export var sprintSpeed: float = 15.0
@export var jumpForce: float = 15.0
@export var gravity: float = -9.82

@export_category("Input")
@export var mouseSense: Vector2 = Vector2(1,1)

#References
var playerCamera: Camera3D
@onready var playerModels: Node3D = get_node("./PlayerModel")

# Members

## Input
var mouseDelta: Vector2

func _ready() -> void:
	set_multiplayer_authority(int(name))
	Dbg.pr(str("Spawned: ", name, " With authority for: ", get_multiplayer_authority()))
	playerCamera = get_node("./PlayerCamera")
	if not is_multiplayer_authority():
		playerCamera.free()
	else:
		playerModels.hide()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event):
	#Get mouse input
	if event is InputEventMouseMotion:
		mouseDelta += event.relative


func _process(delta: float) -> void:

	if is_multiplayer_authority():
		if Input.is_action_just_pressed("exit_mouse_capture"):
			if Input.mouse_mode != Input.MouseMode.MOUSE_MODE_VISIBLE:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			else:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


		#Mouse To Rotation
		var sampledMouseDelta = mouseDelta
		mouseDelta = Vector2()

		#Limit looking up and down to prevent looking too far up or down.
		const maxMinY = PI*0.5 # 180 Degrees in radians
		var summedMouseInput: Vector2 = Vector2(-sampledMouseDelta.x*mouseSense.x*0.01, -sampledMouseDelta.y*mouseSense.y*0.01)
		summedMouseInput.y = get_max_allowed_dist_with_delta(playerCamera.rotation.x, summedMouseInput.y, -maxMinY, maxMinY)

		## Perform the rotations
		rotate_y(summedMouseInput.x)
		playerCamera.rotate_x(summedMouseInput.y)

		#Movement
		var inputVector = Input.get_vector("move_right", "move_left", "move_forward", "move_backwards")
		var newVel = (transform.basis.z*inputVector.y + -transform.basis.x*inputVector.x).normalized() * walkSpeed
		velocity.x = newVel.x
		velocity.z = newVel.z

		#Gravity
		if not is_on_floor():
			velocity.y += gravity

		#Jump
		var shouldJump: bool = Input.is_action_just_pressed("move_jump") and is_on_floor()

		if shouldJump:
			velocity.y += jumpForce


		counter += 1
		if counter == 1:
			_sync_move.rpc(position, rotation)
			counter = 0
		move_and_slide()
var counter: int = 0

# Overcomplicated function for limiting rotation on camera
func get_max_allowed_dist_with_delta(value: float, delta: float, min: float, max: float)->float:

	var newValue = value + delta #The new value dev wants to set
	var clampedValue = clampf(newValue, min, max) # The clamped vakye from that "wanted" value

	if clampedValue == min:
		var amountDiscarded = clampedValue-newValue
		var amountAllowed = delta + amountDiscarded
		return amountAllowed
	elif clampedValue == max:
		var amountDiscarded = newValue-clampedValue
		var amountAllowed = delta - amountDiscarded
		return amountAllowed
	else:
		return delta

@rpc("any_peer", "call_local", "unreliable_ordered", 0)
func _sync_move(pos: Vector3, rot: Vector3):
	position = pos
	rotation = rot

@rpc("any_peer", "call_local", "reliable", 0)
func _on_killed():
	if is_multiplayer_authority():
		var rng = RandomNumberGenerator.new()
		position = Vector3(rng.randf_range(-20.0, 20.0), 0, rng.randf_range(-20.0, 20.0))
		rotation = Vector3.ZERO
	pass

@rpc("any_peer", "call_local", "reliable", 0)
func _on_shot(shooter_id: int):
	if shooter_id == get_multiplayer_authority():
		Dbg.pr(str("Local hit on ", name, " by ", shooter_id))
	else:
		Dbg.pr(str("Remote hit on ", name, " by ", shooter_id))
	if multiplayer.get_unique_id() == 1:
		_on_killed.rpc()
	pass
