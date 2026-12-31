class_name BallPlayerCanvas extends CanvasLayer

@export var visible_on_ready: bool = false
@export var power_progress_bar: ProgressBar

func _ready() -> void:
	set_visible(visible_on_ready)

func set_limit_values(min_value:float, max_value: float) -> void:
	power_progress_bar.set_min(min_value)	
	power_progress_bar.set_max(max_value)
	
func set_power_value(value: float) -> void:
	power_progress_bar.set_value(value)