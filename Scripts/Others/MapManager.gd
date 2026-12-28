extends Node2D

@onready var Past: TileMapLayer = $Past
@onready var Future: TileMapLayer = $Future

func _process(_delta: float) -> void:
	changeLevel(FluxCapacitor.currentTime)

func changeLevel(type: String):
	if type == "Past":
		Past.show()
		Past.collision_enabled = true
		Future.hide()
		Future.collision_enabled = false
	elif type == "Present":
		Past.hide()
		Past.collision_enabled = false
		Future.hide()
		Future.collision_enabled = false
	elif type == "Future":
		Past.hide()
		Past.collision_enabled = false
		Future.show()
		Future.collision_enabled = true
	else:
		print("Please check the argument!!!")
