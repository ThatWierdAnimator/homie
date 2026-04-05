extends Node

# prefab loading
var card_prefab = preload("res://prefabs/card_prefab.tscn")
var trinket_prefab = preload("res://prefabs/trinket_prefab.tscn")
var line = preload("res://prefabs/line.tscn")
var client_prefab = preload("res://prefabs/client.tscn")

# miscellanous
@export_group('miscellanous')
@export var money = 2
@export var hands = 4
@export var max_rounds = 6
@export var round_requirement = 5
var rounds_left: int
@export var tax = 2
@export var rounds_done = 0
var song: Dictionary
var stop_everything = false
@export var endless = false

# everything that directly affects the price of the item
@export var base_price = 1.0
var modifier = 1
@export var selling = true
@export var buy_price_curve: Curve

# grab UI elements
@export_group("UI Grabbing")
@export var price_text: Label
@export var modifier_text: Label
@export var money_text: Label
@export var rounds_text: Label
@export var tax_text: Label
@export var hand_parent: HBoxContainer
@export var trinket_parent: HBoxContainer
@export var annoyance_text: Label
@export var bond_text: Label
@export var hands_text: Label
@export var winner: CanvasLayer
@export var loser: CanvasLayer
@export var haggling_ui: CanvasLayer
# trinket menu
@export var trinket_menu: VBoxContainer
signal choice_made
var choice = 'no'
# card menu
@export var newcard_menu: VBoxContainer
signal card_selected

# client stats
@export_group("Client Stats")
@export var bond = 0
@export var annoyance = 0
var annoyance_mult = 1
var sway_mult = 1
var bond_mult = 1

# relating to cards
@export_group("Cards")
@export var library: Node
var deck = []
var hand = []
var selected_cards = []
@export var hand_size = 8
@export var selected_hand_size = 5
var cards_can_be_annoying = true
var last_positive_sway = 0

# relating to trinkets
@export_group("Trinkets")
var trinkets = []
@export var max_trinkets = 5
var first_card = true
var megaphone_card: Dictionary
var selling_items = []

# sprite and audio grabbing
@export_group('Sprites and Audio')
@export var homie: AnimatedSprite2D
var client: AnimatedSprite2D
@export var merchandise: AnimatedSprite2D
@export var jippy: AudioStreamPlayer2D
signal force_song_end

func _ready() -> void:
	#trinkets.append(library.all_trinkets[0])
	#trinkets[0].price = 1.0
	
	song = library.jippy[randi_range(0, library.jippy.size() - 1)]
	#song = library.jippy[2]
	
	trinket_menu.get_parent().get_parent().visible = false
	get_parent().find_child('haggling_ui').visible = false
	winner.visible = false
	loser.visible = false
	
	deck.append(library.all_cards[0])
	deck.append(library.all_cards[1])
	rounds_left = max_rounds
	
	render_trinkets()
	await get_new_card(true)
	var new_client = client_prefab.instantiate()
	get_tree().root.add_child(new_client)
	client = new_client.get_child(0)
	client.song = song
	client.walk_up()
	jippy.song = song
	jippy.begin_song()
	homie.begin()
	
	await delay(.01)
	deal_hand()
	update_ui()

func _sort_name(a, b) -> bool:  
	return a.name < b.name

func _process(_delta: float) -> void:
	pass

# when the "deal!" button is clicked, call this function
func _on_deal_button_button_down() -> void:
	if (not stop_everything and selling) or (not selling and money - (base_price - base_price * buy_price_curve.sample(float(modifier * 100 - 100))) >= 0):
		jippy.end_song()
		client.leave()
		homie.animation_state = 'true-idle'
		homie.animation = 'true-idle'
		
		for trinket in trinkets:
			if trinket.trigger == 'deal':
				if 'condition' in trinket:
					if trinket.condition.call():
						trinket_parent.get_children().filter(func (node): return node.trinket.id == trinket.id)[0].jiggle()
						await trinket.effect.call()
						update_ui()
						await delay(.5)
				else:
					trinket_parent.get_children().filter(func (node): return node.trinket.id == trinket.id)[0].jiggle()
					await trinket.effect.call()
					update_ui()
					await delay(.5)
		
		if selling:
			# add money gained
			money += base_price * modifier
			
			selling_items.remove_at(0)
			
			haggling_ui.visible = false
			merchandise.visible = false
			
			update_ui()
			await delay(2)
		else:
			# subtract money spent
			if money - (base_price - base_price * buy_price_curve.sample(float(modifier * 100 - 100))) >= 0:
				money -= base_price - base_price * buy_price_curve.sample(float(modifier * 100 - 100))
				
				update_ui()
				await get_new_trinket()
			else:
				# too expensive
				pass
		
		_on_no_deal_button_button_down(true)

