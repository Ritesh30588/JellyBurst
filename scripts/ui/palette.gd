class_name Palette
extends RefCounted
## Central colour palette for the SugarSprout world.

const CANDY: Array[Color] = [
	Color("ff5a6e"), # 0 strawberry
	Color("ffa23a"), # 1 orange
	Color("ffd93d"), # 2 lemon
	Color("5ed67a"), # 3 lime
	Color("4d9bff"), # 4 blueberry
	Color("b57bff")  # 5 grape
]

const CANDY_DARK: Array[Color] = [
	Color("c33a4d"), Color("c9741c"), Color("c9a51c"),
	Color("3a9c53"), Color("2f6fc4"), Color("8752c9")
]

const BG_TOP := Color("3a1b4d")
const BG_BOTTOM := Color("120a1f")
const ACCENT := Color("ff4f8b")
const GOLD := Color("ffd24a")
const GREEN := Color("3fd06a")
const PANEL := Color("251433")
const PANEL_LIGHT := Color("332046")
const TEXT := Color("fff4fb")
const MUTED := Color("b9a7c9")
const DANGER := Color("ff5a6e")

const REGION_BG: Array = [
	[Color("2f7d4f"), Color("173a2a")], # Candy Forest
	[Color("5a3520"), Color("24120c")], # Chocolate Mountains
	[Color("4a3a9e"), Color("1d1742")], # Rainbow Valley
	[Color("3f7fa8"), Color("132b3d")], # Frozen Candy Kingdom
	[Color("7a3a8f"), Color("2a1033")]  # Magical Dessert Castle
]

static func candy(i: int) -> Color:
	if i < 0 or i >= CANDY.size():
		return Color.WHITE
	return CANDY[i]

static func candy_dark(i: int) -> Color:
	if i < 0 or i >= CANDY_DARK.size():
		return Color.WHITE
	return CANDY_DARK[i]

static func region_colors(region: int) -> Array:
	return REGION_BG[clampi(region, 0, REGION_BG.size() - 1)]
