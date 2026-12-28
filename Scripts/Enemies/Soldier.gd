extends CharacterBody2D

@export var WALK_SPEED = 300.0
@export var RUN_SPEED = 300.0
@export var JUMP_VELOCITY = -400.0
@export var BULLET_TIMER = 0.1

var Target = null
var SPEED = 0.0
var Attack = false

@onready var Sprite: AnimatedSprite2D = $Sprite

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if Target != null:
		SPEED = WALK_SPEED
		var direction = (Target.global_position - global_position).normalized()
		
		if Attack:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			
			if direction:
				Sprite.flip_h = direction.x < 0
				$CollisionShape.position.x = - abs($CollisionShape.position.x) if direction.x < 0 else abs($CollisionShape.position.x)
				$"Bullet Spawner".position.x = - abs($"Bullet Spawner".position.x) if direction.x < 0 else  abs($"Bullet Spawner".position.x)
				$"Bullet Spawner".transform.x = - abs($"Bullet Spawner".transform.x) if direction.x < 0 else abs($"Bullet Spawner".transform.x)
			
			if Sprite.frame == 2:
				Shoot()
				await get_tree().create_timer(BULLET_TIMER).timeout
		elif direction:
			Sprite.flip_h = direction.x < 0
			$CollisionShape.position.x = - abs($CollisionShape.position.x) if direction.x < 0 else abs($CollisionShape.position.x)
			$"Bullet Spawner".position.x = - abs($"Bullet Spawner".position.x) if direction.x < 0 else  abs($"Bullet Spawner".position.x)
			$"Bullet Spawner".transform.x = - abs($"Bullet Spawner".transform.x) if direction.x < 0 else abs($"Bullet Spawner".transform.x)
			velocity.x = direction.x * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
	
	if Attack:
		Sprite.play("Attack")
	else:
		if velocity.y == 0:
			if velocity.x > 0:
				if SPEED == WALK_SPEED:
					Sprite.play("Walk")
				elif SPEED == RUN_SPEED:
					Sprite.play("Run")
			else:
				Sprite.play("Idle")

	move_and_slide()

func Shoot():
	const Bullet = preload("res://Scenes/Other/Bullet.tscn")
	var newBullet = Bullet.instantiate()
	$"Bullet Spawner".add_child(newBullet)

func _on_detection_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		Target = body

func _on_detection_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		Target = null

func _on_zone_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		Attack = true

func _on_zone_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		Attack = false
