extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -200.0

var Health: int = 50
var DP: int = 10
var SDP: int = 36

var Attack = false
var canAttack = false
var specialAttack = false
var DamageAmount = 0
var Target = null
var isAlive = true
var Move = false

@onready var Sprite: AnimatedSprite2D = $Sprite

func _process(_delta: float) -> void:
	if FluxCapacitor.currentTime == "Past":
		Move = true
		self.show()
		$CollisionShape.disabled = false
		$Detection/Area.disabled = false
	else:
		Move = false
		self.hide()
		$CollisionShape.disabled = true
		$Detection/Area.disabled = true

func _physics_process(delta: float) -> void:
	if isAlive and Move:
		if not is_on_floor():
			velocity += get_gravity() * delta
		
		if Attack and canAttack:
			Sprite.play("Attack")
			await Sprite.animation_finished
			Target.takeDamage(DP)
			canAttack = false
		
		if Target:
			var direction = (Target.global_position - global_position).normalized()
			if direction:
				velocity.x = direction.x * SPEED
				Sprite.flip_h = direction.x < 0
				$Hitbox/Area.position.x = - abs($Hitbox/Area.position.x) if direction.x < 0 else abs($Hitbox/Area.position.x)
			else:
				velocity.x = move_toward(velocity.x, 0, SPEED)
		
		if is_on_floor():
			if velocity.x == 0:
				Sprite.play("Idle")
			else:
				Sprite.play("Run")
		else:
			if velocity.x == 0:
				Sprite.animation = "Jump"
				Sprite.frame = 1
			else:
				Sprite.play("Jump")
	
	if Health <= 0 and isAlive:
		isAlive = false
		Sprite.play("Death")
		await Sprite.animation_finished
		await get_tree().create_timer(1).timeout
		queue_free()
	
	move_and_slide()

func takeDamage(amount: int):
	if isAlive:
		Health -= clamp(amount, 0, 100)
		Sprite.play("Hit")
		await Sprite.animation_finished

func _on_detection_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		Target = body

func _on_detection_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		Target = null

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		Attack = true
		canAttack = true

func _on_hitbox_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		Attack = false
