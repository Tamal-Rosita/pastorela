extends Node

@export var lobby_canvas_layer: CanvasLayer
@export var level_container: Node
@export var level_scene: PackedScene
@export var level_spawner: MultiplayerSpawner

@export var ip_line_edit: LineEdit
@export var status_label: Label
@export var not_connected_h_box: HBoxContainer
@export var host_h_box: HBoxContainer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	level_spawner.add_spawnable_scene(level_scene.get_path())
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.connected_to_server.connect(_on_connected_to_server)

func _on_host_button_pressed() -> void:
	not_connected_h_box.hide()
	host_h_box.show()
	Lobby.create_game()
	status_label.text = "Hosting!..."

func _on_join_button_pressed() -> void:
	not_connected_h_box.hide()
	Lobby.join_game(ip_line_edit.text)
	status_label.text = "Connecting..."

func _on_start_button_pressed() -> void:
	hide_menu.rpc()
	change_level.call_deferred(level_scene)
	
func change_level(scene):
	for child in level_container.get_children():
		level_container.remove_child(child)
		child.queue_free()
	level_container.add_child(scene.instantiate())

func _on_connection_failed() -> void:
	not_connected_h_box.show()
	status_label.text = "Failed to connect."

func _on_connected_to_server() -> void:
	status_label.text = "Connected!"

@rpc("call_local", "authority", "reliable")
func hide_menu():
	lobby_canvas_layer.visible = false
