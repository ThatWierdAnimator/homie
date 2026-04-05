extends Node

@export var game_manager: Node
var card: Dictionary

var all_cards = [
	{
		'name': 'Beg',
		'description': 'Sway price by 5%',
		'effect': func (): game_manager.increase_modifier(0.05, true),
		'cost': 3,
		'tags': ['sway price']
	},
	{
		'name': 'Bond',
		'description': 'Increase bond by 10',
		'effect': func (): game_manager.increase_bond(10),
		'cost': 3,
		'tags': ['bond increase']
	},
	{
		'name': 'Goochy goochy goo!',
		'description': 'Increase bond by 8 and sway price by 3%',
		'effect': func (): game_manager.increase_bond(8); game_manager.increase_modifier(0.03, true),
		'cost': 5,
		'tags': ['bond increase', 'sway price']
	},
	#{
		#'name': 'Shock',
		#'description': 'Sway price by 10%, but decrease bond by 5',
		#'effect': func (): game_manager.increase_modifier(0.1, true); game_manager.decrease_bond(5),
		#'cost': 3,
		#'tags': ['bond decrease', 'sway price']
	#},
	{
		'name': 'Chill out bro',
		'description': 'Decrease annoyance by 5',
		'effect': func (): game_manager.decrease_annoyance(5),
		'cost': 0,
		'tags': ['annoyance decrease']
	},
	{
		'name': 'Confidence',
		'description': 'Multiply price sways by 1.5 this turn',
		'effect': func (): game_manager.sway_mult += 0.5,
		'cost': 5,
		'tags': []
	},
	#{
		#'name': 'Flatter',
		#'description': 'Decrease annoyance applied by 20%',
		#'effect': func (): game_manager.annoyance_mult -= 0.2,
		#'cost': 3,
		#'tags': []
	#},
	{
		'name': 'Dap up',
		'description': 'If bond is over 50, sway price by 15%, otherwise sway price by 2%',
		'effect': func (): if game_manager.bond >= 50: game_manager.increase_modifier(0.15, true) else: game_manager.increase_modifier(0.02, true),
		'cost': 5,
		'tags': ['sway price']
	},
	{
		'name': 'Ragebait',
		'description': 'Sway price by 15%, but decrease bond by 5',
		'effect': func (): game_manager.increase_modifier(0.15, true); game_manager.decrease_bond(5),
		'cost': 5,
		'tags': ['sway price', 'bond decrease']
	},
	#{
		#'name': 'Last resort',
		#'description': 'Sway price by 15% if there are 3 or less cards in your hand',
		#'effect': func (): if game_manager.hand.size() <= 3: game_manager.increase_modifier(0.15, true),
		#'cost': 3,
		#'tags': ['sway price']
	#},
	{
		'name': 'Release the alpha',
		'description': 'Sway price by 15%',
		'effect': func (): game_manager.increase_modifier(0.15, true),
		'cost': 12,
		'tags': ['sway price']
	},
	{
		'name': 'Stay Positive',
		'description': 'Sway price by 3%, decrease annoyance by 3',
		'effect': func (): game_manager.increase_modifier(0.03, true); game_manager.decrease_annoyance(3),
		'cost': 0,
		'tags': ['sway price', 'annoyance decrease']
	},
	{
		'name': 'Casual Conversation',
		'description': 'Sway price by 2% for every 10 points that annoyance is below 100',
		'effect': func (): game_manager.increase_modifier(float(floor((100 - game_manager.annoyance) / 10)) * 2 / 100, true),
		'cost': 5,
		'tags': ['sway price']
	},
	#{
		#'name': 'Guided Meditation',
		#'description': 'Decrease annoyance by 12 if this is the only card played this turn',
		#'effect': func (): if game_manager.selected_cards.size() == 1: game_manager.decrease_annoyance(12),
		#'cost': 0,
		#'tags': ['annoyance decrease']
	#},
	#{
		#'name': 'Well that worked',
		#'description': 'Copy the price sway of the last positively swaying card this turn, unless the card is another well that worked',
		#'effect': func (): game_manager.increase_modifier(game_manager.last_positive_sway, true, true),
		#'cost': 3,
		#'tags': ['sway price']
	#},
	{
		'name': 'Evil Conversation',
		'description': 'Sway price by 2% for every 10 points that annoyance is above 0',
		'effect': func (): game_manager.increase_modifier((10 - float(floor((100 - game_manager.annoyance)) / 10)) * 2 / 100, true),
		'cost': 3,
		'tags': ['sway price']
	}
]

