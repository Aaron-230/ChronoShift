extends Area2D

const SPEED = 2000.0
const RANGE = 1000.0

var distanceTravelled = 0.0

func _physics_process(delta: float) -> void:
	position.x += delta * SPEED
	distanceTravelled += delta * SPEED
	
	if distanceTravelled >= RANGE:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	queue_free()
	
	if body.has_method("takeDamage"):
		pass
