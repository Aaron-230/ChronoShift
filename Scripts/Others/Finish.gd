extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		$"../End".show()
		get_tree().paused = true
