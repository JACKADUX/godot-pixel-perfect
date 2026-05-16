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
	
func get_subpixel_global_position() -> Vector2:
	# 安全检查，确保子视口存在
	if not subview:
		return get_global_mouse_position()

	# 1. 获取鼠标相对于当前 SubViewportContainer 的局部坐标
	var mouse_pos = get_local_mouse_position()

	# 2. 读取 Shader 中当前的实时参数 (做 null 检查以防参数未初始化)
	var cam_offset := Vector2.ZERO
	var zoom := 1.0
	var center := Vector2(0.5, 0.5)
	
	var mat = material as ShaderMaterial
	if mat:
		var _offset = mat.get_shader_parameter("cam_offset")
		if _offset != null: cam_offset = _offset
		
		var _zoom = mat.get_shader_parameter("zoom")
		if _zoom != null: zoom = _zoom
		
		var _center = mat.get_shader_parameter("center")
		if _center != null: center = _center

	# 3. 逆向推导 Vertex Shader (抵消像素平移)
	# Shader中: VERTEX += cam_offset，所以我们减去它
	var quad_pos = mouse_pos - cam_offset

	# 4. 将坐标转换为容器的 UV (0.0 到 1.0 之间)
	var uv_screen = quad_pos / size

	# 5. 逆向推导 Fragment Shader (抵消中心缩放)
	# Shader中: shifted = UV - center; shifted /= zoom; final = shifted + center
	# 反向推导就是把除法变回除法 (因为我们要找原本的UV，原公式是画面放大，说明采样的UV变小了)
	var uv_tex = (uv_screen - center) / zoom + center

	# 6. 将真实的 UV 转换回视口的像素坐标
	var subview_pixel_pos = uv_tex * size

	# 7. 终极转换：结合 SubViewport 内部的物理世界坐标
	# get_canvas_transform().affine_inverse() 会自动处理子视口内部的 Camera2D 移动和缩放
	var canvas_transform_inv = subview.get_canvas_transform().affine_inverse()
	var true_world_pos = canvas_transform_inv * subview_pixel_pos

	return true_world_pos
