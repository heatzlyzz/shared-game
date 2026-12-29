class_name OwnerNotes
extends RefCounted
## What the owner says in the morning about something that is not where it belongs.

## Item -> room -> what is so strange about finding it there.
const ODD := {
	"fish": {"Bathroom": "Why is the fish in the bathroom? He never washed before.", "Kitchen": "The singing fish is in the kitchen. Brave of him.", "Sauna": "The fish was in the sauna. He is poached now.", "Bedroom": "I woke up next to a fish. He was singing."},
	"fishbowl": {"Kitchen": "The goldfish is in the kitchen. He has seen the frying pan.", "Bathroom": "My goldfish moved to the bathroom. He wanted a bigger pool.", "Sauna": "Goldfish in the sauna? That is called soup.", "Study": "The goldfish is in my study. He forgot what he was reading."},
	"toilet": {"Kitchen": "There is a toilet in my kitchen. I have questions.", "Bathroom": "A tiny toilet next to the big one. It has a baby now?", "DiningRoom": "Who puts a toilet in the dining room?!", "LivingRoom": "That is a nice toilet. For a living room."},
	"gnome": {"Bathroom": "The gnome was in the bathroom. He did not knock.", "Bedroom": "A gnome watched me sleep. All night.", "Kitchen": "The gnome is in the kitchen. The cookies are gone."},
	"gherkin": {"Bedroom": "I found a pickle in the bedroom. I will not ask.", "Bathroom": "My prize pickle! In the bathroom! She is a lady!", "Kitchen": "Not the kitchen! That pickle is not for eating!"},
	"teddy": {"Kitchen": "Teddy is in the kitchen. He says it was the honey.", "Bathroom": "Teddy is in the bathroom. He is a bear, he uses the woods.", "Study": "Teddy sits in my study. He does better work than me."},
	"duck": {"Bathroom": "The duck found the bathtub. Honestly, good for him.", "Kitchen": "A duck in the kitchen. With an orange. I do not like it."},
	"goose": {"Bedroom": "The goose lamp stood by my bed. She was on.", "Kitchen": "The goose is in the kitchen. She is mad, and so am I."},
	"phone": {"Bathroom": "Who made a call from my bathroom?", "Bedroom": "The telephone is in the bedroom. It rang at four."},
	"snowglobe": {"Sauna": "The snow globe was in the sauna. Now it is a rain globe.", "Kitchen": "Snow in the kitchen. The forecast said soup."},
	"plant": {"Bedroom": "I hugged the cactus in my sleep. Thank you for that.", "Bathroom": "The cactus sits by the toilet paper. Think about that."},
	"flamingo": {"Bathroom": "The flamingo stands in the bathroom. On one leg, of course.", "Bedroom": "A flamingo in my bedroom. My hat is pink now."},
	"gumball": {"Bedroom": "Gumballs in the bedroom. One is in my beard.", "Study": "The gumball machine is in my study. Work is better now."},
	"cuckoo": {"Bedroom": "The cuckoo clock hung over my bed. Cuckoo. CUCKOO."},
	"radio": {"Bathroom": "The radio is in the bathroom. It only plays splash hits."},
	"trophy": {"Bathroom": "My trophy stood in the bathroom. First place in what?"},
	"globe": {"Bathroom": "The whole world is in my bathroom.", "Kitchen": "The globe is in the kitchen. Do not put it in the soup."},
	"clock": {"Kitchen": "The mantel clock is in the kitchen. Time for lunch, I guess."},
	"vase": {"Kitchen": "The vase is in the kitchen. Near the hard floor. Why?"},
	"lamp": {"Bathroom": "The lamp is in the bathroom. A bright idea. Not a good one."},
}
## When it is in the right room, but in the wrong place. {it} is the thing.
const NEARLY := ["Right room, wrong place. The {it} wandered off a little.", "The {it} moved. I count my steps, you know.", "Who took the {it} for a walk around the {room}?", "So close! The {it} goes over THERE."]
const ELSEWHERE := ["Why is the {it} in the {room}?", "The {it} walked to the {room}? On what legs?", "One {it}, in the {room}. Nobody will notice. I noticed.", "Did the {it} want to see the {room}?", "In the {room}! Who keeps a {it} in the {room}?!"]
const GARDEN := ["The {it} is out in the garden. It needed some air?", "I found the {it} in the garden. The snails love it."]
const TRUCK := ["The {it} is gone. And I heard a truck.", "Who steals a {it}? Who steals it TWICE?"]
const HANDS := ["The {it} was in a burglar's hands. At least somebody loves it.", "He still had my {it}! In his hands!"]
const FURNITURE := ["And who knocked over my %s?!", "Also: my %s is lying down. It never does that."]


## "place" is a room of the house plan, "garden", "truck" or "hands". The same number gives the same words.
static func about(kind: String, place: String, home: String, number: int) -> String:
	var lines: Array = ELSEWHERE
	if place in ["garden", "truck", "hands"]:
		lines = {"garden": GARDEN, "truck": TRUCK, "hands": HANDS}[place]
	elif place == home:
		lines = NEARLY
	elif ODD.get(kind, {}).has(place):
		return ODD[kind][place]
	return String(lines[posmod(number, lines.size())]).format({"it": ItemKinds.ALL[kind]["name"], "room": place.capitalize().to_lower()})


static func about_furniture(what: String, number: int) -> String:
	return FURNITURE[posmod(number, FURNITURE.size())] % what
