class_name HumanoidPlayerController extends PlayerController

@export var animation_player: AnimationPlayer

@onready var _player_direction: Node3D = %PlayerDirection

var state: PlayerState = PlayerState.IDLE
enum PlayerState {
	IDLE,
	WALKING,
	JUMPING,
}

func _process(_delta: float) -> void:
	super(_delta)
	update_player_direction()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	super(delta)
	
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

func update_player_direction() -> void:
	if not is_zero_approx(velocity.length()):
		var look_direction: Vector2 = Vector2(velocity.z, velocity.x).normalized()
		_player_direction.rotation.y = look_direction.angle()