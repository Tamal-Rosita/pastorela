extends Node3D

signal toggle(is_active)

@export var is_active: bool = false
@export var plate_active: Node3D
@export var plate_idle: Node3D

var bodies_on_plate: int = 0

func set_visuals() -> void:
	plate_active.set_visible(is_active)
	plate_idle.set_visible(!is_active)

func update_state() -> void:
	is_active = bodies_on_plate > 0
	toggle.emit(is_active)
	set_visuals()

func _on_area_3d_body_exited(_body: Node3D) -> void:
	if multiplayer.multiplayer_peer == null: return
	if not multiplayer.is_server():	return
	bodies_on_plate -= 1
	update_state()

func _on_area_3d_body_entered(_body: Node3D) -> void:
	if multiplayer.multiplayer_peer == null: return
	if not multiplayer.is_server():	return
	bodies_on_plate += 1
	update_state()

func _on_multiplayer_synchronizer_delta_synchronized() -> void:
	set_visuals()
