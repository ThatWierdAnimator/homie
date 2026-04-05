extends VBoxContainer

@export var credits: CanvasLayer
@export var options: CanvasLayer
@export var tutorial: CanvasLayer

@export var dimmer: ColorRect

var tutorial_page = 0
var tutorial_text = ['This is a game about GAMBLING. The core is buying boxes, and deciding whether to open them or keep them sealed.', 'You play cards each turn to sway the price in your favor. If you are buying you make the item cheaper, if you are selling the item becomes more expensive.', 'You can play up to 5 cards at a time. Each card tells you how much annoyance it costs at the top of the card. Cards play from left to right. You can rearrange the order of the cards by dragging them.', "The client has a few moves too. After each turn you make, the client will sway the price in their favor proportionally to how annoyed they are. This caps at 100 annoyance.", "The client also has a bond meter. You can increase bond with the client to multiply your price sways. 10 bond multiplies sways by 10%, 20 bond multiplies by 20%, etc. Bond has no cap.", "Once you buy a box, you can choose to open it or keep it sealed. If you keep it sealed, you will sell the box for it's original value of $1.00.", "If you open the box you will get a trinket that helps your run in some way. If you don't want it, tough luck cause it's sell price is always less than the box's sell price.", "There is also a chance to get a new card when opening a box.", "Kept trinkets will go on your trinket shelf. Rearrange them by clicking and dragging them. If you want to sell a trinket on your shelf, click on it then click sell to add it to the sell pool.", "You need to make enough money to pay rent each round or you will lose. Rent is collected when rounds reaches 0.", "Survive paying rent 5 times to win the game!", "Note: Do not open a box when you already have 5 trinkets. It will not let you get anymore, and you can't sell old trinkets to make room. (if i had more time i'd fix it i swear)"]

func _ready() -> void:
	dimmer.visible = false
	dimmer.modulate = Color(1, 1, 1, 0)
	
	credits.visible = false
	options.visible = false
	tutorial.visible = false

func _on_start_button_down() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_quit_button_down() -> void:
	get_tree().quit()

func _on_credits_button_down() -> void:
	credits.find_child('credits').global_position.y = 700
	dimmer.visible = true
	credits.visible = true
	
	var dim_tween = create_tween()
	dim_tween.set_ease(Tween.EASE_IN_OUT)
	dim_tween.set_trans(Tween.TRANS_SINE)
	dim_tween.tween_property(dimmer, "modulate", Color(1, 1, 1, 1), .5)
	
	var tween_1 = create_tween()
	tween_1.set_ease(Tween.EASE_IN_OUT)
	tween_1.set_trans(Tween.TRANS_SINE)
	tween_1.tween_property(credits.find_child('credits'), "global_position:y", 115, .5)
	await tween_1.finished
	var tween_2 = create_tween()
	tween_2.set_ease(Tween.EASE_IN_OUT)
	tween_2.set_trans(Tween.TRANS_SINE)
	tween_2.tween_property(credits.find_child('credits'), "global_position:y", 125, .2)

func _quit_credits_button_down() -> void:
	var dim_tween = create_tween()
	dim_tween.set_ease(Tween.EASE_IN_OUT)
	dim_tween.set_trans(Tween.TRANS_SINE)
	dim_tween.tween_property(dimmer, "modulate", Color(1, 1, 1, 0), .5)
	
	var tween_3 = create_tween()
	tween_3.set_ease(Tween.EASE_IN_OUT)
	tween_3.set_trans(Tween.TRANS_SINE)
	tween_3.tween_property(credits.find_child('credits'), "global_position:y", 115, .2)
	await tween_3.finished
	var tween_4 = create_tween()
	tween_4.set_ease(Tween.EASE_IN_OUT)
	tween_4.set_trans(Tween.TRANS_SINE)
	tween_4.tween_property(credits.find_child('credits'), "global_position:y", 700, .5)
	await tween_4.finished
	
	dimmer.visible = false
	credits.visible = false

func _on_quit_options_button_down() -> void:
	var dim_tween = create_tween()
	dim_tween.set_ease(Tween.EASE_IN_OUT)
	dim_tween.set_trans(Tween.TRANS_SINE)
	dim_tween.tween_property(dimmer, "modulate", Color(1, 1, 1, 0), .5)
	
	var tween_3 = create_tween()
	tween_3.set_ease(Tween.EASE_IN_OUT)
	tween_3.set_trans(Tween.TRANS_SINE)
	tween_3.tween_property(options.find_child('options'), "global_position:y", 115, .2)
	await tween_3.finished
	var tween_4 = create_tween()
	tween_4.set_ease(Tween.EASE_IN_OUT)
	tween_4.set_trans(Tween.TRANS_SINE)
	tween_4.tween_property(options.find_child('options'), "global_position:y", 700, .5)
	await tween_4.finished
	
	dimmer.visible = false
	options.visible = false

