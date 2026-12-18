extends SceneTree

var failures = 0

func _init():
    call_deferred("_run")

func _expect(condition, message):
    if not condition:
        failures += 1
        push_error("PANEL_CLOSE_TEST_FAILED: " + message)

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

    var panel_names = [
        "shop_panel",
        "build_panel",
        "upgrade_panel",
        "rebirth_panel",
        "robot_upgrade_panel"
    ]

    # Verify the × button exists on every panel, is visible when its panel
    # opens, and its pressed signal actually closes all panels.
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

        # Emit the real pressed signal and verify every panel is hidden.
        close_button.emit_signal("pressed")
        for other_name in panel_names:
            var other_panel = game.get(other_name)
            _expect(not other_panel.visible, "× on " + panel_name + " must close " + other_name)

    game.queue_free()
    yield(self, "idle_frame")

    if failures > 0:
        push_error("PANEL_CLOSE_TESTS_FAILED count=%d" % failures)
        quit(1)
        return

    print("PANEL_CLOSE_BUTTON_TESTS_OK")
    quit(0)
