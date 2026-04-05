extends Node

var card: Dictionary

var button_pressed = false
var previous_mouse_position:Vector2 = Vector2.ZERO
var game_manager: Node
var hand_parent: HBoxContainer
var dragged_card = false
var original_coords = 0
var uppies_lerp: Tween
var hovered = false

@export var selected_y = 440
@export var hover_y = 460

func _ready() -> void:
	game_manager = get_tree().get_current_scene().get_node('game_manager')
	hand_parent = get_tree().get_current_scene().get_node('haggling_ui').get_node('hand_parent')
	
	if 'selected' in card and card.selected == true:
		uppies_lerp = create_tween()
		uppies_lerp.tween_property(self, "global_position:y", selected_y, 0)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if button_pressed:
		var current_mouse_position = get_viewport().get_mouse_position()
		var mouse_delta = current_mouse_position - previous_mouse_position
		
		self.position += mouse_delta
		
		previous_mouse_position = current_mouse_position
		
		if mouse_delta.length() >= 5:
			dragged_card = true
	
	if not find_child('Button').disabled and not button_pressed:
		if 'selected' in card and card.selected == true:
			uppies_lerp = create_tween()
			uppies_lerp.tween_property(self, "global_position:y", selected_y, .2)
		elif hovered:
			uppies_lerp = create_tween()
			uppies_lerp.tween_property(self, "global_position:y", hover_y, .2)
		elif not hovered:
			uppies_lerp = create_tween()
			uppies_lerp.tween_property(self, "global_position:y", hand_parent.global_position.y, .2)

func _on_button_button_down() -> void:
	if not game_manager.stop_everything:
		original_coords = self.global_position.x
		previous_mouse_position = get_viewport().get_mouse_position()
		button_pressed = true

func _on_button_button_up() -> void:
	if not game_manager.stop_everything:
		button_pressed = false
		
		if dragged_card:
			game_manager.select_card(card.id)
			dragged_card = false
			
			game_manager.update_card_order(self, self.global_position.x, original_coords)
			game_manager.render_hand()

func _on_button_mouse_entered() -> void:
	if not game_manager.stop_everything:
		hovered = true

func _on_button_mouse_exited() -> void:
	if not game_manager.stop_everything:
		hovered = false

func jiggle():
	# rotate right
	var tween_1 = create_tween()
	tween_1.set_ease(Tween.EASE_IN_OUT)
	tween_1.set_trans(Tween.TRANS_SINE)
	tween_1.tween_property(self, "rotation_degrees", 5, .05)
	await tween_1.finished
	
	# rotate left
	var tween_2 = create_tween()
	tween_2.set_ease(Tween.EASE_IN_OUT)
	tween_2.set_trans(Tween.TRANS_SINE)
	tween_2.tween_property(self, "rotation_degrees", -5, .05)
	await tween_2.finished
	
	# return to standard rotation
	var tween_3 = create_tween()
	tween_3.set_ease(Tween.EASE_IN_OUT)
	tween_3.set_trans(Tween.TRANS_SINE)
	tween_3.tween_property(self, "rotation_degrees", 0, .05)
