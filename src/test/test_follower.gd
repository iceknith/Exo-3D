extends Path3D

@export var SPEED:float = 10
@export var goal:Node3D

@onready var path_follow:PathFollow3D = $PathFollow3D

func _physics_process(delta: float) -> void:
	path_follow.progress += SPEED * delta

func _on_refresh_move_time_timeout() -> void:
	curve.clear_points()
	curve.add_point($PathFollow3D.global_position)
	
	var start = AStar3DExpanded.instance.get_closest_point($PathFollow3D.global_position)
	var end = AStar3DExpanded.instance.get_closest_point(goal.global_position)
	
	var path = AStar3DExpanded.instance.get_point_path(start, end)
	for point in path:
		curve.add_point(point)
	
	curve.add_point(goal.global_position)
	path_follow.progress = 0
