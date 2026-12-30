class_name PlayerElementBox extends HBoxContainer

@export var id_label: RichTextLabel
@export var name_label: RichTextLabel

func update_player_data(peer_id: int, player_info: Dictionary[Variant, Variant]) -> void:
	id_label.text = str(peer_id)
	name_label.text = player_info.name