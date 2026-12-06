extends SceneTree
## Export the project icon SVG into Android launcher PNG sizes.
## Run: godot --headless --path . --script res://tools/make_icons.gd

func _init() -> void:
	var tex = load("res://assets/images/icon.svg")
	if tex == null:
		print("make_icons: could not load icon.svg")
		quit(1)
		return
	var img: Image = tex.get_image()
	if img == null:
		print("make_icons: texture has no image")
		quit(1)
		return
	_save(img, 192, "res://assets/images/icon_192.png")
	_save(img, 432, "res://assets/images/icon_432.png")
	_save(img, 512, "res://assets/images/icon_512.png")
	quit(0)

func _save(src: Image, size: int, path: String) -> void:
	var copy := src.duplicate()
	if copy.get_width() != size:
		copy.resize(size, size, Image.INTERPOLATE_BILINEAR)
	var err: int = copy.save_png(path)
	if err == OK:
		print("saved ", path)
	else:
		print("failed ", path, " err=", err)
