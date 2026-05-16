一些设置与注意事项

# ProjectSetting 项目设置
Application
	|Run
		Max FPS : 60 # 锁定帧率
Display 
	|Window 
		|ViewPort WidthxHeight : 320x320 # 320x180是像素游戏非常好的数值，常用屏幕尺寸都能整数倍缩放
		|StrechMode : Viewport # 官方推荐像素游戏设置
		|Aspect : keep  # 这个随意，我使用keep
		|Scale Mode : integer  # 整数缩放

# Scene Setting 场景节点设置
	SubviewportContainer (subpixel_viewer.gd)
		Subviewport -> Texture Filter : Nearest  # 使用临近采样
	
	Camera
		|Zoom : Vector2(1,1) # 不要使用缩放
		|Process Callback : Physics # 改为物理帧刷新
		|Position Smoothing : false # 不要用摄像机平滑

# 另外
	为了在 subpixel_viewer.gd 中获取玩家移动速度，需要将玩家加到 "PLAYER" 组中。
	
