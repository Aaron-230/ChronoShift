extends CanvasLayer

@onready var Scroll: ScrollContainer = $Screen/Scroll
@onready var Options: Array[Button] = [$Screen/Scroll/Options/Past, $Screen/Scroll/Options/Present, $Screen/Scroll/Options/Future]

var currentButton: int = 0
var animationDuration: float = 0.25
var activeTween: Tween
var Called: bool = false

func _ready() -> void:
	self.hide()
	
	await get_tree().process_frame
	for Buttons in Options:
		Buttons.pivot_offset = Buttons.size / 2.0

func _process(_delta: float) -> void:
	if Called:
		await get_tree().create_timer(30).timeout
		Called = false

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("Watch") and not Called:
		get_tree().paused = true
		self.show()
		Called = true
	
	if Scroll.focus_entered:
		if event.is_action_pressed("scrollUp"):
			stepDial(-1)
		if event.is_action_pressed("scrollDown"):
			stepDial(+1)

func stepDial(direction: int) -> void:
	var nextButton = clamp(currentButton + direction, 0, Options.size() - 1)
	if nextButton == currentButton:
		return
	
	currentButton = nextButton
	updateDial(true)

func updateDial(Animate: bool) -> void:
	var selectedButton = Options[currentButton]
	var targetScroll = selectedButton.position.y + (selectedButton.size.y/2.0) - (Scroll.size.y/2.0)
	
	if activeTween:
		activeTween.kill()
	
	if not Animate:
		Scroll.scroll_vertical = int(targetScroll)
		for i in range(Options.size()):
			var isSelected = (i == currentButton)
			Options[i].modulate.a = 1.0 if isSelected else 0.35
			Options[i].scale = Vector2.ONE if isSelected else Vector2(0.85, 0.85)
		return
	
	activeTween = create_tween().set_parallel(true)
	activeTween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	activeTween.tween_property(Scroll, "scroll_vertical", int(targetScroll), animationDuration)
	
	for i in range(Options.size()):
		var Buttons = Options[i]
		var isSelected = (i == currentButton)
		var targetAlpha = 1.0 if isSelected else 0.35
		var targetScale = Vector2.ONE if isSelected else Vector2(0.85, 0.85)
		
		activeTween.tween_property(Buttons, "modulate:a", targetAlpha, animationDuration)
		activeTween.tween_property(Buttons, "scale", targetScale, animationDuration)

func _on_resume_pressed():
	self.hide()
	get_tree().paused = false
	Called = false

func _on_past_pressed() -> void:
	FluxCapacitor.changeTime("Past")
	self.hide()
	get_tree().paused = false

func _on_present_pressed() -> void:
	FluxCapacitor.changeTime("Present")
	self.hide()
	get_tree().paused = false

func _on_future_pressed() -> void:
	FluxCapacitor.changeTime("Future")
	self.hide()
	get_tree().paused = false
