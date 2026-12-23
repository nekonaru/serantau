# Dev-only: rasterizes the branding SVG into the PNG the menu loads.
# Run with: godot --headless --path . --script res://tools/render_logo.gd
extends SceneTree


func _initialize() -> void:
	var svg_path: String = "res://assets/branding/serantau-logo-game.svg"
	var png_path: String = "res://assets/branding/serantau-logo.png"
	var svg_bytes: PackedByteArray = FileAccess.get_file_as_bytes(svg_path)
	if svg_bytes.is_empty():
		push_error("render_logo: could not read " + svg_path)
		quit(1)
		return
	var image := Image.new()
	var err: Error = image.load_svg_from_buffer(svg_bytes, 1.0)
	if err != OK:
		push_error("render_logo: svg load failed with " + str(err))
		quit(1)
		return
	err = image.save_png(png_path)
	if err != OK:
		push_error("render_logo: png save failed with " + str(err))
		quit(1)
		return
	print("render_logo: wrote ", png_path, " ", image.get_width(), "x", image.get_height())
	quit(0)
