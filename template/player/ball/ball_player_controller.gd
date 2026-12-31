class_name BallPlayerController extends RigidBody3D

#region INPUT STRING NAMES
const INPUT_MOVE_LEFT_STRING: StringName = 'move_left'
const INPUT_MOVE_RIGHT_STRING: StringName = 'move_right'
const INPUT_MOVE_FORWARD_STRING: StringName = 'move_forward'
const INPUT_MOVE_BACKWARD_STRING: StringName = 'move_backward'
const INPUT_JUMP_STRING: StringName = 'jump'
const INPUT_POWER_STRING: StringName = 'power'
#endregion

@export var jump_force: float = 500
@export var max_power: float = 700
@export var min_power: float = 300
@export var power_increment: float = 50
@export var rolling_force: float = 40

@export var player_camera: PackedScene
@export var player_canvas: PackedScene
@export var enable_gravity: bool = true

@onready var gravity: Vector3 = get_gravity() # Get gravity from project settings.

var current_power: float = min_power
var camera_instance: PlayerCamera
var canvas_instance: BallPlayerCanvas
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
	
	$FloorCheck.set_as_top_level(true)
	
	set_up_camera()
	set_up_canvas()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if multiplayer.multiplayer_peer == null:	return
	if owner_id != multiplayer.get_unique_id(): return

	if Input.is_action_just_pressed(INPUT_POWER_STRING):
		canvas_instance.set_visible(true)	
	
	if Input.is_action_pressed(INPUT_POWER_STRING):
		current_power += power_increment * delta
		canvas_instance.set_power_value(current_power)
	
func update_player_direction(direction: Vector3) -> void:
	if is_zero_approx(angular_velocity.length()):
		var look_direction: Vector2 = Vector2(direction.z, direction.x).normalized()
		global_rotation.y = look_direction.angle()

func _physics_process(delta: float) -> void:
	if owner_id != multiplayer.get_unique_id(): return

	if not movement_enabled: return
	
	# As the ball moves, move the raycast along with it
	$FloorCheck.global_transform.origin = global_transform.origin

	# Get the input direction and handle the movement/deceleration.
	input_dir = Input.get_vector(
			INPUT_MOVE_LEFT_STRING,
			INPUT_MOVE_RIGHT_STRING,
			INPUT_MOVE_FORWARD_STRING,
			INPUT_MOVE_BACKWARD_STRING)
	
	var cam_rotation_degrees: Vector3 = camera_instance.phantom_camera.get_third_person_rotation_degrees()
	
	var direction := Vector3(
		input_dir.x,
		0,
		input_dir.y
		).rotated(
			Vector3.UP, 
			deg_to_rad(cam_rotation_degrees.y + 90.0)
		).normalized()
	angular_velocity += direction * rolling_force * delta

	# Handle jump.
	if Input.is_action_just_pressed(INPUT_JUMP_STRING) and $FloorCheck.is_colliding():
		apply_impulse(Vector3.UP * jump_force, Vector3())

	# Handle attack
	if Input.is_action_just_released(INPUT_POWER_STRING):
		var cam_direction = Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(cam_rotation_degrees.y))
		apply_impulse(cam_direction * current_power, Vector3())
		current_power = min_power
		canvas_instance.set_power_value(current_power)
		canvas_instance.set_visible(false)

func set_up_camera() -> void:
	camera_instance =  player_camera.instantiate() as PlayerCamera
	get_tree().current_scene.add_child.call_deferred(camera_instance)
	camera_instance.add_follow_target(self)
	
func set_up_canvas() -> void:
	canvas_instance = player_canvas.instantiate() as CanvasLayer
	get_tree().current_scene.add_child.call_deferred(canvas_instance)
	canvas_instance.set_limit_values(min_power, max_power)
	canvas_instance.set_power_value(current_power)
	canvas_instance.set_visible(true)