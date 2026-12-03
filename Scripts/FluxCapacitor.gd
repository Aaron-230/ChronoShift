extends Node

var currentTime: String

func _ready() -> void:
	currentTime = "Present"

func changeTime(wantedTime: String):
	if wantedTime == "Past":
		currentTime = wantedTime
	elif wantedTime == "Present":
		currentTime = wantedTime
	elif wantedTime == "Future":
		currentTime = wantedTime
	else:
		print("Please check the argument!!!")

func resetGame():
	currentTime = "Present"
