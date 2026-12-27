class_name PlayerController extends CharacterBody3D

#region INPUT STRING NAMES
const INPUT_MOVE_LEFT_STRING: StringName = 'move_left'
const INPUT_MOVE_RIGHT_STRING: StringName = 'move_right'
const INPUT_MOVE_FORWARD_STRING: StringName = 'move_forward'
const INPUT_MOVE_BACKWARD_STRING: StringName = 'move_backward'
const INPUT_JUMP_STRING: StringName = 'jump'
#endregion

@export var animation_player: AnimationPlayer

@export var SPEED: float = 5.0
@export var JUMP_VELOCITY: float = 4.5
@export var enable_gravity: bool = true
@export var mouse_sensitivity: float = 0.05
# @export var mesh_faces_camera_direction: bool = false

@onready var _camera: Camera3D
@onready var _player_direction: Node3D = %PlayerDirection
@onready var gravity: Vector3 = get_gravity() # Get gravity from project settings.

var movement_enabled: bool = true
var state: PlayerState = PlayerState.IDLE
enum PlayerState {
	IDLE,
	WALKING,
	JUMPING,
}


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if not is_zero_approx(velocity.length()):
		var look_direction: Vector2 = Vector2(velocity.z, velocity.x).normalized()
		_player_direction.rotation.y = look_direction.angle()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if enable_gravity and not is_on_floor():
		velocity += get_gravity() * delta
	
	if not movement_enabled: return

	# Handle jump.
	if Input.is_action_just_pressed(INPUT_JUMP_STRING) and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	var input_dir := Input.get_vector(
			INPUT_MOVE_LEFT_STRING,
			INPUT_MOVE_RIGHT_STRING,
			INPUT_MOVE_FORWARD_STRING,
			INPUT_MOVE_BACKWARD_STRING)
	
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		
		
	if is_on_floor() and not velocity.is_zero_approx():
		state = PlayerState.WALKING
	elif is_on_floor():
		state = PlayerState.IDLE
	else:
		state = PlayerState.JUMPING

	match state:
		PlayerState.WALKING:
			animation_player.play("Walk")
		PlayerState.IDLE:
			animation_player.play("Idle")
		PlayerState.JUMPING:
			animation_player.play("Jump")

	move_and_slide()
