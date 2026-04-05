extends AnimatedSprite2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play("box")

func update_anim(anim):
	if sprite_frames.get_animation_names().has(anim.to_lower()):
		play(anim.to_lower())
	else:
		play('box')
