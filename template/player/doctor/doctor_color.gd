class_name DoctorColor extends Resource

enum PlayerColor {
	RED,
	BLUE,
	YELLOW,
	GREEN
}
	
@export var player_color: PlayerColor = PlayerColor.RED
@export var color: Color = Color.RED
@export var texture: Texture

func _init(_player_color:=PlayerColor.RED) -> void:
	player_color = _player_color
	match player_color:
		PlayerColor.RED:
			color = Color.RED
		PlayerColor.BLUE:
			color = Color.BLUE
		PlayerColor.YELLOW:
			color = Color.YELLOW
		PlayerColor.GREEN:
			color = Color.GREEN