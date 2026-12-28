extends Node3D

@onready var level_map: LevelMap = $LevelMap
@onready var hud: HUD = $HudLayer/HUD
@onready var camera: Camera3D = $Camera

@onready var pause_menu: PauseMenu = $MenuLayer/PauseMenu
@onready var settings_menu: SettingsMenu = $MenuLayer/SettingsMenu
@onready var credits: Control = $MenuLayer/Credits
@onready var victory_menu: VictoryMenu = $MenuLayer/VictoryMenu

@onready var solver_panel: SolverPanel = $DebugLayer/SolverPanel

const _TRANSFORM_LABELS := ["", "90°", "180°", "270°", "↔", "↔\n90°", "↔\n180°", "↔\n270°"]

var _transform_state: int = 0


func _ready() -> void:
	get_tree().set_quit_on_go_back(false)

	hud.previous_level_button.disabled = not SceneTransition.has_previous_level()
	hud.next_level_button.disabled = not SceneTransition.has_next_level()

	pause_menu.closed.connect(_on_pause_closed)
	pause_menu.request_settings.connect(_on_pause_request_settings)
	pause_menu.request_credits.connect(_on_pause_request_credits)
	pause_menu.request_menu.connect(_on_request_menu)
	settings_menu.closed.connect(pause_menu.show)
	credits.closed.connect(pause_menu.show)

	level_map.solved.connect(_on_level_solved)
	victory_menu.request_next_level.connect(_on_request_next_level)
	victory_menu.request_menu.connect(_on_request_menu)

	hud.undo_requested.connect(level_map.undo)
	hud.redo_requested.connect(level_map.redo)
	hud.undo_all_requested.connect(_on_undo_all)
	hud.request_start_solve.connect(_on_request_start_solve)
	hud.request_stop_solve.connect(level_map.stop_solver)
	level_map.solve_completed.connect(hud.solve_complete)
	level_map.solve_no_solution.connect(hud.solve_no_solution)
	hud.pause_requested.connect(_open_pause_menu)
	hud.transform_requested.connect(_transform_level)
	hud.previous_level_requested.connect(_on_request_previous_level)
	hud.next_level_requested.connect(_on_request_next_level)


func _on_request_start_solve() -> void:
	solver_panel.open(level_map)
	level_map.start_solver()


func _exit_tree() -> void:
	get_tree().set_quit_on_go_back(true)


func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_on_request_menu()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		_auto_save()


func _on_request_next_level() -> void:
	level_map.stop_solver()
	_auto_save()
	SceneTransition.load_next_level()


func _on_request_previous_level() -> void:
	level_map.stop_solver()
	_auto_save()
	SceneTransition.load_previous_level()


func _on_undo_all() -> void:
	level_map.undo_all()
	_auto_save()


func _on_request_menu() -> void:
	level_map.stop_solver()
	_auto_save()
	SceneTransition.load_main_menu()


## Persists the current level progress as a snapshot.
func _auto_save():
	if level_map.is_solved():
		Database.clear_snapshot(SceneTransition.get_level_id(), true)
	elif level_map.get_actions_lurd().is_empty():
		Database.clear_snapshot(SceneTransition.get_level_id(), true)
	else:
		Database.add_snapshot(SceneTransition.get_level_id(), str(_get_actions()), true)


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("pause"):
		get_viewport().set_input_as_handled()
		_open_pause_menu()


## Deselects the box and opens the pause menu.
func _open_pause_menu():
	level_map.deselect_box()
	hud.hide()
	solver_panel.suspend()
	pause_menu.open()


func _on_pause_closed() -> void:
	hud.show()
	solver_panel.resume()


func _on_pause_request_settings() -> void:
	pause_menu.hide()
	settings_menu.open()


func _on_pause_request_credits() -> void:
	pause_menu.hide()
	credits.open()


func _on_level_solved() -> void:
	await level_map.wait_for_moves_finished()
	victory_menu.open(_get_actions())


func _get_actions() -> Actions:
	var actions := Actions.new(level_map.get_actions_lurd())
	var rotations := (4 - (_transform_state % 4)) % 4
	for _i in rotations:
		actions.rotate_cw()
	if _transform_state >= 4:
		actions.flip_horizontal()
	return actions


## Advances the level to the next rotation/flip transform step.
func _transform_level() -> void:
	level_map.rotate_cw()
	if _transform_state % 4 == 3:
		level_map.flip_horizontal()

	_transform_state = (_transform_state + 1) % 8
	hud.transform_label.text = _TRANSFORM_LABELS[_transform_state]

	level_map.deselect_box()
	level_map.place_player_and_boxes()
	level_map.update_hud()
	camera.reset_for_map(level_map.get_dimensions())