# when the submit button is clicked
func _on_submit_button_button_down() -> void:
	if hands > 0 and hand.filter(func (card): return 'selected' in card and card.selected).size() > 0 and not stop_everything:
		stop_everything = true
		homie.animation_state = 'bargain'
		await handle_hand()
		homie.animation_state = 'idle'
		homie.animation = homie.idles[0]
		
		await delay(.5)
		client.rebuttal()
		await delay(.5)
		
		stop_everything = false
		modifier -= float(annoyance) / 100 / 3
		hands -= 1
		
		
		deal_hand()
		update_ui()

# when no deal is accepted, also takes on function for the deal button
func _on_no_deal_button_button_down(deal = false) -> void:
	if not stop_everything:
		haggling_ui.visible = false
		merchandise.visible = false
		homie.animation_state = 'true_idle'
		homie.animation = 'true-idle'
		if not deal:
			jippy.end_song()
			client.leave()
			
			await delay(2)
			
			force_song_end.emit()
		else:
			force_song_end.emit()
			
		
		if selling_items.size() > 0:
			selling = true
		else:
			selling = false
		
		# update rounds_left count
		rounds_left -= 1
		# if there are no rounds left
		if rounds_left <= 0:
			rounds_left = max_rounds
			money -= tax
			tax += 2
			rounds_done += 1
		
		# reset values
		modifier = 1
		selected_cards = []
		hands = 4
		annoyance = 0
		bond = 0
		hand = []
		
		if selling:
			base_price = selling_items[0].price
			merchandise.update_anim(selling_items[0].name)
		else:
			base_price = 1.0
			merchandise.update_anim('Box')
		
		if rounds_done >= round_requirement and endless == false:
			winner.visible = true
			winner.find_child('background').global_position.y = 680
			var tween_1 = create_tween()
			tween_1.set_ease(Tween.EASE_IN_OUT)
			tween_1.set_trans(Tween.TRANS_SINE)
			tween_1.tween_property(winner.find_child('background'), "global_position:y", 115, .5)
			await tween_1.finished
			var tween_2 = create_tween()
			tween_2.set_ease(Tween.EASE_IN_OUT)
			tween_2.set_trans(Tween.TRANS_SINE)
			tween_2.tween_property(winner.find_child('background'), "global_position:y", 125, .2)
			
			await choice_made
			
			if choice == 'yes':
				endless = true
				
				var tween_3 = create_tween()
				tween_3.set_ease(Tween.EASE_IN_OUT)
				tween_3.set_trans(Tween.TRANS_SINE)
				tween_3.tween_property(winner.find_child('background'), "global_position:y", 115, .2)
				await tween_3.finished
				var tween_4 = create_tween()
				tween_4.set_ease(Tween.EASE_IN_OUT)
				tween_4.set_trans(Tween.TRANS_SINE)
				tween_4.tween_property(winner.find_child('background'), "global_position:y", 700, .5)
				await tween_4.finished
				winner.visible = false
				
				homie.animation_state = 'wave'
				var working_library = library.jippy.duplicate()
				working_library.erase(song)
				song = working_library[randi_range(0, working_library.size() - 1)]
				var new_client = client_prefab.instantiate()
				get_tree().root.add_child(new_client)
				client = new_client.get_child(0)
				client.song = song
				client.walk_up()
				jippy.song = song
				jippy.begin_song()
				homie.begin()
				
				deal_hand()
				update_ui()
			else:
				print('oooooo go back to main menu oooooo')
		elif money == 0 and selling_items.size() <= 0 or money < 0:
			loser.visible = true
			loser.find_child('background').global_position.y = 680
			var tween_1 = create_tween()
			tween_1.set_ease(Tween.EASE_IN_OUT)
			tween_1.set_trans(Tween.TRANS_SINE)
			tween_1.tween_property(loser.find_child('background'), "global_position:y", 115, .5)
			await tween_1.finished
			var tween_2 = create_tween()
			tween_2.set_ease(Tween.EASE_IN_OUT)
			tween_2.set_trans(Tween.TRANS_SINE)
			tween_2.tween_property(loser.find_child('background'), "global_position:y", 125, .2)
			
			await choice_made
			
			if choice == 'yes':
				restart()
				
				var tween_3 = create_tween()
				tween_3.set_ease(Tween.EASE_IN_OUT)
				tween_3.set_trans(Tween.TRANS_SINE)
				tween_3.tween_property(loser.find_child('background'), "global_position:y", 115, .2)
				await tween_3.finished
				var tween_4 = create_tween()
				tween_4.set_ease(Tween.EASE_IN_OUT)
				tween_4.set_trans(Tween.TRANS_SINE)
				tween_4.tween_property(loser.find_child('background'), "global_position:y", 700, .5)
				await tween_4.finished
				loser.visible = false
			else:
				print('oooooo go back to main menu oooooo')
		else:
			# song things
			homie.animation_state = 'wave'
			var working_library = library.jippy.duplicate()
			working_library.erase(song)
			song = working_library[randi_range(0, working_library.size() - 1)]
			var new_client = client_prefab.instantiate()
			get_tree().root.add_child(new_client)
			client = new_client.get_child(0)
			client.song = song
			client.walk_up()
			jippy.song = song
			jippy.begin_song()
			homie.begin()
			
			deal_hand()
			update_ui()

