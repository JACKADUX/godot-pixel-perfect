shader_type canvas_item;
render_mode unshaded;

uniform vec2 cam_offset = vec2(0.0, 0.0);


// 缩放倍数：> 1 为放大，< 1 为缩小
uniform float zoom : hint_range(0.1, 5.0, 0.1) = 1.0; 

// 缩放中心点：默认 (0.5, 0.5) 为图像正中心
uniform vec2 center = vec2(0.5, 0.5); 

uniform float use_smooth = 0.0;

void vertex() {
	VERTEX += cam_offset;
}
// Texture must have 'Filter'-flag enabled!

// Automatic smoothing
// independent of geometry and perspective
vec4 texturePointSmooth(sampler2D smp, vec2 uv, vec2 pixel_size)
{
    // 1. 将 UV 转换到“纹理像素”空间
    vec2 uv_pixels = uv / pixel_size;
    
    // 2. 获取屏幕上1个物理像素对应的纹理 UV 变化量 (核心优化！)
    // fwidth 返回的是 vec2，X和Y轴独立计算，完美支持非等比拉伸，且抛弃了昂贵的 sqrt
    vec2 dudv = fwidth(uv_pixels);
    
    // 3. 将坐标系偏移 0.5，让中心点对齐以便于计算边界
    vec2 uv_fract = fract(uv_pixels + 0.5);
    
    // 4. 计算边缘平滑过渡，强制其在 1 个屏幕像素宽度内完成
    vec2 edge_blend = clamp((uv_fract - 0.5) / dudv + 0.5, 0.0, 1.0);
    
    // 5. 还原最终的抗锯齿 UV
    vec2 final_uv = (floor(uv_pixels + 0.5) - 0.5 + edge_blend) * pixel_size;
    
    // 6. 使用原有的 dFdx 和 dFdy 进行安全采样，防止 Mipmap 闪烁
    return textureGrad(smp, final_uv, dFdx(uv), dFdy(uv));
}


vec4 texturePointSmoothAlt(sampler2D smp, vec2 uv, vec2 pixel_size, vec2 filter_width)
{
	vec2 uv_pixels = uv / pixel_size;
	
	vec2 uv_pixels_floor = round(uv_pixels) - vec2(0.5f);
	vec2 uv_dxy_pixels = uv_pixels - uv_pixels_floor;
	
	uv_dxy_pixels = clamp((uv_dxy_pixels - vec2(0.5f)) / filter_width + vec2(0.5f), 0.0f, 1.0f);
	
	uv = uv_pixels_floor * pixel_size;
	
	return textureLod(smp, uv + uv_dxy_pixels * pixel_size, 0.0f);
}

void fragment() {
    // 1. 平移：将 UV 坐标系的原点移动到我们要缩放的中心点
    vec2 shifted_uv = UV - center;
    
    // 2. 缩放：除以 zoom 值
    shifted_uv /= zoom;
    
    // 3. 复原：将坐标系原点移回左上角
    vec2 final_uv = shifted_uv + center;
    
    // 5. 边界处理：将超出 [0.0, 1.0] 范围的像素透明度设为 0
    if (final_uv.x < 0.0 || final_uv.x > 1.0 || final_uv.y < 0.0 || final_uv.y > 1.0) {
        COLOR = vec4(0.0);
    } else {
		// 4. 提前采样：在 if 分支外调用抗锯齿采样，确保 GPU 求导函数 (dFdx/dFdy) 完美运行
		vec4 final_color = texturePointSmooth(TEXTURE, final_uv, TEXTURE_PIXEL_SIZE);
        COLOR = final_color*use_smooth + texture(TEXTURE, final_uv)*(1.0-use_smooth);
    }
}
