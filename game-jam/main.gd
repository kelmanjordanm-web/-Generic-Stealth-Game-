extends Node2D


signal caught
signal freed
signal die
@export var enemies: PackedScene
var player_stats = {"smell":1, "sight":1, "sound":1}
var player_items = {}
var enemy_value = -1
var enemy_stats = [
	{"sight":1, "smell":0, "sound":0, "difficulty":0.2},
	{"sight":0, "smell":1, "sound":0, "difficulty":0.1},
	{"sight":1, "smell":0, "sound":1, "difficulty":0.5},
	{"sight":1, "smell":1, "sound":0, "difficulty":0.4},
	{"sight":1, "smell":0, "sound":1, "difficulty":0.5},
	{"sight":1, "smell":1, "sound":0, "difficulty":0.6},
	{"sight":0, "smell":1, "sound":1, "difficulty":0.6},
	{"sight":1, "smell":0, "sound":0, "difficulty":0.9},
	{"sight":1, "smell":1, "sound":1, "difficulty":0.5},
	{"sight":1, "smell":1, "sound":1, "difficulty":0.8},
	{"sight":1, "smell":0, "sound":1, "difficulty":1},
]
var enemy: Node
var section = 1
var current_enemy_stats = enemy_stats[enemy_value+1]
var caught_for_room = false

func update_variables():
	if $Player.position.x > get_viewport_rect().size.x*0 && $Player.position.x < get_viewport_rect().size.x*1/3:
		section = 1
	elif $Player.position.x > get_viewport_rect().size.x*1.5/3 && $Player.position.x < get_viewport_rect().size.x*2.5/3:
		section = 2
	else:
		section = 3

func spawn_enemy():
	enemy = enemies.instantiate()
	call_deferred("add_child", enemy)
	enemy_value += 1
	enemy.get_node("Animation").play(str(enemy_value + 1))
	enemy.position = Vector2(get_viewport_rect().size.x / 1.5,  0)

func _ready() -> void:
	spawn_enemy()
	$Player.position = Vector2(0, 0)
	$BackgroundMusic.play()

func _process(delta: float) -> void:
	update_variables()
	$Label.text = str(enemy_value)
	if $Player.losing_stats:
		lose_stats()
	if Input.is_action_pressed("down"):
		$Dodge_event.initiate_event()
	if section == 2:
		if player_stats.smell <= current_enemy_stats.smell or player_stats.sight <= current_enemy_stats.sight or player_stats.sound <= current_enemy_stats.sound:
			if not caught_for_room:
				caught.emit()
				caught_for_room = true
				$Dodge_event.initiate_event()
				$Dodge_event.set_speed(current_enemy_stats.difficulty * 15)
				$Dodge_event.position = Vector2($Player.position.x, $Player.position.y - 100)


func _on_player_increase_counter() -> void:
	caught_for_room = false
	current_enemy_stats = enemy_stats[enemy_value+1]
	$Player.position = Vector2(0, 0)
	var min = min(player_stats.smell, player_stats.sight, player_stats.sound)
	if min == player_stats.smell:
		player_stats.smell += 1
	elif min == player_stats.sight:
		player_stats.sight += 1
	elif min == player_stats.sound:
		player_stats.sound += 1
	enemy.queue_free()
	spawn_enemy()
	$Counter/AnimatedSprite2D.play(str($Room.room_num + 1))


func lose_stats():
	var rand = randi_range(1, 3)
	if rand == 1:
		player_stats.smell -= 0.1
	elif rand == 2:
		player_stats.sight -= 0.1
	else:
		player_stats.sound -= 0.1


func _on_dodge_event_finished() -> void:
	if $Dodge_event.get_score() > 20:
		die.emit()
		$AudioStreamPlayer2D.play()
		$Player.position = Vector2(0, 0)
		player_stats = {"smell":0, "sight":0, "sound":0}
		player_items = {}
		enemy_value = -1
		current_enemy_stats = enemy_stats[enemy_value+1]
		enemy.queue_free()
		spawn_enemy()
		caught_for_room = false