func _on_options_button_down() -> void:
	options.find_child('options').global_position.y = 700
	dimmer.visible = true
	options.visible = true
	
	var dim_tween = create_tween()
	dim_tween.set_ease(Tween.EASE_IN_OUT)
	dim_tween.set_trans(Tween.TRANS_SINE)
	dim_tween.tween_property(dimmer, "modulate", Color(1, 1, 1, 1), .5)
	
	var tween_1 = create_tween()
	tween_1.set_ease(Tween.EASE_IN_OUT)
	tween_1.set_trans(Tween.TRANS_SINE)
	tween_1.tween_property(options.find_child('options'), "global_position:y", 115, .5)
	await tween_1.finished
	var tween_2 = create_tween()
	tween_2.set_ease(Tween.EASE_IN_OUT)
	tween_2.set_trans(Tween.TRANS_SINE)
	tween_2.tween_property(options.find_child('options'), "global_position:y", 125, .2)

func _on_nex_tutorial_button_down() -> void:
	tutorial_page += 1
	update_tutorial()

func update_tutorial():
	if tutorial_page < tutorial_text.size() and tutorial_page >= 0:
		tutorial.get_child(0).get_child(0).find_child('title').text = 'Page ' + str(tutorial_page)
		tutorial.get_child(0).get_child(0).find_child('content').find_child('Label').text = tutorial_text[tutorial_page]
		tutorial.get_child(0).get_child(0).find_child('content').find_child('image').texture = load("res://sprites/tutorial/" + str(tutorial_page) + ".png")
	else:
		var dim_tween = create_tween()
		dim_tween.set_ease(Tween.EASE_IN_OUT)
		dim_tween.set_trans(Tween.TRANS_SINE)
		dim_tween.tween_property(dimmer, "modulate", Color(1, 1, 1, 0), .5)
		
		var tween_3 = create_tween()
		tween_3.set_ease(Tween.EASE_IN_OUT)
		tween_3.set_trans(Tween.TRANS_SINE)
		tween_3.tween_property(tutorial.find_child('tutorial'), "global_position:y", 115, .2)
		await tween_3.finished
		var tween_4 = create_tween()
		tween_4.set_ease(Tween.EASE_IN_OUT)
		tween_4.set_trans(Tween.TRANS_SINE)
		tween_4.tween_property(tutorial.find_child('tutorial'), "global_position:y", 700, .5)
		await tween_4.finished
		
		dimmer.visible = false
		tutorial.visible = false
		
		tutorial_page = 0

func _on_tutorial_button_down() -> void:
	tutorial.find_child('tutorial').global_position.y = 700
	dimmer.visible = true
	tutorial.visible = true
	
	tutorial.get_child(0).get_child(0).find_child('title').text = 'Page ' + str(0)
	tutorial.get_child(0).get_child(0).find_child('content').find_child('Label').text = tutorial_text[0]
	tutorial.get_child(0).get_child(0).find_child('content').find_child('image').texture = load("res://sprites/tutorial/" + str(0) + ".png")
	
	var dim_tween = create_tween()
	dim_tween.set_ease(Tween.EASE_IN_OUT)
	dim_tween.set_trans(Tween.TRANS_SINE)
	dim_tween.tween_property(dimmer, "modulate", Color(1, 1, 1, 1), .5)
	
	var tween_1 = create_tween()
	tween_1.set_ease(Tween.EASE_IN_OUT)
	tween_1.set_trans(Tween.TRANS_SINE)
	tween_1.tween_property(tutorial.find_child('tutorial'), "global_position:y", 115, .5)
	await tween_1.finished
	var tween_2 = create_tween()
	tween_2.set_ease(Tween.EASE_IN_OUT)
	tween_2.set_trans(Tween.TRANS_SINE)
	tween_2.tween_property(tutorial.find_child('tutorial'), "global_position:y", 125, .2)

func _on_previous_tutorial_button_down() -> void:
	tutorial_page -= 1
	update_tutorial()
