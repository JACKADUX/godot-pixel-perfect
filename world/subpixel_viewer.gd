extends SubViewportContainer

# 320x180
@export var viewport_size := Vector2(320, 320)
@export var extend_edge :int = 120
@export var delay_amount :float= 10.0
@export var use_linear_smooth := false:
	set(v):
		use_linear_smooth = v
		set_use_smooth(v)

var subview :SubViewport

func _ready() -> void:
	subview = get_child(0)
	subview.size = viewport_size + Vector2.ONE*extend_edge
	subview.snap_2d_transforms_to_pixel = true
	set_use_smooth(use_linear_smooth)
	
func set_use_smooth(v:bool):
	if not v:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		material.set_shader_parameter("use_smooth", 0.0)
	else:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		material.set_shader_parameter("use_smooth", 1.0)
			
func _physics_process(_delta: float) -> void:
	var player = get_tree().get_first_node_in_group("PLAYER")
	if player:
		var cam_offset = player.velocity*get_physics_process_delta_time()*delay_amount
		material.set_shader_parameter("cam_offset", cam_offset.round())
	
	#var v = remap(sin(Engine.get_process_frames()/100.0),-1, 1, 1,4)
	#material.set_shader_parameter("zoom", v)
