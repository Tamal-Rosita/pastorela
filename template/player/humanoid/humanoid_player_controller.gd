class_name HumanoidPlayerController extends PlayerController

@export var animation_player: AnimationPlayer

#region INPUT STRING NAMES
@export var ANIMATION_IDLE_STRING: StringName = "Idle"
@export var ANIMATION_JUMP_STRING: StringName = "Jump"
@export var ANIMATION_WALK_STRING: StringName = "Walk"
@export var ANIMATION_DANCE_STRING: StringName = "Dance"
#endregion

#region INPUT STRING NAMES
const INPUT_DANCE_STRING: StringName = 'dance'
#endregion

@onready var _player_direction: Node3D = %PlayerDirection

var state: PlayerState = PlayerState.IDLE
enum PlayerState {
	IDLE,
	WALKING,
	JUMPING,
	DANCING,
}

func _process(_delta: float) -> void:
	super(_delta)
	update_player_direction()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	super(delta)
	
	if camera_instance == null: return
	var cam_rotation_degrees: Vector3 = camera_instance.phantom_camera.get_global_rotation_degrees()
	
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).rotated(Vector3.UP,
			deg_to_rad(cam_rotation_degrees.y)).normalized()
	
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

	if Input.is_action_pressed(INPUT_DANCE_STRING) and is_on_floor():
		state = PlayerState.DANCING

	update_player_animation(state)
	move_and_slide()

func update_player_direction() -> void:
	if not is_zero_approx(velocity.length()):
		var look_direction: Vector2 = Vector2(velocity.z, velocity.x).normalized()
		_player_direction.rotation.y = look_direction.angle()
		
func update_current_animation() -> void:
	animation_player.play(animation_player.current_animation)
	
func update_player_animation(player_state: PlayerState) -> void:
	match player_state:
		PlayerState.JUMPING:
			animation_player.play(ANIMATION_JUMP_STRING)
		PlayerState.WALKING:
			animation_player.play(ANIMATION_WALK_STRING)
		PlayerState.DANCING:
			animation_player.play(ANIMATION_DANCE_STRING)
		_:
			animation_player.play(ANIMATION_IDLE_STRING)
