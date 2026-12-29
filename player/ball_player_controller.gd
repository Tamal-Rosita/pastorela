class_name BallPlayerController extends RigidBody3D

#region INPUT STRING NAMES
const INPUT_MOVE_LEFT_STRING: StringName = 'move_left'
const INPUT_MOVE_RIGHT_STRING: StringName = 'move_right'
const INPUT_MOVE_FORWARD_STRING: StringName = 'move_forward'
const INPUT_MOVE_BACKWARD_STRING: StringName = 'move_backward'
const INPUT_JUMP_STRING: StringName = 'jump'
#endregion

@export var player_camera: PackedScene

@export var enable_gravity: bool = true
@export var rolling_force: int = 40
# @export var SPEED: float = 5.0
# @export var JUMP_VELOCITY: float = 4.5

@onready var gravity: Vector3 = get_gravity() # Get gravity from project settings.

var camera_instance: PlayerCamera
var input_dir: Vector2
var jump_count: int = 0
var owner_id: int = 1
var movement_enabled: bool = true

var state: PlayerState = PlayerState.IDLE 
enum PlayerState {
	IDLE,
	ROLLING,
	JUMPING
}

func _enter_tree() -> void:
	owner_id = name.to_int()
	set_multiplayer_authority(owner_id)
	if owner_id != multiplayer.get_unique_id(): return
	set_up_camera()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if multiplayer.multiplayer_peer == null:	return
	if owner_id != multiplayer.get_unique_id(): return
	
func update_player_direction(direction: Vector3) -> void:
	if is_zero_approx(angular_velocity.length()):
		var look_direction: Vector2 = Vector2(direction.z, direction.x).normalized()
		global_rotation.y = look_direction.angle()

func _physics_process(delta: float) -> void:
	if owner_id != multiplayer.get_unique_id(): return

	if not movement_enabled: return

	# Handle jump.
	# if Input.is_action_just_pressed(INPUT_JUMP_STRING) and is_on_floor():
	# 	velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	input_dir = Input.get_vector(
			INPUT_MOVE_LEFT_STRING,
			INPUT_MOVE_RIGHT_STRING,
			INPUT_MOVE_FORWARD_STRING,
			INPUT_MOVE_BACKWARD_STRING)
	
	# if direction:
	# 	angular_velocity.z += direction.x * SPEED * delta
	# 	angular_velocity.x += direction.z * SPEED * delta
	# else:
	# 	angular_velocity.x = move_toward(angular_velocity.x, 0, SPEED * delta)
	# 	angular_velocity.z = move_toward(angular_velocity.z, 0, SPEED * delta)
	# move_and_slide()
	
	var cam_rotation_degrees: Vector3 = camera_instance.phantom_camera.get_third_person_rotation_degrees()
	var direction := Vector3(
			input_dir.x,
			0,
			input_dir.y).normalized().rotated(
				Vector3.UP, 
				deg_to_rad(cam_rotation_degrees.y + 90.0))
	angular_velocity += direction * rolling_force * delta


func set_up_camera() -> void:
	camera_instance =  player_camera.instantiate() as PlayerCamera
	get_tree().current_scene.add_child.call_deferred(camera_instance)
	camera_instance.add_target(self)