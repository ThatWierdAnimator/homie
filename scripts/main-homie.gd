extends AnimatedSprite2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play('0')
	randomize_animations()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func randomize_animations():
	await get_tree().create_timer(randf_range(6, 9)).timeout
	var animations = Array(sprite_frames.get_animation_names()).filter(func (anim_name): return anim_name != animation)
	animation = animations[randi_range(0, animations.size() - 1)]
	
	randomize_animations()