var all_trinkets = [
	{
		'name': 'Certification',
		'description': 'Sways price by 5% at the end of each turn',
		'flavor_text': "Heh... we're in the big leagues now",
		'trigger': 'end',
		'effect': func (): game_manager.increase_modifier(0.05),
		'rarity': 'common'
	},
	{
		'name': 'Hourglass',
		'description': 'Retrigger every card, but cards get 1.2 times more annoying per card triggered',
		'flavor_text': 'Ugh. I HATE paradoxes',
		'trigger': 'card',
		'effect': func (): game_manager.handle_card(card); if game_manager.annoyance_mult > 0: game_manager.annoyance_mult += 0.2,
		'rarity': 'rare'
	},
	{
		'name': 'Folded Napkin',
		'description': 'Retrigger every card that does not directly sway price',
		'flavor_text': 'Proffesionals have standards: Be polite, be efficient, and uh... be really polite',
		'trigger': 'card',
		'condition': func (): return !card.tags.has('sway price'),
		'effect': func (): game_manager.handle_card(card),
		'rarity': 'rare'
	},
	{
		'name': 'Crown',
		'description': 'If price has increased by over 100% or decreased by 25%, sway price by 20%',
		'flavor_text': "Let me tell you something about trinkets... they're BOUJEE",
		'trigger': 'end',
		'condition': func (): return game_manager.modifier >= 2,
		'effect': func (): game_manager.increase_modifier(.20),
		'rarity': 'uncommon'
	},
	{
		'name': 'Happy Boi',
		'description': 'Increase bond by 2 for every card triggered',
		'flavor_text': 'william',
		'trigger': 'trigger',
		'effect': func (): game_manager.increase_bond(2),
		'rarity': 'uncommon'
	},
	{
		'name': 'Fragrance Diffuser',
		'description': 'Decrease annoyance by 3 after each turn',
		'flavor_text': "I'm breathing in... the chemicals... MMMMM- AAHHHH",
		'trigger': 'end',
		'effect': func (): game_manager.annoyance -= 3,
		'rarity': 'common'
	},
	{
		'name': 'Hanging Chad',
		'description': 'Retrigger the first played card twice',
		'flavor_text': 'When does a refrence start being plagarism?',
		'trigger': 'card',
		'condition': func (): return game_manager.first_card,
		'effect': func (): await game_manager.handle_card(card); game_manager.handle_card(card),
		'rarity': 'uncommon'
	},
	{
		'name': 'Megaphone',
		'description': 'Double the sway of the first positively swaying card',
		'flavor_text': 'AAA! Did I jumpscare you? Yeah I bet I did',
		'trigger': 'trigger',
		'condition': func (): return card.tags.has('sway price') and game_manager.megaphone_card == {},
		'effect': func (): game_manager.sway_mult += 1; game_manager.megaphone_card = card,
		'rarity': 'common'
	},
	{
		'name': 'Mirrored Family Guy Clip',
		'description': 'Copy the trinket to the right',
		'flavor_text': "heheh copy right",
		'trigger': 'copy_right',
		'effect': func (): pass,
		'rarity': 'rare',
		'copy_right': true
	},
	{
		'name': "Driller's Glasses",
		'description': 'Multiply any bond increase by 1.5',
		'flavor_text': 'Who the hell do you think I am??',
		'trigger': 'start',
		'effect': func (): game_manager.bond_mult += 0.5,
		'rarity': 'rare'
	},
	#{
		#'name': 'Glove Hat',
		#'description': 'Increase hand size by 3',
		#'flavor_text': 'I *thblt* uhhh *thbbblt* umm *thblt* I dunno... *sad thbblt*',
		#'trigger': 'on_buy',
		#'effect': func (): game_manager.hand_size += 3,
		#'sell_effect': func (): game_manager.hand_size -= 3,
		#'rarity': 'uncommon'
	#},
	{
		'name': 'Picture Perfect',
		'description': 'Sway price by 10% if trinkets are in alphabetical order',
		'flavor_text': "There's a place for everything, and everything in it's place",
		'trigger': 'end',
		'condition': func (): var temp = game_manager.trinkets.duplicate(); temp.sort_custom(func(a,b): return a.name < b.name); return temp == game_manager.trinkets,
		'effect': func (): game_manager.increase_modifier(.1),
		'rarity': 'common'
	},
	{
		'name': 'Twinkly Belt',
		'description': "Sway price by 3% per card triggered this turn",
		'flavor_text': "You can never have too much sparkle!",
		'trigger': 'trigger',
		'effect': func (): game_manager.increase_modifier(0.03),
		'rarity': 'uncommon'
	},
	{
		'name': 'Cans',
		'description': 'Useless',
		'flavor_text': 'Useless',
		'trigger': 'none',
		'effect': func (): pass,
		'rarity': 'junk'
	},
	{
		'name': 'Nickle',
		'description': 'Adds 5 cents to the base price when selling an item',
		'flavor_text': 'Who in their right mind is gonna buy this',
		'trigger': 'deal',
		'effect': func (): if game_manager.selling: game_manager.base_price += 0.05,
		'rarity': 'junk',
		'price': 0.05
	}
]

var empty = {
	'name': 'EMPTY'
}

var box = {
	'name': 'Box',
	'description': 'May contain a usefull trinket',
	'flavor_text': 'Right now, the trinket is both dead and alive at the same time',
	'trigger': 'none',
	'effect': func (): pass,
	'rarity': 'box',
	'price': 1.0
}

var jippy = [
	{
		'name': 'The World Will Pass You By',
		'start': 41.5,
		'loop_end_point': 144.96,
		'loop_start_point': 103.43,
		'start_vol': 0.1,
		'fade_time': 2,
		'walk_time': 43.8,
		'steps': 6,
		'place_time': 44.25,
		'vol_multiplier': 1
	},
	{
		'name': 'CHAIN REACTION',
		'start': 0,
		'loop_end_point': 132.85,
		'loop_start_point': 34.87,
		'start_vol': 1,
		'fade_time': 0,
		'walk_time': 2.05,
		'steps': 7,
		'place_time': 2.7,
		'vol_multiplier': 2
	},
	{
		'name': 'Woodland Creatures',
		'start': .74,
		'loop_end_point': 156.98,
		'loop_start_point': 2.82,
		'start_vol': 0.1,
		'fade_time': 2,
		'walk_time': 2.4,
		'steps': 6,
		'place_time': 2.85,
		'vol_multiplier': 2
	}
]
