extends Node
func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	img.save_png("/workspace/mall_empire_proto.png")
	print("SCREENSHOT_SAVED")
	get_tree().quit()
