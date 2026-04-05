extends TextureRect

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	wee()

func wee():
	var rotate = create_tween()
	
	rotate.tween_property(self, 'rotation', 360, 500)
	await rotate.finished
	rotation = 0
	wee()
