extends StaticBody2D

var current_room: Node2D
var room_num = 0

func change_room(next_room: Node2D):
	current_room.visible = false
	current_room.collision_enabled = false
	current_room = next_room
	current_room.visible = true
	current_room.collision_enabled = true
	room_num += 1


func set_room_active(room: Node2D, is_active: bool):
	if is_active:
		room.visible = true
		room.collision_enabled = true
	else:
		room.visible = false
		room.collision_enabled = false


func _ready() -> void:
	current_room = $room_0
	for room in get_children().size():
		var rooms = get_node("room_" + str(room))
		rooms.visible = false
		rooms.collision_enabled = false
	change_room($room_0)


func _on_player_increase_counter() -> void:
	change_room(get_node("room_" + str(room_num)))


func _on_main_die() -> void:
	room_num = 0
	for room in get_children().size():
		var rooms = get_node("room_" + str(room))
		rooms.visible = false
		rooms.collision_enabled = false
	change_room($room_0)
