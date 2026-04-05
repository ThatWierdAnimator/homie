extends HSlider

var bus_index: int

func _ready() -> void:
	bus_index = AudioServer.get_bus_index("Master")
	value_changed.connect(_on_value_changed)

func _on_value_changed(number: float):
	AudioServer.set_bus_volume_db(
		bus_index,
		linear_to_db(number)
	)
