class_name StoryLines
extends RefCounted

const ENTRIES := {
	"act1_mouth": {
		"speaker": "STONE",
		"lines": [
			"Nine marks were cut into the lintel. Eight are worn smooth.",
			"The ninth is still pale with dust.",
		],
	},
	"act1_first_light": {
		"speaker": "LAMP",
		"lines": [
			"The wick takes quickly.",
			"Where the warm rim falls, the stone begins to breathe green.",
		],
	},
	"act1_oskar": {
		"speaker": "IRON LAMP",
		"lines": [
			"OSKAR.",
			"The name is scratched beneath the oil dish. Not above it.",
		],
	},
	"act1_stone_vision": {
		"speaker": "",
		"lines": [
			"You know this rock.",
			"It is lighter here than the mouth was. Still warm on the cut face.",
		],
	},
	"act1_pruner": {
		"speaker": "",
		"lines": [
			"Something drags iron across the wet wall.",
			"The green strips away cleanly beneath it.",
		],
	},
	"act2_doorway": {
		"speaker": "",
		"lines": [
			"The rock stops pretending to be rock.",
			"Three steps down, the edges turn straight.",
		],
	},
	"act2_dead_knight": {
		"speaker": "",
		"lines": [
			"Still standing.",
			"The moss has grown straight through the visor and kept the helmet level.",
		],
	},
	"act2_reads_you": {
		"speaker": "",
		"lines": [
			"The slime does not swing at you.",
			"It only trims the margin where your hand rests.",
		],
	},
	"act2_missing_ninth": {
		"speaker": "SHELF",
		"lines": [
			"Eight slots hold ash and dried stem.",
			"The ninth is swept clean.",
		],
	},
	"act2_choir": {
		"speaker": "",
		"lines": [
			"Three bells. Three walls.",
			"The room remembers which note came first.",
		],
	},
	"act3_first_room": {
		"speaker": "",
		"lines": [
			"The floor breathes once every four seconds.",
			"The ceiling answers a beat late.",
		],
	},
	"act3_library_of_you": {
		"speaker": "",
		"lines": [
			"Every tile you cut is missing a name.",
			"Every tile you left alone remembers how heavy you were.",
		],
	},
	"act3_warden": {
		"speaker": "",
		"lines": [
			"The first one never left.",
			"It only spread until the dark fit around it.",
		],
	},
	"secret_margin": {
		"speaker": "",
		"lines": [
			"You were not supposed to fold this page back.",
		],
	},
	"secret_blank": {
		"speaker": "",
		"lines": [
			"Nothing grows here.",
			"Even the lamp stops asking for oil.",
		],
	},
}
const ROOM_ECHOES := {
	"act1_r01": {
		"speaker": "STONE",
		"lines": [
			"At the mouth there is a stone with every name from the village.",
			"Eight wardens went down before you. None came back up to scratch the ninth.",
		],
	},
	"act1_r02": {
		"speaker": "LAMP",
		"lines": [
			"Keep the oil warm. Cut the moss if the flame runs thin.",
			"Try not to look at what falls off the blade.",
		],
	},
	"act1_r06": {
		"speaker": "IRON LAMP",
		"lines": [
			"OSKAR.",
			"It is bolted too low to be a sign. It is the height of a headstone.",
		],
	},
	"act1_r11": {
		"speaker": "",
		"lines": [
			"The air here smells like wet linen and old ink.",
			"Something sharp is listening at the bottom of the stair.",
		],
	},
	"act1_r12": {
		"speaker": "",
		"lines": [
			"It does not want your blood.",
			"It wants the green beneath your boots.",
		],
	},

	"act2_r01": {
		"speaker": "",
		"lines": [
			"The cave stops pretending to be stone.",
			"The walls are squared off like rows of a library left to rot.",
		],
	},
	"act2_r04": {
		"speaker": "",
		"cut_threshold": 12,
		"lines": [
			"A knight stands inside the moss. Still upright.",
			"The green holds the armor together. You climb carefully.",
		],
		"high_cut_lines": [
			"A knight stands inside the moss. Still upright.",
			"You have already erased lighter people than this one.",
		],
	},
	"act2_r11": {
		"speaker": "",
		"cut_threshold": 15,
		"lines": [
			"The slimes do not hunt you. They only trim what grows too wide.",
			"The cave is keeping you tidy.",
		],
		"high_cut_lines": [
			"You did the slimes' work for them.",
			"The shelves are quieter where your blade has been.",
		],
	},
	"act2_r13": {
		"speaker": "SHELF",
		"lines": [
			"Eight slots hold ash and dried stem.",
			"The ninth is already swept clean.",
		],
	},
	"act2_r16": {
		"speaker": "",
		"lines": [
			"Three bells. Three walls.",
			"Listen first. The room always remembers the order.",
		],
	},

	"act3_r01": {
		"speaker": "",
		"lines": [
			"The ceiling moves when you breathe.",
			"You are no longer inside a cave. You are inside a sentence.",
		],
	},
	"act3_r05": {
		"speaker": "",
		"cut_threshold": 20,
		"lines": [
			"Every wall you lit still remembers your hand.",
			"The dark is heavy, but it is full of names.",
		],
		"high_cut_lines": [
			"The stone here is smooth where it should be green.",
			"Whatever lived on these walls left no mark behind.",
		],
	},
	"act3_r09": {
		"speaker": "LAST LAMP",
		"lines": [
			"No name is scratched on this one.",
			"Only the rim where your fingers fit.",
		],
	},
	"act3_r10": {
		"speaker": "",
		"lines": [
			"The first warden never left.",
			"It only waited long enough to become the room.",
		],
	},
	"act3_r11": {
		"speaker": "STONE",
		"lines": [
			"You are back at the mouth.",
			"Look at the lintel.",
		],
	},

	"secret_01": {
		"speaker": "",
		"lines": [
			"You found the folded corner of the page.",
		],
	},
	"secret_06": {
		"speaker": "",
		"lines": [
			"This page has nothing cut into it.",
			"Not even a mistake.",
		],
	},
}
