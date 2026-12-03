@tool
extends Node3D
## Shows, in the editor, where the ELF-MN1 can show things in 3D: the box the tilted panel
## stands in (blue), and the panel itself (cyan). The same two shapes as the SDK's gizmo in Unity.
##
## The box is as wide as the panel, as high as the panel reaches up, and as deep as it leans back;
## the panel runs from the box's lower front edge to its upper back edge. Put this node at the
## world's origin (the middle of the panel's lower edge), with no turn and no scale.

const Main := preload("res://main.gd")

## Also show the box and the panel while the game runs (in both eyes' pictures).
@export var show_in_game := false:
	set(value):
		show_in_game = value
		_refresh()

var _lines: MeshInstance3D

func _ready() -> void:
	_refresh()

func _refresh() -> void:
	if not is_inside_tree():
		return
	visible = Engine.is_editor_hint() or show_in_game
	if _lines == null:
		_lines = MeshInstance3D.new()
		_lines.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_lines)  # not saved with the scene: it has no owner
		_lines.mesh = _build()

func _build() -> ImmediateMesh:
	var w := Main.PANEL.x * 0.5
	var h := Main.PANEL.y * cos(Main.TILT)
	var d := Main.PANEL.y * sin(Main.TILT)
	# The box: x from -w to w, y from 0 to h, z from 0 to -d (-z is away from the viewer).
	var c := [
		Vector3(-w, 0, 0), Vector3(w, 0, 0), Vector3(w, h, 0), Vector3(-w, h, 0),
		Vector3(-w, 0, -d), Vector3(w, 0, -d), Vector3(w, h, -d), Vector3(-w, h, -d),
	]
	var box_edges := [[0, 1], [1, 2], [2, 3], [3, 0], [4, 5], [5, 6], [6, 7], [7, 4], [0, 4], [1, 5], [2, 6], [3, 7]]
	# The panel: the lower front edge and the upper back edge, and the sides between them.
	var panel_edges := [[0, 1], [1, 6], [6, 7], [7, 0]]

	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.no_depth_test = true  # seen through anything in front of it
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES, material)
	for e in box_edges:
		for i in e:
			mesh.surface_set_color(Color(0.2, 0.45, 1.0))
			mesh.surface_add_vertex(c[i])
	for e in panel_edges:
		for i in e:
			mesh.surface_set_color(Color(0.3, 1.0, 1.0))
			mesh.surface_add_vertex(c[i])
	mesh.surface_end()
	return mesh