# updates all ui
func update_ui() -> void:
	annoyance = clamp(annoyance, -INF, 100)
	
	money_text.text = '$' + ("%.2f" % money)
	
	if selling:
		modifier_text.text = '+ ' + str(int(round((modifier - 1) * 100))) + '%'
		price_text.text = '$' + ("%.2f" % (base_price * modifier))
	else:
		modifier_text.text = '- ' + str(int(buy_price_curve.sample((modifier * 100 - 100)) * 100)) + '%'
		price_text.text = '$' + ("%.2f" % (base_price - base_price * buy_price_curve.sample((modifier * 100 - 100))))
	
	annoyance_text.text = str(int(floor(annoyance)))
	bond_text.text = str(int(floor(bond)))
	hands_text.text = str(hands)
	rounds_text.text = str(rounds_left)
	tax_text.text = '$' + ("%.2f" % tax)

# handles any increase in price modifier
func increase_modifier(increase, is_card = false, is_welly_work = false) -> void:
	if is_card:
		modifier += increase * (1 + float(bond) / 100) * sway_mult
		if not is_welly_work:
			last_positive_sway = increase * (1 + float(bond) / 100) * sway_mult
	else:
		modifier += increase * (1 + float(bond) / 100) * sway_mult

# handles any increase in bond
func increase_bond(increase) -> void:
	bond += increase * bond_mult

# handles any increase annoyance
func increase_annoyance(increase, is_card = false) -> void:
	if annoyance_mult <= 0:
		annoyance_mult = 0.1
	
	if is_card:
		if cards_can_be_annoying:
			annoyance += increase * annoyance_mult
	else:
		annoyance += increase * annoyance_mult

# handles any decrease in bond
func decrease_bond(decrease) -> void:
	bond -= decrease

# handles any decrease in annoyance
func decrease_annoyance(decrease) -> void:
	annoyance -= decrease

