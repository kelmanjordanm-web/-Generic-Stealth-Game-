extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -600
var idle_direction = "right"
var jumping = false
var caught
@export var losing_stats = false

signal increase_counter

func _ready() -> void:
	$Sprite2D.play(idle_direction)

func _physics_process(delta: float) -> void:
	if not caught:
		if not is_on_floor():
			velocity += get_gravity() * delta
		else:
			jumping = false

		# Handle jump.
		if Input.is_action_just_pressed("up") and is_on_floor():
			velocity.y = JUMP_VELOCITY
			jumping = true

		if Input.is_action_pressed("right"):
			velocity.x = SPEED
			if jumping:
				$Sprite2D.play("jump_right")
			else:
				$Sprite2D.play("right")
			idle_direction = "right"
		elif Input.is_action_pressed("left"):
			velocity.x = -SPEED
			if jumping:
				$Sprite2D.play("jump_left")
			else:
				$Sprite2D.play("left")
			idle_direction = "left"
		else:
			velocity.x = 0
			if jumping:
				$Sprite2D.play("jump_" + idle_direction)
			else:
				$Sprite2D.play(idle_direction + "_idle")

		move_and_slide()



func _on_main_caught() -> void:
	caught = true


func _on_dodge_event_finished() -> void:
	caught = false


func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body is TileMapLayer:
		losing_stats = true


func _on_hurtbox_body_exited(body: Node2D) -> void:
	if body is TileMapLayer:
		losing_stats = false


func _on_counter_body_entered(body: Node2D) -> void:
	velocity.y = -100
	increase_counter.emit()
