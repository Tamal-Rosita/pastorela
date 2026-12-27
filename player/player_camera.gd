class_name PlayerCamera extends Node3D

@export var phantom_camera: PhantomCamera3D

func add_target(target: Node3D):
	phantom_camera.follow_targets.append(target)

func remove_target(target: Node3D):
	phantom_camera.follow_targets.erase(target)