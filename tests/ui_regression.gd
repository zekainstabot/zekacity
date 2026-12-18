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

    # Guard the portrait-first layout contract.
    _expect(game.SCREEN_W == 720, "UI reference width remains 720")
    _expect(game.SCREEN_H == 1280, "UI reference height remains portrait 1280")
    _expect(is_equal_approx(game.scale.y, game.WORLD_Y_SCALE), "world portrait scaling is initialized")

    # Every shared panel must have its own top-right close button wired to
    # the common close handler. Test the actual signal connection, not only
    # the existence of a decorative button.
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

        _expect(close_button != null, panel_name + " must contain a visible close control")
        if close_button == null:
            continue

        _expect(close_button.rect_position == Vector2(438, 8), panel_name + " close control must stay at the top-right")
        _expect(close_button.rect_size == Vector2(48, 42), panel_name + " close control must keep a usable hit area")

        # Keep all panels closed, open this one, then fire the real button signal.
        game._close_panels()
        panel.visible = true
        _expect(panel.visible, panel_name + " can be shown before close test")
        close_button.emit_signal("pressed")

        for other_name in panel_names:
            var other_panel = game.get(other_name)
            _expect(not other_panel.visible, "closing " + panel_name + " must hide " + other_name)

    game.queue_free()
    yield(self, "idle_frame")

    if failures > 0:
        push_error("UI_REGRESSION_TESTS_FAILED count=%d" % failures)
        quit(1)
        return

    print("UI_PANEL_CLOSE_AND_PORTRAIT_TESTS_OK")
    quit(0)
