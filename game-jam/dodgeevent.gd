extends Node2D

signal finished
@onready var length = $Sprite2D.get_rect().size.x * $Sprite2D.scale.x
@onready var x = 0
var event = false
var speed = 2
var score = 0


func _ready() -> void:
	hide()
	x = -length/2


func _process(delta: float) -> void:
	if event:
		play_event()

func play_event():
	x += speed
	$Bar.position = Vector2(x, -35)
	if x > length/2 or x < -length/2:
		speed = -speed
	if Input.is_action_pressed("stop"):
		speed = 0
		score = abs($Bar.position.x - $Sprite2D.position.x)
		stop_event()

func set_speed(input_speed):
	speed = input_speed

func get_score():
	return(score)

func initiate_event():
	x = -$Sprite2D.get_rect().size.x/2
	event = true
	show()

func stop_event():
	event = false
	await get_tree().create_timer(1).timeout
	finished.emit()
	hide()
