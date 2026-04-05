extends AnimatedSprite2D

@export var game_manager: Node
var animation_state = 'wave'
var waves = ['wave-0']
var idles = ['idle-0', 'idle-1']
var bargains = ['bargain-0', 'bargain-1', 'bargain-2', 'bargain-3']

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play('true-idle')
	toggle_idles()

func toggle_idles():
	# random delay
	await get_tree().create_timer(randf_range(2, 4)).timeout
	
	# switch to new idle animation
	if animation_state == 'idle':
		var temp_idles = idles.duplicate()
		temp_idles.remove_at(temp_idles.find(animation))
		
		animation = temp_idles[randi_range(0, temp_idles.size() - 1)]
	
	# loop the function
	toggle_idles()

func new_anim():
	# switch to new bargain animation
	var temp_bargains = bargains.duplicate()
	temp_bargains.remove_at(temp_bargains.find(animation))
		
	animation = temp_bargains[randi_range(0, temp_bargains.size() - 1)]

func flinch():
	play('flinch-0')
	await get_tree().create_timer(.33).timeout
	animation_state = 'idle'
	play('idle-0')

func begin():
	play('wave-0')
	await get_tree().create_timer(.7).timeout
	play('true-idle')
