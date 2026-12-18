extends SceneTree

var failures = 0

func _init():
    call_deferred("_run")

func _expect(condition, message):
    if not condition:
        failures += 1
        push_error("UI_REGRESSION_FAILED: " + message)

func _run():
    var packed = load("res://Main.tscn")
    _expect(packed != null, "main scene must load")
    if packed == null:
        quit(1)
        return

    var game = packed.instance()
    _expect(game != null, "main scene must instance")
    if game == null:
        quit(1)
        return

    root.add_child(game)
    # Godot enters the node tree immediately but runs _ready and queued input
    # during the next idle frame. Wait before inspecting initialized state.
    yield(self, "idle_frame")

    _test_panel_close_buttons(game)
    _test_portrait_layout(game)
    _test_camera_drag(game)

    game.queue_free()
    yield(self, "idle_frame")

    if failures > 0:
        push_error("UI_REGRESSION_TESTS_FAILED count=%d" % failures)
        quit(1)
        return

    print("UI_PANEL_CLOSE_PORTRAIT_CAMERA_TESTS_OK")
    quit(0)

func _test_panel_close_buttons(game):
    var panel_names = [
        "shop_panel",
        "build_panel",
        "upgrade_panel",
        "rebirth_panel",
        "robot_upgrade_panel"
    ]

    for panel_name in panel_names:
        var panel = game.get(panel_name)
        _expect(panel != null and is_instance_valid(panel), panel_name + " must be created")
        if panel == null or not is_instance_valid(panel):
            continue

        var close_button = null
        for child in panel.get_children():
            if child is Button and child.text == "×":
                close_button = child
                break

        _expect(close_button != null, panel_name + " must contain the × close button")
        if close_button == null:
            continue

        _expect(close_button.rect_position == Vector2(438, 8), panel_name + " × button position")
        _expect(close_button.rect_size == Vector2(48, 42), panel_name + " × button hit area")

        game._close_panels()
        panel.visible = true
        _expect(close_button.is_visible_in_tree(), panel_name + " × button must be visible when panel opens")

        var connections = close_button.get_signal_connection_list("pressed")
        var connected_to_close_handler = false
        for connection in connections:
            if connection.get("target") == game and connection.get("method") == "_close_panels":
                connected_to_close_handler = true
        _expect(connected_to_close_handler, panel_name + " × pressed signal must call _close_panels")

        close_button.emit_signal("pressed")
        for other_name in panel_names:
            var other_panel = game.get(other_name)
            _expect(not other_panel.visible, "× on " + panel_name + " must close " + other_name)

func _test_portrait_layout(game):
    _expect(game.SCREEN_W == 720, "game reference width must be 720")
    _expect(game.SCREEN_H == 1280, "game reference height must be portrait 1280")
    _expect(ProjectSettings.get_setting("display/window/size/width") == 720, "project viewport width must be 720")
    _expect(ProjectSettings.get_setting("display/window/size/height") == 1280, "project viewport height must be 1280")
    _expect(ProjectSettings.get_setting("display/window/handheld/orientation") == "portrait", "project handheld orientation must be portrait")
    _expect(game.WORLD_W == 720 and game.WORLD_H == 1600, "world geometry must be portrait-native")
    _expect(game.scale == Vector2.ONE, "portrait world must not use distortion scaling")
    _expect(game.SURFACE_Y < game.CAVE_GATE_Y and game.CAVE_GATE_Y < game.CAVE_FLOOR, "surface, cave mouth and cave floor must be vertically ordered")
    _expect(game.CAVE_GATE_FROM_X < game.CAVE_GATE_TO_X and game.CAVE_GATE_TO_X <= game.WORLD_W, "straight cave mouth must fit portrait world width")

    var root_ui = game.ui_layer.get_child(0)
    var bottom_row = null
    for child in root_ui.get_children():
        if child is Control and is_equal_approx(child.rect_position.y, 1158.0):
            bottom_row = child
            break
    _expect(bottom_row != null, "bottom navigation row must exist")
    if bottom_row != null:
        _expect(bottom_row.rect_position.y + bottom_row.rect_size.y <= game.SCREEN_H, "bottom controls must remain inside portrait viewport")

func _test_camera_drag(game):
    var max_camera_y = float(game.WORLD_H - game.SCREEN_H)
    game._close_panels()
    game._set_camera_y(100.0)

    # Exercise vertical map panning using the same handlers as touch input.
    _expect(game._begin_camera_drag(360.0, 500.0), "map touch must start camera drag")
    game._move_camera_drag(-120.0)
    _expect(is_equal_approx(game.camera_y, 220.0), "upward swipe must advance camera down the world")
    _expect(is_equal_approx(game.position.y, -game.camera_y), "camera node y position must follow camera_y")
    game._end_camera_drag()
    _expect(not game.camera_dragging, "touch release must stop camera dragging")

    # Clamp at the lower world boundary.
    game._set_camera_y(max_camera_y - 10.0)
    game._begin_camera_drag(360.0, 500.0)
    game._move_camera_drag(-100.0)
    _expect(is_equal_approx(game.camera_y, max_camera_y), "camera must clamp at lower world boundary")
    _expect(is_equal_approx(game.position.y, -max_camera_y), "lower boundary clamp must update world y position")
    game._end_camera_drag()

    # Clamp at the upper world boundary.
    game._set_camera_y(5.0)
    game._begin_camera_drag(360.0, 500.0)
    game._move_camera_drag(100.0)
    _expect(is_equal_approx(game.camera_y, 0.0), "camera must clamp at upper world boundary")
    _expect(is_equal_approx(game.position.y, 0.0), "upper boundary clamp must update world y position")
    game._end_camera_drag()

    # HUD/footer touches and open panels must never capture map scrolling.
    game._set_camera_y(200.0)
    _expect(not game._begin_camera_drag(360.0, 100.0), "touch in HUD zone must not start camera drag")
    _expect(not game.camera_dragging, "HUD touch must leave camera idle")
    game.shop_panel.visible = true
    _expect(not game._begin_camera_drag(360.0, 500.0), "touch while a panel is open must not start camera drag")
    _expect(not game.camera_dragging, "panel touch must leave camera idle")
    game._move_camera_drag(-100.0)
    _expect(is_equal_approx(game.camera_y, 200.0), "camera must not move while a panel is open")
