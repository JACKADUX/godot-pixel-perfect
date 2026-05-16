extends Node2D

@onready var icon: Sprite2D = $Icon

func _process(delta: float) -> void:
	var p = get_viewport().get_parent().get_subpixel_global_position()
	icon.global_position = p
	
