extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

@export var Health: int = 100
@export var DP: int = 10
@export var SDP: int = 36

var Attack = false

@onready var Sprite: AnimatedSprite2D = $Sprite

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	var direction := Input.get_axis("Left", "Right")
	if direction:
		Sprite.flip_h = direction < 0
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
