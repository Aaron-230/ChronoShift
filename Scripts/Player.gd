extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

@export var Health: int = 100
@export var DP: int = 10
@export var SDP: int = 36

var Attack = false
var canAttack = false
var specialAttack = false
var DamageAmount = 0
var Target = null
var isAlive = true

@onready var Sprite: AnimatedSprite2D = $Sprite

func _physics_process(delta: float) -> void:
	if Health <= 0:
		isAlive = false
		Sprite.play("Death")
		await Sprite.animation_finished
		await get_tree().create_timer(2).timeout
		FluxCapacitor.resetGame()
		get_tree().call_deferred("reload_current_scene")
	
	if isAlive:
		if Attack and canAttack:
			Target.takeDamage(DP)
			canAttack = false
			await get_tree().create_timer(0.2).timeout
			canAttack = true
		
		if Input.is_action_pressed("Attack") or Input.is_action_pressed("Special Attack"):
			Attack = true
			if specialAttack:
				await get_tree().create_timer(30).timeout
				specialAttack = false
		
		if not is_on_floor():
			velocity += get_gravity() * delta

		if Input.is_action_just_pressed("Jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY

		var direction := Input.get_axis("Left", "Right")
		if direction:
			Sprite.flip_h = direction < 0
			$Hitbox/Shape.position.x = abs($Hitbox/Shape.position.x) if direction < 0 else -abs($Hitbox/Shape.position.x)
			$CollisionShape.position.x = abs($CollisionShape.position.x) if direction < 0 else -abs($CollisionShape.position.x)
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
	
	processPlayerAnimation()
	move_and_slide()

func processPlayerAnimation() -> void:
	if is_on_floor():
		if Attack:
			if Input.is_action_pressed("Attack"):
				Sprite.play("Attack")
				await Sprite.animation_finished
				Attack = false
			elif Input.is_action_pressed("Special Attack"):
				Sprite.play("Special Attack")
				await Sprite.animation_finished
		else:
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

func takeDamage(amount: int):
	if isAlive:
		Health -= clamp(amount, 0, 100)
		print(Health)
		Sprite.play("Hurt")
		await Sprite.animation_finished

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("Enemies") and body.has_method("takeDamage"):
		Target = body
		print("Attack")
		canAttack = true

func _on_hitbox_body_exited(body: Node2D) -> void:
	if body.is_in_group("Enemies") and body.has_method("takeDamage"):
		Target = null
		print("Neutral")
		canAttack = false
