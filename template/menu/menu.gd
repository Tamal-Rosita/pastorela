extends Node

@export var lobby_canvas_layer: CanvasLayer
@export var level_container: Node
@export var level_scenes: Array[PackedScene]
@export var level_spawner: MultiplayerSpawner
@export var level_option: OptionButton
@export var ip_line_edit: LineEdit
@export var status_label: Label

@export var connected_h_box: HBoxContainer
@export var not_connected_h_box: HBoxContainer
@export var host_h_box: HBoxContainer

var level_scene: PackedScene
var level_index: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	update_level_scene(level_option.selected)
	level_option.disabled = true
	
# func _process(_delta: float) -> void:(
# 	print(get_window().size)
# )
	
func _on_host_button_pressed() -> void:
	host_h_box.show()
	connected_h_box.show()
	not_connected_h_box.hide()
	level_option.disabled = false
	Lobby.create_game()
	status_label.text = "Hosting!..."

func _on_join_button_pressed() -> void:
	not_connected_h_box.hide()
	connected_h_box.show()
	Lobby.join_game(ip_line_edit.text)
	status_label.text = "Connecting..."

func _on_start_button_pressed() -> void:
	hide_menu.rpc()
	load_level_scene.rpc(level_index)
	change_level.call_deferred(level_scene)
	
func change_level(scene):
	for child in level_container.get_children():
		level_container.remove_child(child)
		child.queue_free()
	level_container.add_child(scene.instantiate())

func _on_connection_failed() -> void:
	not_connected_h_box.show()
	connected_h_box.hide()
	status_label.text = "Failed to connect."

func _on_connected_to_server() -> void:
	status_label.text = "Connected!"

@rpc("call_local", "authority", "reliable")
func hide_menu():
	lobby_canvas_layer.visible = false

@rpc("call_remote", "authority", "reliable")
func load_level_scene(index: int) -> void:
	level_option.select(index)
	update_level_scene(index)
	print(level_scene.get_name())
	
func update_level_scene(index: int) -> void:
	level_index = index
	level_scene = level_scenes[index]
	level_spawner.clear_spawnable_scenes()
	level_spawner.add_spawnable_scene(level_scene.get_path())
	
func _on_option_button_item_selected(index: int) -> void:
	update_level_scene(index)
	load_level_scene.rpc(index)
