extends Node3D
## A cube on Sony's Spatial Reality Display ELF-MN1, drawn by Godot through OpenXR.
##
## The display stands on its stand as usual. The world here is the real one in metres: y is up,
## the origin is the middle of the panel's lower edge, -z goes away from the viewer. The panel
## leans back 25 degrees from upright; the cube floats at its middle, half in front of the glass.
##
## The two eyes' pictures are drawn by cameras of this script, not by the engine's XR camera:
## the display's runtime gives eye places only while it sees a face. When the face goes out of
## its range it gives a field of view no picture can be drawn with, and the panel goes plain
## grey. So each eye gets a camera of its own at the eye's last good place, looking through the
## panel's four edges, and the XR pass only shows those two pictures.

## How far the panel leans back from upright, and its width and length in metres.
const TILT := deg_to_rad(25.0)
const PANEL := Vector2(0.06804, 0.13608)
## The runtime gives every length ten times its real size (the panel as 0.68 x 1.36 m).
const RUNTIME_TO_METRES := 0.1
const NEAR := 0.01
const FAR := 10.0
## The layer only the XR pass sees: the sheet that shows the two eyes' pictures.
const SHEET_LAYER := 20

# The panel in the world: up along it, out of it toward the viewer, and its middle.
var _along := Vector3(0.0, cos(TILT), -sin(TILT))
var _out := Vector3(0.0, sin(TILT), cos(TILT))
var _middle := _along * PANEL.y * 0.5

var _cube: MeshInstance3D
var _origin: XROrigin3D
var _eye_cameras: Array[Camera3D] = []
# Where the eyes are: to begin with, a viewer 40 cm straight in front of the panel.
var _eyes: Array[Vector3] = [_middle + _out * 0.4 + Vector3.LEFT * 0.032, _middle + _out * 0.4 + Vector3.RIGHT * 0.032]

func _ready() -> void:
	_build_scene()
	var xr := XRServer.find_interface("OpenXR")
	if xr == null or not xr.is_initialized():
		# No display (or OpenXR is off): the cube in the window, as a viewer would see it.
		push_warning("OpenXR is not running: showing the cube in this window only.")
		var camera := Camera3D.new()
		camera.fov = 20.0
		camera.near = NEAR
		camera.far = FAR
		add_child(camera)
		camera.look_at_from_position(_middle + _out * 0.4, _middle, _along)
		return

	# The runtime paces the frames itself.
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	get_viewport().use_xr = true
	_origin = XROrigin3D.new()
	_origin.world_scale = RUNTIME_TO_METRES
	add_child(_origin)
	var xr_camera := XRCamera3D.new()
	xr_camera.near = NEAR
	xr_camera.far = FAR
	xr_camera.cull_mask = 1 << (SHEET_LAYER - 1)
	_origin.add_child(xr_camera)
	_build_eyes(Vector2i(xr.get_render_target_size()))

func _process(delta: float) -> void:
	_cube.rotate_y(delta * 0.7)
	if _origin != null:
		_update_eyes()

func _build_scene() -> void:
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color(0.12, 0.14, 0.2)
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color(0.45, 0.5, 0.6)
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40.0, 35.0, 0.0)
	add_child(sun)

	_cube = MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3.ONE * 0.03
	_cube.mesh = box
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(1.0, 0.5, 0.16)
	_cube.material_override = paint
	_cube.position = _middle
	_cube.rotation_degrees = Vector3(20.0, 0.0, 15.0)
	add_child(_cube)

# One picture and one camera for each eye, and the sheet that shows them: drawn straight onto the
# screen in the XR pass, the left picture for the left eye and the right one for the right.
func _build_eyes(size: Vector2i) -> void:
	var shader := Shader.new()
	shader.code = """shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, skip_vertex_transform, fog_disabled;
uniform sampler2D left_eye : source_color, filter_linear;
uniform sampler2D right_eye : source_color, filter_linear;
void vertex() {
	POSITION = vec4(VERTEX.xy, 0.5, 1.0);
}
void fragment() {
	vec2 uv = vec2(UV.x, 1.0 - UV.y);
	ALBEDO = VIEW_INDEX == 0 ? texture(left_eye, uv).rgb : texture(right_eye, uv).rgb;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	for i in 2:
		var picture := SubViewport.new()
		picture.size = size
		picture.msaa_3d = Viewport.MSAA_4X
		picture.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(picture)
		var camera := Camera3D.new()
		camera.projection = Camera3D.PROJECTION_FRUSTUM
		camera.near = NEAR
		camera.far = FAR
		camera.cull_mask = 0xFFFFF & ~(1 << (SHEET_LAYER - 1))
		picture.add_child(camera)
		camera.current = true
		_eye_cameras.append(camera)
		material.set_shader_parameter("left_eye" if i == 0 else "right_eye", picture.get_texture())
	var sheet := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	sheet.mesh = quad
	sheet.material_override = material
	sheet.layers = 1 << (SHEET_LAYER - 1)
	# (Never left out as "out of sight": it is not placed in the world at all.)
	sheet.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sheet)
	_update_eyes()

# The eyes' places from the runtime while they are ones a viewer can be at, and each camera set to
# look from its eye through the panel's edges.
func _update_eyes() -> void:
	var xr := XRServer.primary_interface
	if _runtime_sees_a_viewer(xr):
		var left: Vector3 = xr.get_transform_for_view(0, _origin.global_transform).origin
		var right: Vector3 = xr.get_transform_for_view(1, _origin.global_transform).origin
		var from_panel := (left + right) * 0.5 - _middle
		# In front of the panel, a hand's length to an arm's and a half away, the eyes no further
		# apart than eyes are. (For a frame or so the runtime can give places that are none of
		# this; a picture drawn from them is stretched out of all shape.)
		if from_panel.dot(_out) > 0.08 and from_panel.length() > 0.2 and from_panel.length() < 1.5 and left.distance_to(right) < 0.1:
			_eyes[0] = left
			_eyes[1] = right
	for i in 2:
		var from_panel := _eyes[i] - _middle
		var away := from_panel.dot(_out)
		var camera := _eye_cameras[i]
		# Facing the panel squarely; the frustum is slanted so its edges pass through the panel's.
		camera.global_transform = Transform3D(Basis(Vector3.RIGHT, _along, _out), _eyes[i])
		camera.size = PANEL.y * NEAR / away
		camera.frustum_offset = Vector2(-from_panel.x, -from_panel.dot(_along)) * NEAR / away

func _runtime_sees_a_viewer(xr: XRInterface) -> bool:
	if xr == null or xr.get_view_count() < 2:
		return false
	var head := XRServer.get_tracker(&"head") as XRPositionalTracker
	if head != null:
		var pose := head.get_pose(&"default")
		if pose == null or not pose.has_tracking_data:
			return false
	for view in 2:
		var p: Projection = xr.get_projection_for_view(view, 1.0, NEAR, FAR)
		if not (is_finite(p.x.x) and is_finite(p.y.y) and p.x.x > 0.01 and p.y.y > 0.01):
			return false
	return true
