@tool
class_name QZIceMagicVolley
extends QZIceMagic
## Lances that form in an arc and fire one after another ("Spell/Volley", one instance per lance). Aimed casts
## give each lance its own course at the moment it leaves, so later ones can chase a moving target.

## Where the lances of an aimed cast are heading, in the Spell node's space.
var endpoint := Vector3.ZERO

var _launched := 0
var _first_hit := INF
var _last_hit := 0.0
var _hit := false


func _prepare_cast() -> void:
    _launched = 0
    _first_hit = INF
    _last_hit = 0.0
    _hit = false
    var volley := $Spell/Volley as MultiMeshInstance3D
    _shader_value(volley, "aimed", _targeted)
    if _targeted:
        _open = true
        _tweak(volley, "multimesh", volley.multimesh.duplicate())
        _aim_spell()
        _spell.top_level = true


func _target_step(_delta: float) -> void:
    var volley := $Spell/Volley as MultiMeshInstance3D
    var mat := volley.material_override as ShaderMaterial
    var count := volley.multimesh.instance_count
    if not _open or _launched >= count:
        return
    var fire_at := float(mat.get_shader_parameter("fire_at"))
    var fire_step := float(mat.get_shader_parameter("fire_step"))
    endpoint = _spell.to_local(_destination)
    _shader_value(volley, "endpoint", endpoint)
    while _launched < count and time >= fire_at + _launched * fire_step:
        var angle := lerpf(-1.9, 1.9, float(_launched) / maxi(count - 1, 1))
        var launch := Vector3(sin(angle) * 1.6, cos(angle) * 1.12, 0.5)
        # the shader's distance law, 26t + 30t^2, solved for t
        var arrival := fire_at + _launched * fire_step + (sqrt(676.0 + 120.0 * launch.distance_to(endpoint)) - 26.0) / 60.0
        _first_hit = minf(_first_hit, arrival)
        _last_hit = maxf(_last_hit, arrival)
        volley.multimesh.set_instance_custom_data(_launched, Color(_launched, endpoint.x, endpoint.y, endpoint.z))
        _tweak(volley, "extra_cull_margin", maxf(volley.extra_cull_margin, endpoint.length() - 20.0))
        _launched += 1


func _cast_step() -> void:
    if not _open:
        return
    if not _hit and time >= _first_hit:
        _hit = true
        impact.emit(shake)
    if _launched >= ($Spell/Volley as MultiMeshInstance3D).multimesh.instance_count and time >= _last_hit + 0.1:
        _arrive()