# handles the hand submitted
func handle_hand() -> void:
	# reset variables
	annoyance_mult = 1
	sway_mult = 1
	bond_mult = 1
	first_card = true
	megaphone_card = {}
	cards_can_be_annoying = true
	last_positive_sway = 0
	
	# sort trinkets into their trinkets
	var start_triggers = []
	var card_triggers = []
	var end_triggers = []
	for trinket in trinkets:
		# family guy gets a special case
		if 'copy_right' in trinket and trinket.copy_right and trinket.id < trinkets.size() - 1:
			trinket.trigger = trinkets[trinket.id + 1].trigger
			trinket.effect = trinkets[trinket.id + 1].effect
			
			if 'condition' in trinkets[trinket.id + 1]:
				trinket.condition = trinkets[trinket.id + 1].condition
		elif 'copy_right' in trinket and trinket.copy_right:
			trinket.condition = func(): return false
			trinket.effect = func(): pass
			trinket.trigger = 'none'
			
		if trinket.trigger == 'start':
			start_triggers.append(trinket)
		
		if trinket.trigger == 'card':
			card_triggers.append(trinket)
		
		if trinket.trigger == 'end':
			end_triggers.append(trinket)
	
	# filter hand for all selected cards
	for card in hand:
		if card.selected:
			selected_cards.append(card)
	
	# trigger all trinkets that trigger before the turn
	for trinket in start_triggers:
		if 'condition' in trinket:
			if trinket.condition.call():
				trinket_parent.get_children().filter(func (node): return node.trinket.id == trinket.id)[0].jiggle()
				await trinket.effect.call()
				update_ui()
				await delay(.5)
		else:
			trinket_parent.get_children().filter(func (node): return node.trinket.id == trinket.id)[0].jiggle()
			await trinket.effect.call()
			update_ui()
			await delay(.5)

	# call each card's effect and add annoyance
	for card in selected_cards:
		library.card = card
		await handle_card(card)
		
		for trinket in card_triggers:
			if 'condition' in trinket:
				if trinket.condition.call():
					trinket_parent.get_children().filter(func (node): return node.trinket.id == trinket.id)[0].jiggle()
					await trinket.effect.call()
					update_ui()
					await delay(.5)
			else:
				trinket_parent.get_children().filter(func (node): return node.trinket.id == trinket.id)[0].jiggle()
				await trinket.effect.call()
				update_ui()
				await delay(.5)
		
		if first_card:
			first_card = false
		
		if card == megaphone_card:
			sway_mult -= 1
	
	# trigger all trinkets that trigger at the end of the turn
	for trinket in end_triggers:
		if 'condition' in trinket:
			if trinket.condition.call():
				trinket_parent.get_children().filter(func (node): return node.trinket.id == trinket.id)[0].jiggle()
				await trinket.effect.call()
				update_ui()
				await delay(.5)
		else:
			trinket_parent.get_children().filter(func (node): return node.trinket.id == trinket.id)[0].jiggle()
			await trinket.effect.call()
			update_ui()
			await delay(.5)
	
	# delete all used cards
	for card in selected_cards:
		hand.erase(card)
	
	# reset selected cards
	selected_cards = []
	
	update_ui()
	render_hand()

# handle card
func handle_card(card):
	for trinket in trinkets:
		if trinket.trigger == 'trigger':
			if 'condition' in trinket:
				if trinket.condition.call():
					trinket_parent.get_children().filter(func (node): return node.trinket.id == trinket.id)[0].jiggle()
					await trinket.effect.call()
					update_ui()
					await delay(.5)
			else:
				trinket_parent.get_children().filter(func (node): return node.trinket.id == trinket.id)[0].jiggle()
				await trinket.effect.call()
				update_ui()
				await delay(.5)
	
	hand_parent.get_children().filter(func (node): return node.card.id == card.id)[0].jiggle()
	homie.new_anim()
	card.effect.call()
	increase_annoyance(card.cost)
	
	update_ui()
	
	await delay(.5)

# deals a hand to the player
func deal_hand() -> void:
	while hand.size() < hand_size:
		# get the card to be dealt
		var card_type = randi_range(0, deck.size() - 1)
		#var card_type = 0
		
		# add the card variable to the hand and give it it's id number
		var card = deck[card_type].duplicate(true)
		hand.append(card)
		
		# add values to the card
		card.selected = false
	
	render_hand()

# update cards in the scene to the new hand array
func render_hand() -> void:
	# delete all cards rendered in the current hand
	for card in hand_parent.get_children():
		card.queue_free()
	
	# instatiate all the new cards
	var ids = 0
	for card in hand:
		var new_card = card_prefab.instantiate()
		
		# add values to the card
		card.id = ids
		new_card.card = card
		
		hand_parent.add_child(new_card)
		
		# customize card
		new_card.find_child('title').text = card.name
		new_card.find_child('description').text = card.description
		new_card.find_child('cost').text = str(card.cost)
		new_card.find_child('Button').find_child('sprite').texture = load("res://sprites/cards/" + card.name.to_lower() + ".png")
		
		# bind selection code to the card node
		new_card.find_child('Button').pressed.connect(select_card.bind(ids))
		ids += 1

