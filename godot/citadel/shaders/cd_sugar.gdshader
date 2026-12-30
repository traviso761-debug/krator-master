shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE PALACE IN SUGAR (cd_kitchen_rooms.gd): boiled till it was clear, stirred till it was not, poured in slabs and sawn. A lamp burns under the table, so it is brightest
// at its feet; light goes a long way in it and comes out at every edge. Heights in the zone's metres.
uniform sampler2D alb : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float mean_l = 0.5;
uniform vec3 milk = vec3(0.50, 0.465, 0.40);
uniform vec3 warm = vec3(1.0, 0.70, 0.38);
uniform float power = 0.42;
uniform float foot = 0.96;
uniform float climb = 0.13;
varying vec3 at;
varying vec3 way;

void vertex() { at = VERTEX; way = NORMAL; }

void fragment() {
	vec2 uv = abs(way.y) > 0.6 ? at.xz : (abs(way.x) > abs(way.z) ? at.zy : at.xy);
	float cloud = dot(texture(alb, uv * 1.7).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
	float fine = dot(texture(alb, uv * 7.3).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
	float up = exp(-max(at.y - foot, 0.0) / climb);
	float edge = smoothstep(0.7, 0.95, way.y);
	float thin = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	ALBEDO = milk * clamp(0.75 + 0.25 * cloud, 0.6, 1.1);
	EMISSION = warm * power * up * (0.60 + 0.30 * cloud + 0.10 * fine) * (0.62 + 0.55 * edge + 0.45 * thin);
	NORMAL_MAP = vec3(0.5, 0.5, 1.0);
	ROUGHNESS = clamp(0.20 + 0.18 * fine, 0.12, 0.6);
	SPECULAR = 0.5;
}
