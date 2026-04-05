extends AnimatedSprite2D

var camera: Camera2D
var homie: AnimatedSprite2D
var merchandise: AnimatedSprite2D
var game_manager: Node
var library: Node
var ui: CanvasLayer

var song: Dictionary

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# get nodes
	camera = get_tree().get_current_scene().get_node('Camera2D')
	homie = get_tree().get_current_scene().get_node('homie')
	merchandise = get_tree().get_current_scene().get_node('merchandise')
	game_manager = get_tree().get_current_scene().get_node('game_manager')
	library = get_tree().get_current_scene().get_node('library')
	ui = get_tree().get_current_scene().get_node('haggling_ui')
	
	# reset values
	merchandise.visible = false

func move_to_position(target_pos: Vector2, duration: float):
	var walk_tween : Tween = create_tween()
	walk_tween.tween_property(self, "position", target_pos, duration)

func zooming(state):
	if state == 'beginning':
		camera.zoom = Vector2(1, 1)
	elif state == 'anticipation':
		# zooming in tween
		var start_tween : Tween = create_tween()
		start_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		start_tween.tween_property(camera, "zoom", Vector2(0.95, 0.95), 0.2)
		await start_tween.finished
	elif state == 'overshot':
		# zooming in tween
		var start_tween : Tween = create_tween()
		start_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		start_tween.tween_property(camera, "zoom", Vector2(1.2, 1.2), 0.1)
		await start_tween.finished
		
		# fully zoomed in delay
		await get_tree().create_timer(.15).timeout
		
		# zoom out of overshot
		var end_tween : Tween = create_tween()
		end_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		end_tween.tween_property(camera, "zoom", Vector2(1, 1), 0.05)

func walk_up():
	# reset values
	merchandise.visible = false
	ui.visible = false
	flip_h = false
	zooming('beginning')
	play('walk-1')
	
	# move client to position
	move_to_position(Vector2(340, 391), song.walk_time - song.start)
	for i in song.steps:
		# alternate animations
		if animation == 'walk-0':
			play('walk-1')
		elif animation == 'walk-1':
			play('walk-0')
		
		await get_tree().create_timer((song.walk_time - song.start) / song.steps).timeout
	# anticipation
	if not game_manager.selling:
		play('place-0')
	else:
		play('idle-0')
		
		homie.animation_state = 'place'
		homie.animation = 'place-0'
	zooming('anticipation')
	await get_tree().create_timer(song.place_time - song.walk_time).timeout
	
	# placing
	if not game_manager.selling:
		play('place-1')
		homie.flinch()
	else:
		homie.animation = 'place-1'
	zooming('overshot')
	merchandise.visible = true
	await get_tree().create_timer(.5).timeout
	
	# aftermath
	play('idle-0')
	homie.animation_state = 'idle'
	homie.animation = 'idle-0'
	ui.visible = true

func leave():
	# start walking
	flip_h = true
	move_to_position(Vector2(-132.0, 377), 2)
	play('walk-1')
	
	# move it baby
	for i in 5:
		# alternate animations
		if animation == 'walk-0':
			play('walk-1')
		elif animation == 'walk-1':
			play('walk-0')
		
		await get_tree().create_timer(2.0 / 6).timeout

func rebuttal():
	animation = 'rebuttal-0'
	await get_tree().create_timer(1).timeout
	animation = 'idle-0'
