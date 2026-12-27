extends Node

@export_group("Materials")
## Material of normal floor tiles.
@export var floor_material: ShaderMaterial
## Material of deadlock floor tiles.
@export var deadlock_floor_material: ShaderMaterial
## Material of the walls.
@export var wall_material: ShaderMaterial
## Material of the box outer frame.
@export var box_outer_frame_material: StandardMaterial3D
## Material of the box diagonal bars.
@export var box_diagonal_bar_material: StandardMaterial3D
## Material of the box inner fill.
@export var box_inner_fill_material: StandardMaterial3D
## Material of the player's body.
@export var box_body_material: StandardMaterial3D
## Material of the player's hat.
@export var box_hat_material: StandardMaterial3D
## Material of the selection and hover indicators.
@export var indicator_material: StandardMaterial3D
## Material of the box hover and selection outline.
@export var outline_material: ShaderMaterial
## Material of an idle waypoint marker.
@export var waypoint_normal_material: StandardMaterial3D
## Material of a hovered waypoint marker.
@export var waypoint_hover_material: StandardMaterial3D
## Material of the path preview ribbon.
@export var path_preview_material: StandardMaterial3D

@export_group("", "")
## Opacity of waypoint markers.
@export var waypoint_alpha := 0.5
## How much a hovered waypoint is lightened.
@export var waypoint_hover_lighten := 0.7

var floor_color: Color
var goal_color: Color

const CHECKERBOARD_SHADE := 0.15

const DESERT := {
	"background_color": Color("#3E2B1D"),
	"floor_color": Color("#F3E9D2"),
	"wall_color": Color("#E0A96D"),
	"goal_color": Color("#1A6C3E"),
	"box_outer_frame_color": Color("#C57B57"),
	"box_diagonal_bar_color": Color("#8C5230"),
	"box_inner_fill_color": Color("#E8D8C4"),
	"player_body_color": Color("#1A508B"),
	"player_hat_color": Color("#C4884B"),
	"indicator_color": Color("#00AFB9"),
	"outline_hover_color": Color("#FFF9E0"),
	"outline_selected_color": Color("#1CCBFF"),
	"waypoint_color": Color("#247BA0"),
	"path_preview_color": Color("#00E5F2")
}

const FOREST := {
	"background_color": Color("#1B2A1F"),
	"floor_color": Color("#DCE3AD"),
	"wall_color": Color("#355C42"),
	"goal_color": Color("#E0702D"),
	"box_outer_frame_color": Color("#B4623A"),
	"box_diagonal_bar_color": Color("#613725"),
	"box_inner_fill_color": Color("#F0DDB0"),
	"player_body_color": Color("#2F6FA8"),
	"player_hat_color": Color("#F2C14E"),
	"indicator_color": Color("#2CC0D4"),
	"outline_hover_color": Color("#FFF7D6"),
	"outline_selected_color": Color("#62E3F2"),
	"waypoint_color": Color("#1B8CA3"),
	"path_preview_color": Color("#3CE0ED"),
}

const SWAMP := {
	"background_color": Color("#0F1D1B"),
	"floor_color": Color("#CDD39E"),
	"wall_color": Color("#3B543A"),
	"goal_color": Color("#C85830"),
	"box_outer_frame_color": Color("#5A4130"),
	"box_diagonal_bar_color": Color("#2B2520"),
	"box_inner_fill_color": Color("#E7D2A2"),
	"player_body_color": Color("#E2742A"),
	"player_hat_color": Color("#1E4442"),
	"indicator_color": Color("#FFD43B"),
	"outline_hover_color": Color("#FFF8D0"),
	"outline_selected_color": Color("#FFD43B"),
	"waypoint_color": Color("#D96F35"),
	"path_preview_color": Color("#FF8A3D"),
}

const SNOW := {
	"background_color": Color("#152635"),
	"floor_color": Color("#EEF4F4"),
	"wall_color": Color("#3F6E86"),
	"goal_color": Color("#DB5B35"),
	"box_outer_frame_color": Color("#9E6B45"),
	"box_diagonal_bar_color": Color("#5B3D2C"),
	"box_inner_fill_color": Color("#F1E4CC"),
	"player_body_color": Color("#D2473F"),
	"player_hat_color": Color("#F2D089"),
	"indicator_color": Color("#F2A93B"),
	"outline_hover_color": Color("#FFB238"),
	"outline_selected_color": Color("#0FA7D4"),
	"waypoint_color": Color("#1C8CA3"),
	"path_preview_color": Color("#FF9F1C"),
}

const INDUSTRIAL := {
	"background_color": Color("#111A24"),
	"floor_color": Color("#C9D4D8"),
	"wall_color": Color("#384D61"),
	"goal_color": Color("#C7861A"),
	"box_outer_frame_color": Color("#355F82"),
	"box_diagonal_bar_color": Color("#E9B33C"),
	"box_inner_fill_color": Color("#E1E6E0"),
	"player_body_color": Color("#2F86B0"),
	"player_hat_color": Color("#F2C14E"),
	"indicator_color": Color("#0DB9DD"),
	"outline_hover_color": Color("#F2FBFF"),
	"outline_selected_color": Color("#35DDFF"),
	"waypoint_color": Color("#0F7E99"),
	"path_preview_color": Color("#00C6E5"),
}

