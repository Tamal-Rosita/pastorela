extends Node

@export var lobby_canvas_layer: CanvasLayer
@export var level_container: Node
@export var level_scenes: Array[PackedScene]
@export var level_spawner: MultiplayerSpawner
@export var level_option: OptionButton
@export var ip_line_edit: LineEdit
@export var name_line_edit: LineEdit
@export var color_option: OptionButton
@export var status_label: Label

@export var connected_panel: Panel
@export var players_v_box: VBoxContainer
@export var not_connected_h_box: HBoxContainer
@export var host_h_box: HBoxContainer
@export var player_element_box: PackedScene

var level_scene: PackedScene
var level_index: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Lobby.player_connected.connect(_on_player_connected)
	Lobby.player_disconnected.connect(_on_player_disconnected)
	
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	
	level_option.disabled = true
	Lobby.player_info.name = name_line_edit.text
	_update_level_scene(level_option.selected)
	
# func _process(_delta: float) -> void:(
# 	print(get_window().size)
# )

func _on_player_connected(peer_id, player_info) -> void:
	var my_player_element: PlayerElementBox = player_element_box.instantiate()
	my_player_element.update_player_data(peer_id, player_info)
	players_v_box.add_child.call_deferred(my_player_element)

func _on_player_disconnected(peer_id) -> void:
	print("Disconnected player: " + str(peer_id))
	
func change_level(scene):
	for child in level_container.get_children():
		level_container.remove_child(child)
		child.queue_free()
	level_container.add_child(scene.instantiate())

func _on_connection_failed() -> void:
	not_connected_h_box.show()
	connected_panel.hide()
	status_label.text = "Failed to connect."

func _on_connected_to_server() -> void:
	status_label.text = "Connected!"

@rpc("call_local", "authority", "reliable")
func hide_menu():
	lobby_canvas_layer.visible = false

@rpc("call_remote", "authority", "reliable")
func load_level_scene(index: int) -> void:
	level_option.select(index)
	_update_level_scene(index)
	
@rpc("call_local", "authority", "reliable")
func update_player_info(new_player_info) -> void:
	var player_id: int = multiplayer.get_remote_sender_id()
	Lobby.players[player_id] = new_player_info

func _on_host_button_pressed() -> void:
	host_h_box.show()
	connected_panel.show()
	not_connected_h_box.hide()
	level_option.disabled = false
	Lobby.create_game()
	status_label.text = "Hosting!..."

func _on_join_button_pressed() -> void:
	not_connected_h_box.hide()
	connected_panel.show()
	Lobby.join_game(ip_line_edit.text)
	status_label.text = "Connecting..."

func _on_start_button_pressed() -> void:
	hide_menu.rpc()
	load_level_scene.rpc(level_index)
	change_level.call_deferred(level_scene)
	
func _on_level_option_item_selected(index: int) -> void:
	_update_level_scene(index)
	load_level_scene.rpc(index)

func _on_name_line_edit_text_changed(new_text: String) -> void:
	Lobby.player_info.name = new_text
	update_player_info.rpc(Lobby.player_info)

func _on_color_option_item_selected(index: int) -> void:
	Lobby.player_info.color = color_option.get_item_text(index)
	update_player_info.rpc(Lobby.player_info)

func _update_level_scene(index: int) -> void:
	level_index = index
	level_scene = level_scenes[index]
	var level_path: String = level_scene.get_path()
	level_spawner.clear_spawnable_scenes()
	level_spawner.add_spawnable_scene(level_path)
	var short_path: String = level_path.replace("res://template/", "").simplify_path()
	print("Selected level name: " + short_path)
