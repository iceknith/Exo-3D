extends Node3D

@onready var terrain:VoxelTerrain = $VoxelTerrain
@onready var player:CharacterBody3D = $Player

func _ready() -> void:
	player.global_position.y = terrain.get_height(player.global_position.x, player.global_position.z)
