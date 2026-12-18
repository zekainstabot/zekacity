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
    yield(_test_camera_drag(game), "completed")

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
    _expect(game.scale.y == game.WORLD_Y_SCALE, "world vertical scale must be initialized")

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
    var max_camera_x = float(game.WORLD_W - game.SCREEN_W)
    game._close_panels()
    game.camera_x = 250.0
    game.position.x = -game.camera_x

    # A leftward finger swipe should move the camera toward larger world X.
    var touch = InputEventScreenTouch.new()
    touch.position = Vector2(360, 500)
    touch.pressed = true
    Input.parse_input_event(touch)
    yield(self, "idle_frame")

    var drag = InputEventScreenDrag.new()
    drag.position = Vector2(240, 500)
    drag.relative = Vector2(-120, 0)
    Input.parse_input_event(drag)
    yield(self, "idle_frame")

    _expect(is_equal_approx(game.camera_x, 370.0), "left swipe must advance camera by drag distance")
    _expect(is_equal_approx(game.position.x, -game.camera_x), "camera node position must follow camera_x")

    var release = InputEventScreenTouch.new()
    release.position = Vector2(240, 500)
    release.pressed = false
    Input.parse_input_event(release)
    yield(self, "idle_frame")
    _expect(not game.camera_dragging, "touch release must stop camera dragging")

    # The camera must clamp at both ends of the world.
    game.camera_x = max_camera_x - 10.0
    game.position.x = -game.camera_x
    touch = InputEventScreenTouch.new()
    touch.position = Vector2(360, 500)
    touch.pressed = true
    Input.parse_input_event(touch)
    yield(self, "idle_frame")
    drag = InputEventScreenDrag.new()
    drag.position = Vector2(0, 500)
    drag.relative = Vector2(-100, 0)
    Input.parse_input_event(drag)
    yield(self, "idle_frame")
    _expect(is_equal_approx(game.camera_x, max_camera_x), "camera must clamp at right world boundary")
    _expect(is_equal_approx(game.position.x, -max_camera_x), "right boundary clamp must update world position")

    release = InputEventScreenTouch.new()
    release.position = Vector2(0, 500)
    release.pressed = false
    Input.parse_input_event(release)
    yield(self, "idle_frame")

    game.camera_x = 5.0
    game.position.x = -game.camera_x
    touch = InputEventScreenTouch.new()
    touch.position = Vector2(360, 500)
    touch.pressed = true
    Input.parse_input_event(touch)
    yield(self, "idle_frame")
    drag = InputEventScreenDrag.new()
    drag.position = Vector2(460, 500)
    drag.relative = Vector2(100, 0)
    Input.parse_input_event(drag)
    yield(self, "idle_frame")
    _expect(is_equal_approx(game.camera_x, 0.0), "camera must clamp at left world boundary")
    _expect(is_equal_approx(game.position.x, 0.0), "left boundary clamp must update world position")

    release = InputEventScreenTouch.new()
    release.position = Vector2(460, 500)
    release.pressed = false
    Input.parse_input_event(release)
    yield(self, "idle_frame")

    # Touches in the HUD/footer zones and while a panel is open must not pan the world.
    game.camera_x = 200.0
    game.position.x = -game.camera_x
    touch = InputEventScreenTouch.new()
    touch.position = Vector2(360, 100)
    touch.pressed = true
    Input.parse_input_event(touch)
    yield(self, "idle_frame")
    _expect(not game.camera_dragging, "touch in HUD zone must not start camera drag")

    game.shop_panel.visible = true
    touch = InputEventScreenTouch.new()
    touch.position = Vector2(360, 500)
    touch.pressed = true
    Input.parse_input_event(touch)
    yield(self, "idle_frame")
    _expect(not game.camera_dragging, "touch while a panel is open must not start camera drag")
    drag = InputEventScreenDrag.new()
    drag.position = Vector2(260, 500)
    drag.relative = Vector2(-100, 0)
    Input.parse_input_event(drag)
    yield(self, "idle_frame")
    _expect(is_equal_approx(game.camera_x, 200.0), "camera must not move while a panel is open")
    game._close_panels()
