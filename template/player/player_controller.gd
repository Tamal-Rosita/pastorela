class_name PlayerController extends CharacterBody3D

#region INPUT STRING NAMES
const INPUT_MOVE_LEFT_STRING: StringName = 'move_left'
const INPUT_MOVE_RIGHT_STRING: StringName = 'move_right'
const INPUT_MOVE_FORWARD_STRING: StringName = 'move_forward'
const INPUT_MOVE_BACKWARD_STRING: StringName = 'move_backward'
const INPUT_JUMP_STRING: StringName = 'jump'
#endregion

@export var enable_gravity: bool = true
@export var JUMP_VELOCITY: float = 4.5
@export var SPEED: float = 5.0

@export var player_camera: PackedScene
@export var camera_mode: CameraMode = CameraMode.BOTH

@onready var gravity: Vector3 = get_gravity() # Get gravity from project settings.

enum CameraMode {
	FOLLOW,
	LOOK_AT,
	BOTH
}

var camera_instance: PlayerCamera
var input_dir: Vector2
var jump_count: int = 0
var owner_id: int = 1
var movement_enabled: bool = true

func _enter_tree() -> void:
	owner_id = name.to_int()
	set_multiplayer_authority(owner_id)
	if owner_id != multiplayer.get_unique_id(): return	
	set_up_camera()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if multiplayer.multiplayer_peer == null:	return
	if owner_id != multiplayer.get_unique_id(): return

func _physics_process(delta: float) -> void:
	if owner_id != multiplayer.get_unique_id(): return

	# Add the gravity.
	if enable_gravity and not is_on_floor():
		velocity += get_gravity() * delta
	
	if not movement_enabled: return

	# Handle jump.
	if Input.is_action_just_pressed(INPUT_JUMP_STRING) and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	input_dir = Input.get_vector(
			INPUT_MOVE_LEFT_STRING,
			INPUT_MOVE_RIGHT_STRING,
			INPUT_MOVE_FORWARD_STRING,
			INPUT_MOVE_BACKWARD_STRING)

func set_up_camera() -> void:
	camera_instance =  player_camera.instantiate() as PlayerCamera
	get_tree().current_scene.add_child.call_deferred(camera_instance)
	match camera_mode:
		CameraMode.FOLLOW:
			camera_instance.add_follow_target(self)
		CameraMode.LOOK_AT:
			camera_instance.add_look_at_target(self)
		_:
			camera_instance.add_follow_target(self)
			camera_instance.add_look_at_target(self)