const VOLCANO := {
	"background_color": Color("#1A1218"),
	"floor_color": Color("#E4CEAE"),
	"wall_color": Color("#392E3D"),
	"goal_color": Color("#DA4F1F"),
	"box_outer_frame_color": Color("#3D2E38"),
	"box_diagonal_bar_color": Color("#F08A2E"),
	"box_inner_fill_color": Color("#EAD3B2"),
	"player_body_color": Color("#2B93A6"),
	"player_hat_color": Color("#E8A22E"),
	"indicator_color": Color("#12BDD8"),
	"outline_hover_color": Color("#FFF2D0"),
	"outline_selected_color": Color("#39DFF2"),
	"waypoint_color": Color("#0F7F91"),
	"path_preview_color": Color("#18C8E0"),
}

const THEMES := [
	DESERT,
	FOREST,
	SWAMP,
	SNOW,
	INDUSTRIAL,
	VOLCANO,
]


func _ready() -> void:
	Settings.setting_changed.connect(_on_setting_changed)
	_on_setting_changed("gameplay", "theme", Settings.get_value("gameplay", "theme"))


## Applies the given theme colors to the scene materials.
func apply(theme: Dictionary) -> void:
	RenderingServer.set_default_clear_color(theme.get("background_color"))
	wall_material.set_shader_parameter("wall_color", theme.get("wall_color"))
	floor_color = theme.get("floor_color")
	goal_color = theme.get("goal_color")
	box_outer_frame_material.albedo_color = theme.get("box_outer_frame_color")
	box_diagonal_bar_material.albedo_color = theme.get("box_diagonal_bar_color")
	box_inner_fill_material.albedo_color = theme.get("box_inner_fill_color")
	box_body_material.albedo_color = theme.get("player_body_color")
	box_hat_material.albedo_color = theme.get("player_hat_color")
	indicator_material.albedo_color = theme.get("indicator_color")
	outline_material.set_shader_parameter("hover_color", theme.get("outline_hover_color"))
	outline_material.set_shader_parameter("selected_color", theme.get("outline_selected_color"))
	var waypoint_color := Color(theme.get("waypoint_color"), waypoint_alpha)
	waypoint_normal_material.albedo_color = waypoint_color
	waypoint_hover_material.albedo_color = waypoint_color.lightened(waypoint_hover_lighten)
	path_preview_material.albedo_color = theme.get("path_preview_color")


func _on_setting_changed(section: String, key: String, value: Variant) -> void:
	if section == "gameplay" and key == "theme":
		assert(0 <= value && value < THEMES.size())
		apply(THEMES[value])


## Applies the current theme colors to the MeshLibrary variants.
func apply_theme_for_variants(map: LevelMap) -> void:
	if not map.is_inside_tree():
		return

	set_floor_colors(floor_material, floor_color)
	set_floor_colors(deadlock_floor_material, floor_color * map.deadlock_tint)
	set_checkerboard(map.checkerboard_shading)

	var library: MeshLibrary = map.mesh_library
	assert(library != null)
	map.floor_item_id = set_material_for_variant(library, "floor", floor_material)
	map.floor_dark_item_id = set_material_for_variant(library, "floor_dark", floor_material)
	map.deadlock_item_id = set_material_for_variant(library, "floor_deadlock", deadlock_floor_material)
	map.deadlock_dark_item_id = set_material_for_variant(library, "floor_deadlock_dark", deadlock_floor_material)
	map.wall_item_id = set_material_for_variant(library, "wall", wall_material)
	map.goal_item_id = set_color_for_variant(library, "goal", goal_color)


## Applies the checkerboard toggle to floor materials.
func set_checkerboard(enabled: bool) -> void:
	var shade := CHECKERBOARD_SHADE if enabled else 0.0
	floor_material.set_shader_parameter(&"checkerboard", shade)
	deadlock_floor_material.set_shader_parameter(&"checkerboard", shade)


## Sets the base color of the given floor material.
func set_floor_colors(material: ShaderMaterial, color: Color) -> void:
	material.set_shader_parameter(&"base_color", color)


## Sets the variant's material and returns its item id.
func set_material_for_variant(library: MeshLibrary, variant_name: String, material: Material) -> int:
	var item_id := library.find_item_by_name(variant_name)
	assert(item_id != -1)
	library.get_item_mesh(item_id).surface_set_material(0, material)
	return item_id


## Sets the variant's albedo color and returns its item id.
func set_color_for_variant(library: MeshLibrary, variant_name: String, color: Color) -> int:
	var item_id := library.find_item_by_name(variant_name)
	assert(item_id != -1)
	var mesh := library.get_item_mesh(item_id) as ArrayMesh
	var material := mesh.surface_get_material(0) as StandardMaterial3D
	material.albedo_color = color
	material.albedo_texture = null
	material.vertex_color_use_as_albedo = false
	return item_id
