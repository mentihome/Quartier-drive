shader_type spatial;
render_mode cull_disabled;
uniform sampler2D leaves : source_color, filter_linear_mipmap;
#include "res://world/oak/canopy.gdshaderinc"