# renders the trinkets
func render_trinkets() -> void:
	for trinket in trinket_parent.get_children():
		trinket.queue_free()
	
	for i in trinkets.size():
		# add trinket to container
		var new_trinket = trinket_prefab.instantiate()
		trinket_parent.add_child(new_trinket)
		
		# add values to the trinkets
		trinkets[i].id = i
		new_trinket.trinket = trinkets[i]
		
		# customize trinket
		new_trinket.find_child('VBoxContainer').find_child('name').text = trinkets[i].name
		new_trinket.find_child('VBoxContainer').find_child('description').text = trinkets[i].description
		new_trinket.find_child('Button').find_child('Sprite2D').texture = load('res://sprites/trinkets/' + trinkets[i].name.to_lower() + '.png')
		new_trinket.find_child('VBoxContainer2').find_child('description').text = 'Put this trinket up for sale for $' + str('%.2f' % trinkets[i].price) + '?'

# toggle card in and out of the selected cards array
func select_card(id):
	if not stop_everything:
		# find the card that matches the id of the card selected
		for card in hand:
			if card.id == id:
				# if the card is already selected remove it from the selected array
				if card.selected:
					card.selected = false
				else:
					# if the card is not selected, check if there's room then select if there is
					if get_selected_card_amount() < selected_hand_size:
						card.selected = true
				
				break

# return the amount of selected cards in your hand
func get_selected_card_amount():
	var selected_count = 0
	for card in hand:
		if card.selected:
			selected_count += 1
	
	return selected_count

# hell on earth
func update_card_order(dragged_card, dragged_coords, original_coords):
	var leftest_card_x = hand_parent.position.x + hand_parent.size.x / 2 - (hand_parent.get_children()[0].size.x * hand.size() + hand_parent.get_theme_constant("separation") * hand.size()) / 2
	var target_index: int
	
	# get target index, changes if card is dragged to the left or right
	if (dragged_coords > original_coords):
		@warning_ignore("integer_division")
		target_index = clamp(int(dragged_coords - leftest_card_x) / int(hand_parent.get_children()[0].size.x + hand_parent.get_theme_constant("separation")), 0, hand.size() - 1)
	else:
		@warning_ignore("integer_division")
		target_index = clamp(int(dragged_coords - leftest_card_x + hand_parent.get_children()[0].size.x) / int(hand_parent.get_children()[0].size.x + hand_parent.get_theme_constant("separation")), 0, hand.size() - 1)
	
	hand.remove_at(dragged_card.card.id)
	hand.insert(target_index, dragged_card.card)
	
	hand_parent.move_child(hand_parent.get_children()[dragged_card.card.id], target_index)

# is there hell on maaaaaaaars
func update_trinket_order(dragged_trinket, dragged_coords, original_coords):
	var leftest_trinket_x = trinket_parent.position.x + trinket_parent.size.x / 2 - (trinket_parent.get_children()[0].size.x * trinkets.size() + trinket_parent.get_theme_constant("separation") * trinkets.size()) / 2
	@warning_ignore("integer_division")
	var target_index: int
	
	# get target index, changes if card is dragged to the left or right
	if (dragged_coords > original_coords):
		@warning_ignore("integer_division")
		target_index = clamp(int(dragged_coords - leftest_trinket_x) / int(trinket_parent.get_children()[0].size.x + trinket_parent.get_theme_constant("separation")), 0, hand.size() - 1)
	else:
		@warning_ignore("integer_division")
		target_index = clamp(int(dragged_coords - leftest_trinket_x + trinket_parent.get_children()[0].size.x) / int(trinket_parent.get_children()[0].size.x + trinket_parent.get_theme_constant("separation")), 0, trinkets.size() - 1)
	
	trinkets.remove_at(dragged_trinket.trinket.id)
	target_index = clamp(target_index, 0, trinkets.size())
	trinkets.insert(target_index, dragged_trinket.trinket)
	
	render_trinkets()

