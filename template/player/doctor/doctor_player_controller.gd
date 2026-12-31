class_name DoctorPlayerController extends HumanoidPlayerController

@export var doctor_config: DoctorConfig
@onready var transmission_indicator: Node3D = %TouchingIndicator
@onready var dance_indicator: OmniLight3D = %DanceIndicator

var bodies_touching: int = 0
var doctor_color: DoctorColor

func _process(delta: float) -> void:
	super(delta)
	if state == PlayerState.DANCING:
		dance_indicator.set_visible(true)
	else:
		dance_indicator.set_visible(false)

func set_doctor_color(_doctor_color: DoctorColor) -> void:
	set_light_indicator(_doctor_color.color)
	doctor_color = _doctor_color
	
func set_light_indicator(color: Color) -> void:
	dance_indicator.set_color(color)

func _on_area_3d_body_exited(body: Node3D) -> void:
	if body is HumanoidPlayerController and body.name != str(owner_id):
		bodies_touching -= 1
		transmission_indicator.set_visible(bodies_touching > 0)

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is HumanoidPlayerController and body.name != str(owner_id):
		bodies_touching += 1
		transmission_indicator.set_visible(bodies_touching > 0)

# TODO: Update colors remotely 
func _on_multiplayer_synchronizer_delta_synchronized() -> void:
	pass
	# var player_info = Lobby.players[multiplayer.get_unique_id()]
	# # print(player_info)
	# var color_string = player_info["color"]
	# # print(color_string)
	# doctor_color = doctor_config.color_dict[color_string]
