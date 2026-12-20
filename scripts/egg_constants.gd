class_name EggConstants

# Index 0..9 = crack stages (10 frames)
# Index 10..14 = opening animation (5 frames)
const CRACK_FRAME_COUNT: int = 10
const OPEN_START_FRAME: int = 10
const LAST_FRAME_INDEX: int = 14

# Edit required_clicks, name, and reward for each of your 20 eggs here.
# "anim" must match the animation name in your AnimatedSprite2D SpriteFrames.
const EGGS: Array[Dictionary] = [
	{"anim": "egg_1",  "name": "Egg 1",  "clicks": 10,   "reward": 5},
	{"anim": "egg_2",  "name": "Egg 2",  "clicks": 20,   "reward": 10},
	{"anim": "egg_3",  "name": "Egg 3",  "clicks": 35,   "reward": 18},
	{"anim": "egg_4",  "name": "Egg 4",  "clicks": 55,   "reward": 28},
	{"anim": "egg_5",  "name": "Egg 5",  "clicks": 80,   "reward": 40},
	{"anim": "egg_6",  "name": "Egg 6",  "clicks": 110,  "reward": 55},
	{"anim": "egg_7",  "name": "Egg 7",  "clicks": 150,  "reward": 75},
	{"anim": "egg_8",  "name": "Egg 8",  "clicks": 200,  "reward": 100},
	{"anim": "egg_9",  "name": "Egg 9",  "clicks": 260,  "reward": 130},
	{"anim": "egg_10", "name": "Egg 10", "clicks": 330,  "reward": 165},
	{"anim": "egg_11", "name": "Egg 11", "clicks": 420,  "reward": 210},
	{"anim": "egg_12", "name": "Egg 12", "clicks": 520,  "reward": 260},
	{"anim": "egg_13", "name": "Egg 13", "clicks": 650,  "reward": 325},
	{"anim": "egg_14", "name": "Egg 14", "clicks": 800,  "reward": 400},
	{"anim": "egg_15", "name": "Egg 15", "clicks": 1000, "reward": 500},
	{"anim": "egg_16", "name": "Egg 16", "clicks": 1250, "reward": 625},
	{"anim": "egg_17", "name": "Egg 17", "clicks": 1550, "reward": 775},
	{"anim": "egg_18", "name": "Egg 18", "clicks": 1900, "reward": 950},
	{"anim": "egg_19", "name": "Egg 19", "clicks": 2300, "reward": 1150},
	{"anim": "egg_20", "name": "Egg 20", "clicks": 2800, "reward": 1400},
]
