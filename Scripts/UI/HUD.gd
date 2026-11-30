extends CanvasLayer

func _process(_delta: float) -> void:
	changeOverlay(FluxCapacitor.currentTime)

func changeOverlay(type: String):
	if type == "Past":
		var Grayscale = ShaderMaterial.new()
		Grayscale.shader = load("res://Assets/Shaders/Grayscale.gdshader")
		$Overlay.material = Grayscale
	elif type == "Present":
		$Overlay.material = null
	elif type == "Future":
		var CRT = ShaderMaterial.new()
		CRT.shader = load("res://Assets/Shaders/CRT.gdshader")
		$Overlay.material = CRT
	else:
		print("Please check the argument!!!")
