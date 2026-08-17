extends CharacterBody3D


#Configurables
@export_category("Movement")
@export var walkSpeed = 10
@export var sprintSpeed = 15
@export var jumpForce = 15
@export var gravity = -9.82

@export_category("Input")
@export var mouseSense: Vector2 = Vector2(1,1)

@export_category("Misc")
@export var localPlayer: bool

#References
var playerCamera: Camera3D

# Members

## Input
var mouseDelta: Vector2

func _ready() -> void:
	if localPlayer:
		playerCamera = get_node("./PlayerCamera")

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event):
	#Get mouse input
	if event is InputEventMouseMotion:
		mouseDelta += event.relative


func _process(delta: float) -> void:

	if localPlayer:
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


		move_and_slide()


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
