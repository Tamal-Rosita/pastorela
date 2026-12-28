class_name PlayerCamera extends Node3D

@export var phantom_camera: PhantomCamera3D

func add_target(target: Node3D):
	if phantom_camera.follow_mode == PhantomCamera3D.FollowMode.GROUP:
		phantom_camera.follow_targets.append(target)
	else:
		phantom_camera.follow_target = target
	
func remove_target(target: Node3D):
	if not phantom_camera.follow_mode == PhantomCamera3D.FollowMode.GROUP:
		phantom_camera.follow_targets.erase(target)
	else:
		phantom_camera.follow_target = null