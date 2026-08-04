class_name TestVoxelTerrain extends VoxelTerrain

static var heightmap:ZN_FastNoiseLite = preload("res://src/test/3D_gen/terrain_noise2.tres")
static var heightmap_multiply:float = 75

@export var object:Node3D

var astar:AStar3DExpanded

@onready var rng:RandomNumberGenerator = RandomNumberGenerator.new()

var voxel_tool:VoxelTool

var currentObjs:Dictionary[Vector3i, Node3D]

func _ready() -> void:
	voxel_tool = get_voxel_tool()
	voxel_tool.channel = VoxelBuffer.CHANNEL_SDF
	
	astar = AStar3DExpanded.new(get_world_3d())
	
	# Temp debug
	# await get_tree().create_timer(1).timeout
	# var multimesh:MultiMesh = $MultiMeshInstance3D.multimesh
	# multimesh.instance_count = astar.get_point_ids().size()
	# for i in astar.get_point_ids().size():
	# 	var id = astar.get_point_ids()[i]
	# 	multimesh.set_instance_transform(i, Transform3D(Basis(), astar.get_point_position(id)))
	# debug_generate_path()

func _on_mesh_block_entered(pos: Vector3i) -> void:
	await get_tree().process_frame
	var base_pos:Vector3 = data_block_to_voxel(pos)
	
	#var area:AABB = AABB(base_pos, get_data_block_size()*Vector3.ONE)
	#astar.generate_area(area)
	#return
	
	# Place objects
	if object == null: return
	
	var base_heightmap = get_height(base_pos.x, base_pos.z)
	# If we are in the chunk in which the origin of the terrain is generated
	# Not the cleanest, but works
	if abs(base_heightmap - base_pos.y) < float(mesh_block_size)/2:
		rng.seed = ("%v" % [pos]).hash()
		
		# Finding the position
		var obj_pos:Vector3 = base_pos + \
				Vector3(
					rng.randf_range(0, mesh_block_size), 
					0, 
					rng.randf_range(0,mesh_block_size)
				)
		obj_pos.y = get_height(obj_pos.x, obj_pos.z)
		
		# Creating the object
		var obj = object.duplicate()
		obj.position = obj_pos
		
		# Adding it
		add_child(obj)
		currentObjs[pos] = obj

func _on_mesh_block_exited(pos: Vector3i) -> void:
	var base_pos:Vector3 = data_block_to_voxel(pos)
	var area:AABB = AABB(base_pos, get_data_block_size()*Vector3.ONE)
	astar.remove_area(area)
	
	if currentObjs.has(pos):
		currentObjs[pos].queue_free()
		currentObjs.erase(pos)

static func get_height(pos_x:float, pos_z:float) -> float:
	return  - heightmap.get_noise_2d(pos_x, pos_z) * heightmap_multiply

func debug_generate_path():
	var start_pos = $Path3D.curve.get_point_position(0)
	var end_pos = $Path3D.curve.get_point_position(1)
	print(start_pos, end_pos)
	$Path3D.curve.clear_points()
	
	var path = astar.get_point_path(
		astar.get_closest_point(start_pos),
		astar.get_closest_point(end_pos)
	)
	for point in path:
		$Path3D.curve.add_point(point)
	
