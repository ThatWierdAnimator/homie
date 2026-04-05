extends Control

@export var description: VBoxContainer
@export var sell_menu: VBoxContainer

var trinket: Dictionary

var button_pressed = false
var previous_mouse_position:Vector2 = Vector2.ZERO
var game_manager: Node
var trinket_parent: HBoxContainer
var dragged_trinket = false
var previous_coords = 0

func _ready() -> void:
	game_manager = get_tree().get_current_scene().get_node('game_manager')
	trinket_parent = get_tree().get_current_scene().get_node('trinket_parent')

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if button_pressed:
		var current_mouse_position = get_viewport().get_mouse_position()
		var mouse_delta = current_mouse_position - previous_mouse_position
		
		self.position += mouse_delta
		
		previous_mouse_position = current_mouse_position
		
		if dragged_trinket:
			description.visible = false
			sell_menu.visible = false
		
		if mouse_delta != Vector2.ZERO:
			dragged_trinket = true

func _on_button_button_down() -> void:
	dragged_trinket = false
	previous_coords = self.global_position.x
	previous_mouse_position = get_viewport().get_mouse_position()
	button_pressed = true

func _on_button_button_up() -> void:
	if not dragged_trinket:
		if sell_menu.visible:
			sell_menu.visible = false
		else:
			sell_menu.visible = true
		description.visible = false
	else:
		game_manager.render_trinkets()
		game_manager.update_trinket_order(self, self.global_position.x, previous_coords)
		
	button_pressed = false
	dragged_trinket = false

func _on_button_mouse_entered() -> void:
	description.visible = true

func _on_button_mouse_exited() -> void:
	description.visible = false

func _on_sell_button_down() -> void:
	if not game_manager.stop_everything:
		game_manager.trinkets.erase(trinket)
		game_manager.selling_items.append(trinket)
		
		game_manager.render_trinkets()

func _on_button_focus_exited() -> void:
	await get_tree().create_timer(.1).timeout
	sell_menu.visible = false

func jiggle():
	# rotate right
	var tween_1 = create_tween()
	tween_1.set_ease(Tween.EASE_IN_OUT)
	tween_1.set_trans(Tween.TRANS_SINE)
	tween_1.tween_property(self.find_child('Button').find_child('Sprite2D'), "rotation_degrees", 8, .05)
	await tween_1.finished
	
	# rotate left
	var tween_2 = create_tween()
	tween_2.set_ease(Tween.EASE_IN_OUT)
	tween_2.set_trans(Tween.TRANS_SINE)
	tween_2.tween_property(self.find_child('Button').find_child('Sprite2D'), "rotation_degrees", -8, .05)
	await tween_2.finished
	
	# return to standard rotation
	var tween_3 = create_tween()
	tween_3.set_ease(Tween.EASE_IN_OUT)
	tween_3.set_trans(Tween.TRANS_SINE)
	tween_3.tween_property(self.find_child('Button').find_child('Sprite2D'), "rotation_degrees", 0, .05)
