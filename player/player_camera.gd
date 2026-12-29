class_name PlayerCamera extends Node3D

@export var phantom_camera: PhantomCamera3D
@export var mouse_sensitivity: float = 0.05
@export var min_pitch: float = -89.9
@export var max_pitch: float = 50
@export var min_yaw: float = 0
@export var max_yaw: float = 360

func _ready() -> void:
	if phantom_camera.get_follow_mode() == PhantomCamera3D.FollowMode.THIRD_PERSON:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		
func _unhandled_input(event: InputEvent) -> void:
	if phantom_camera.get_follow_mode() != PhantomCamera3D.FollowMode.THIRD_PERSON: return
	_set_phantom_cam_rotation(phantom_camera, event)
		
func add_target(target: Node3D):
	if phantom_camera.follow_mode == PhantomCamera3D.FollowMode.GROUP:
		phantom_camera.follow_targets.append(target)
	else:
		phantom_camera.follow_target = target
		print(phantom_camera.follow_target.name)
	
func remove_target(target: Node3D):
	if not phantom_camera.follow_mode == PhantomCamera3D.FollowMode.GROUP:
		phantom_camera.follow_targets.erase(target)
	else:
		phantom_camera.follow_target = null

func _set_phantom_cam_rotation(phantom_cam: PhantomCamera3D, event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var cam_rotation_degrees: Vector3

		# Assigns the current 3D rotation of the SpringArm3D node - so it starts off where it is in the editor
		cam_rotation_degrees = phantom_cam.get_third_person_rotation_degrees()

		# Change the X rotation
		cam_rotation_degrees.x -= event.relative.y * mouse_sensitivity

		# Clamp the rotation in the X axis so it go over or under the target
		cam_rotation_degrees.x = clampf(cam_rotation_degrees.x, min_pitch, max_pitch)

		# Change the Y rotation value
		cam_rotation_degrees.y -= event.relative.x * mouse_sensitivity

		# Sets the rotation to fully loop around its target, but without going below or exceeding 0 and 360 degrees respectively
		cam_rotation_degrees.y = wrapf(cam_rotation_degrees.y, min_yaw, max_yaw)

		# Change the SpringArm3D node's rotation and rotate around its target
		phantom_cam.set_third_person_rotation_degrees(cam_rotation_degrees)