# opens the box
func get_new_trinket(rigged = false):
	stop_everything = true
	
	var new_trinket: Dictionary
	var working_library = library.all_trinkets.duplicate()
	for trinket in trinkets:
		working_library.erase(trinket)
	
	# get possible trinket
	while not 'name' in new_trinket:
		var random = randi_range(0, 100)
		if random >= 0 and random <= 15 and working_library.filter(func (trinket): return trinket.rarity == 'junk').size() > 0:
			new_trinket = working_library.filter(func (trinket): return trinket.rarity == 'junk')[randi_range(0, working_library.filter(func (trinket): return trinket.rarity == 'junk').size() - 1)]
		elif random > 15 and random <= 50 and working_library.filter(func (trinket): return trinket.rarity == 'common').size() > 0:
			new_trinket = working_library.filter(func (trinket): return trinket.rarity == 'common')[randi_range(0, working_library.filter(func (trinket): return trinket.rarity == 'common').size() - 1)]
		elif random > 50 and random < 85 and working_library.filter(func (trinket): return trinket.rarity == 'uncommon').size() > 0:
			new_trinket = working_library.filter(func (trinket): return trinket.rarity == 'uncommon')[randi_range(0, working_library.filter(func (trinket): return trinket.rarity == 'uncommon').size() - 1)]
		elif random > 85 and random <= 100 and working_library.filter(func (trinket): return trinket.rarity == 'rare').size() > 0:
			new_trinket = working_library.filter(func (trinket): return trinket.rarity == 'rare')[randi_range(0, working_library.filter(func (trinket): return trinket.rarity == 'rare').size() - 1)]
	
	# reset trinket menu
	trinket_menu.get_parent().get_parent().visible = true
	trinket_menu.get_parent().scale = Vector2(0, 0)
	trinket_menu.get_parent().get_parent().find_child('background').modulate = Color(1, 1, 1, 0)
	trinket_menu.get_parent().find_child('open button').visible = true
	trinket_menu.get_parent().find_child('keep button').visible = true
	trinket_menu.get_parent().texture = load("res://sprites/ui/closed box menu.png")
	trinket_menu.get_parent().position.x = 125
	trinket_menu.get_parent().find_child('shine').visible = false
	trinket_menu.find_child('trinket display').visible = false
	trinket_menu.get_parent().find_child('info_menu').modulate = Color(1, 1, 1, 0)
	
	var opacity_tween = create_tween()
	opacity_tween.set_ease(Tween.EASE_IN_OUT)
	opacity_tween.tween_property(trinket_menu.get_parent().get_parent().find_child('background'), "modulate", Color(1, 1, 1, 1), .5)
	var scale_tween = create_tween()
	scale_tween.set_ease(Tween.EASE_OUT)
	scale_tween.set_trans(Tween.TRANS_SINE)
	scale_tween.tween_property(trinket_menu.get_parent(), "scale", Vector2(1.1, 1.1), .5)
	await scale_tween.finished
	
	var rescale_tween = create_tween()
	rescale_tween.set_ease(Tween.EASE_IN_OUT)
	rescale_tween.set_trans(Tween.TRANS_SINE)
	rescale_tween.tween_property(trinket_menu.get_parent(), "scale", Vector2(1, 1), .1)
	await rescale_tween.finished
	
	# wait til the player has made their choice... then STRIKE
	await choice_made
	
	if choice == 'yes':
		# transition
		trinket_menu.get_parent().find_child('open button').visible = false
		trinket_menu.get_parent().find_child('keep button').visible = false
		
		# box windup
		var tween_1 = create_tween()
		tween_1.set_ease(Tween.EASE_IN_OUT)
		tween_1.set_trans(Tween.TRANS_SINE)
		tween_1.tween_property(trinket_menu.get_parent(), "scale", Vector2(0.9, 1.1), .1)
		await tween_1.finished
		
		# box opening squash
		trinket_menu.get_parent().texture = load("res://sprites/ui/open box menu.png")
		trinket_menu.get_parent().find_child('shine').texture = load("res://sprites/ui/" + new_trinket.rarity + " shine.tres")
		trinket_menu.get_parent().find_child('shine').visible = true
		trinket_menu.find_child('trinket display').texture = load("res://sprites/trinkets/" + new_trinket.name.to_lower() + ".png")
		trinket_menu.find_child('trinket display').visible = true
		var tween_2 = create_tween()
		tween_2.set_ease(Tween.EASE_IN_OUT)
		tween_2.set_trans(Tween.TRANS_SINE)
		tween_2.tween_property(trinket_menu.get_parent(), "scale", Vector2(1.1, 0.9), .1)
		await tween_2.finished
		
		# return to classic scale
		var tween_3 = create_tween()
		tween_3.set_ease(Tween.EASE_IN_OUT)
		tween_3.set_trans(Tween.TRANS_SINE)
		tween_3.tween_property(trinket_menu.get_parent(), "scale", Vector2(1, 1), .1)
		
		# see if the player deserves a new card
		if randi_range(0, 10) <= 2 or rigged:
			await delay(.2)
			await get_new_card()
		
		# wait, then move to the side
		await delay(.5)
		var tween_4 = create_tween()
		tween_4.set_ease(Tween.EASE_IN_OUT)
		tween_4.set_trans(Tween.TRANS_SINE)
		tween_4.tween_property(trinket_menu.get_parent(), "position:x", -105, 1)
		
		await tween_4.finished
		
		# if trinket doesn't have a base price, assign it one based on it's rarity
		if not 'price' in new_trinket:
			if new_trinket.rarity == 'junk':
				new_trinket.price = randf_range(0.1, 0.2)
			elif new_trinket.rarity == 'common':
				new_trinket.price = randf_range(0.4, 0.5)
			elif new_trinket.rarity == 'uncommon':
				new_trinket.price = randf_range(0.6, 0.7)
			elif new_trinket.rarity == 'rare':
				new_trinket.price = randf_range(0.8, 0.9)
		
		# customize menus
		var info_menu = trinket_menu.get_parent().find_child('info_menu')
		info_menu.find_child('name').text = new_trinket.name
		info_menu.find_child('description').text = new_trinket.description
		info_menu.find_child('price').text = 'Sell Price: $' + str("%.2f" % new_trinket.price)
		info_menu.find_child('flavor text').text = new_trinket.flavor_text
		
		var tween_5 = create_tween()
		tween_5.set_ease(Tween.EASE_IN_OUT)
		tween_5.set_trans(Tween.TRANS_SINE)
		tween_5.tween_property(info_menu, "modulate", Color(1, 1, 1, 1), 1)
		
		if trinkets.size() >= max_trinkets:
			choice = 'yes'
			while trinkets.size() > max_trinkets or not choice == 'no':
				# await choice
				await choice_made
				
				# if they choose to keep the trinket, choice == 'yes'
				# they cannot keep the trinket if they have max trinkets
				if choice == 'no':
					selling_items.append(new_trinket)
					var tween_6 = create_tween()
					tween_6.set_ease(Tween.EASE_IN_OUT)
					tween_6.set_trans(Tween.TRANS_SINE)
					tween_6.tween_property(trinket_menu.get_parent(), "global_position:x", 1230, .5)
					var tween_7 = create_tween()
					tween_7.set_ease(Tween.EASE_IN_OUT)
					tween_7.set_trans(Tween.TRANS_SINE)
					tween_7.tween_property(trinket_menu.get_parent().get_parent().find_child('background'), "modulate", Color(1, 1, 1, 0), .5)
					await tween_7.finished
					trinket_menu.get_parent().get_parent().visible = false
		else:
			# await choice
			await choice_made
			
			# if they choose to keep the trinket, choice == 'yes'
			if choice == 'yes':
				trinkets.append(new_trinket)
				render_trinkets()
			else:
				selling_items.append(new_trinket)
			
			# end menu
			var tween_6 = create_tween()
			tween_6.set_ease(Tween.EASE_IN_OUT)
			tween_6.set_trans(Tween.TRANS_SINE)
			tween_6.tween_property(trinket_menu.get_parent(), "global_position:x", 1230, .5)
			var tween_7 = create_tween()
			tween_7.set_ease(Tween.EASE_IN_OUT)
			tween_7.set_trans(Tween.TRANS_SINE)
			tween_7.tween_property(trinket_menu.get_parent().get_parent().find_child('background'), "modulate", Color(1, 1, 1, 0), .5)
			await tween_7.finished
			trinket_menu.get_parent().get_parent().visible = false
	else:
		selling_items.append(library.box)
		var tween_6 = create_tween()
		tween_6.set_ease(Tween.EASE_IN_OUT)
		tween_6.set_trans(Tween.TRANS_SINE)
		tween_6.tween_property(trinket_menu.get_parent(), "global_position:x", 1230, .5)
		var tween_7 = create_tween()
		tween_7.set_ease(Tween.EASE_IN_OUT)
		tween_7.set_trans(Tween.TRANS_SINE)
		tween_7.tween_property(trinket_menu.get_parent().get_parent().find_child('background'), "modulate", Color(1, 1, 1, 0), .5)
		await tween_7.finished
		trinket_menu.get_parent().get_parent().visible = false
	
	stop_everything = false

