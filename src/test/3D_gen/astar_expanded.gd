class_name AStar3DExpanded extends AStar3D

static var instance:AStar3DExpanded

const density:float = 1
const y_offset:float = 0.5
 
var density_sqrt:float
var point_distance:float

var world3D:World3D

func _init(world:World3D) -> void:
	density_sqrt = sqrt(density)
	point_distance = 1/density_sqrt
	world3D = world
	instance = self

func generate_area(area: AABB) -> void:
	# The area that triggers an astar generation is the one that has its origin in the heightmap
	# Not the best, but should work fine enough for our purposes
	if (abs(area.position.y - TestVoxelTerrain.get_height(area.position.x, area.position.z)) > area.size.y/2): 
		return
	
	var space_state = world3D.direct_space_state
	var point_query = PhysicsPointQueryParameters3D.new()
	# Generate the points in a grid
	for x in range(
			ceil(area.position.x / point_distance), 
			ceil((area.position.x + area.size.x) / point_distance)
			):
		for z in range(
				ceil(area.position.z / point_distance), 
				ceil((area.position.z + area.size.z) / point_distance)
				):
			var pos:Vector3 = Vector3(x,0,z) * point_distance
			pos.y = TestVoxelTerrain.get_height(pos.x, pos.z) + y_offset
			
			point_query.position = pos
			var collision_result = space_state.intersect_point(point_query, 1)
			if collision_result.is_empty(): # No collisions
				var indx:int = ("%d,%d" % [x, z]).hash()
				
				# Safeguard
				if has_point(indx): 
					push_error("A*Exp: Added the same point two times : %v" % [pos])
					return
				
				add_point(indx, pos)
				
				# Add connexions
				for offset in [
						Vector2i(-1, -1), Vector2i(-1, 10), Vector2i(-1, 1), 
						Vector2i(0, -1), Vector2i(0, 1), 
						Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1)
						]:
					var pos2:Vector2i = Vector2i(x,z) + offset
					var indx2:int = ("%d,%d" % [pos2.x, pos2.y]).hash()
					if has_point(indx2):
						connect_points(indx, indx2, true)

func remove_area(area: AABB) -> void:
	for x in range(
			ceil(area.position.x / point_distance), 
			floor((area.position.x + area.size.x) / point_distance) + 1
			):
		for z in range(
				ceil(area.position.z / point_distance), 
				floor((area.position.z + area.size.z) / point_distance) + 1
				):
			var indx:int = ("%d,%d" % [x, z]).hash()
			if has_point(indx):
				remove_point(indx)