func _on_yes_button_down() -> void:
	choice = 'yes'
	choice_made.emit()

func _on_no_button_down() -> void:
	choice = 'no'
	choice_made.emit()

# bring up the new card menu
func get_new_card(starting_card = false):
	newcard_menu.get_parent().get_parent().visible = true
	newcard_menu.get_parent().global_position.y = 700
	
	var cards = []
	var curated_library = library.all_cards.filter(func (card): return not card in deck)
	
	if not starting_card:
		newcard_menu.find_child('title').text = 'There was a card in the box!'
	else:
		newcard_menu.find_child('title').text = 'Select new card'
		
	
	for i in newcard_menu.find_child('card_container').get_children().size():
		# get new card
		var new_card = curated_library[randi_range(0, curated_library.size() - 1)]
		cards.append(new_card)
		curated_library.remove_at(curated_library.find(new_card))
		
		# customize object
		var card_node = newcard_menu.find_child('card_container').get_children()[i]
		card_node.find_child('title').text = new_card.name
		card_node.find_child('description').text = new_card.description
		card_node.find_child('cost').text = str(new_card.cost)
		card_node.find_child('Button').disabled = true
		card_node.find_child('Button').find_child('sprite').texture = load("res://sprites/cards/" + new_card.name.to_lower() + ".png")
	
	for i in newcard_menu.find_child('buttons').get_children().size():
		newcard_menu.find_child('buttons').get_child(i).pressed.connect(card_selected.emit)
		newcard_menu.find_child('buttons').get_child(i).pressed.connect(func (): deck.append(cards[i]))
	
	newcard_menu.find_child('skip_container').get_child(0).pressed.connect(card_selected.emit)
	
	var tween_1 = create_tween()
	tween_1.set_ease(Tween.EASE_IN_OUT)
	tween_1.set_trans(Tween.TRANS_SINE)
	tween_1.tween_property(newcard_menu.get_parent(), "global_position:y", 115, .5)
	await tween_1.finished
	var tween_2 = create_tween()
	tween_2.set_ease(Tween.EASE_IN_OUT)
	tween_2.set_trans(Tween.TRANS_SINE)
	tween_2.tween_property(newcard_menu.get_parent(), "global_position:y", 125, .2)
	
	await card_selected
	
	
	for button in newcard_menu.find_child('buttons').get_children():
		for connection in button.pressed.get_connections():
			button.pressed.disconnect(connection.callable)
	
	newcard_menu.find_child('skip_container').get_child(0).pressed.disconnect(card_selected.emit)
	
	var tween_3 = create_tween()
	tween_3.set_ease(Tween.EASE_IN_OUT)
	tween_3.set_trans(Tween.TRANS_SINE)
	tween_3.tween_property(newcard_menu.get_parent(), "global_position:y", 115, .2)
	await tween_3.finished
	var tween_4 = create_tween()
	tween_4.set_ease(Tween.EASE_IN_OUT)
	tween_4.set_trans(Tween.TRANS_SINE)
	tween_4.tween_property(newcard_menu.get_parent(), "global_position:y", 700, .5)
	await tween_4.finished
	newcard_menu.get_parent().get_parent().visible = false

# delay for some amount of time
func delay(time):
	await get_tree().create_timer(time).timeout

func restart():
	# reset values
	money = 2
	hands = 4
	max_rounds = 6
	tax = 2
	rounds_done = 0
	stop_everything = false
	endless = false

	# everything that directly affects the price of the item
	base_price = 1.0
	modifier = 1
	selling = false
	
	choice = 'no'

	bond = 0
	annoyance = 0
	annoyance_mult = 1
	sway_mult = 1
	bond_mult = 1
	
	deck = []
	hand = []
	selected_cards = []
	hand_size = 8
	selected_hand_size = 5
	cards_can_be_annoying = true
	last_positive_sway = 0

	trinkets = []
	selling_items = []
	
	_ready()
