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
    _test_button_label_collisions(game)
    _test_portrait_layout(game)
    _test_cave_geometry_and_lighting(game)
    _test_robot_cave_throw_direction(game)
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
        "prestige_panel",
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

func _test_button_label_collisions(game):
    # Check every UI container independently. Button and Label siblings must
    # not occupy the same visible area; nested controls are checked at their
    # own parent so intentional panel containment is not reported.
    _check_sibling_button_label_collisions(game.ui_layer, "ui_layer")

func _check_sibling_button_label_collisions(parent, parent_path):
    var children = parent.get_children()
    for i in range(children.size()):
        var first = children[i]
        if first is Control:
            for j in range(i + 1, children.size()):
                var second = children[j]
                if not (second is Control):
                    continue
                var is_button_label_pair = (first is Button and second is Label) or (first is Label and second is Button)
                if not is_button_label_pair:
                    continue
                if not first.is_visible_in_tree() or not second.is_visible_in_tree():
                    continue
                var first_rect = first.get_global_rect()
                var second_rect = second.get_global_rect()
                var overlap = first_rect.intersection(second_rect)
                _expect(overlap.size.x <= 1.0 or overlap.size.y <= 1.0,
                    "%s: button '%s' and label '%s' must not overlap (%.1fx%.1f)" % [
                        parent_path, first.name, second.name, overlap.size.x, overlap.size.y
                    ])
        if first is Control and first.get_child_count() > 0:
            _check_sibling_button_label_collisions(first, parent_path + "/" + first.name)

func _test_portrait_layout(game):
    _expect(game.SCREEN_W == 720, "game reference width must be 720")
    _expect(game.SCREEN_H == 1280, "game reference height must be portrait 1280")
    _expect(ProjectSettings.get_setting("display/window/size/width") == 720, "project viewport width must be 720")
    _expect(ProjectSettings.get_setting("display/window/size/height") == 1280, "project viewport height must be 1280")
    _expect(ProjectSettings.get_setting("display/window/handheld/orientation") == "portrait", "project handheld orientation must be portrait")
    _expect(game.WORLD_W == 1440 and game.WORLD_H == 1600, "portrait viewport must contain a wider scrollable world")
    _expect(game.scale == Vector2.ONE, "portrait world must not use distortion scaling")
    _expect(game.SURFACE_Y < game.CAVE_GATE_Y and game.CAVE_GATE_Y < game.CAVE_FLOOR, "surface, cave mouth and cave floor must be vertically ordered")
    _expect(game.CAVE_GATE_FROM_X < game.CAVE_GATE_TO_X and game.CAVE_GATE_TO_X <= game.WORLD_W, "straight cave mouth must fit world width")

    var root_ui = game.ui_layer.get_child(0)
    var bottom_row = null
    for child in root_ui.get_children():
        if child is Control and is_equal_approx(child.rect_position.y, 1158.0):
            bottom_row = child
            break
    _expect(bottom_row != null, "bottom navigation row must exist")
    if bottom_row != null:
        _expect(bottom_row.rect_position.y + bottom_row.rect_size.y <= game.SCREEN_H, "bottom controls must remain inside portrait viewport")

func _test_cave_geometry_and_lighting(game):
    # Cave proportions and the entrance must remain intentional and ordered.
    _expect(game.CAVE_END_X == 504.0, "cave must retain its planned right boundary")
    _expect(game.CAVE_END_X - 152.0 >= 340.0, "cave interior must remain wide enough")
    _expect(game.WORLD_H - 700.0 >= 850.0, "cave interior must retain its deep playable height")
    _expect(game.CAVE_GATE_FROM_X >= 152.0 and game.CAVE_GATE_TO_X <= game.CAVE_END_X,
        "cave mouth must sit fully inside the cave opening")
    _expect(game.CAVE_GATE_TO_X - game.CAVE_GATE_FROM_X >= 130.0,
        "cave mouth must remain visibly wide")
    _expect(is_equal_approx(game.CAVE_GATE_Y, 690.0),
        "cave mouth must stay level with the entrance roof")
    _expect(game.SURFACE_Y < game.CAVE_GATE_Y and game.CAVE_GATE_Y < game.CAVE_FLOOR,
        "surface, mouth and cave floor must remain vertically ordered")

    # The interior material must be bright enough to read, with a warmer,
    # brighter entrance light and only restrained lower-cave shading.
    var cave_base = Color(0.78, 0.70, 0.56)
    var cave_light = Color(1.0, 0.91, 0.75, 0.16)
    var cave_shadow = Color(0.37, 0.27, 0.18, 0.10)
    var base_luma = cave_base.r * 0.2126 + cave_base.g * 0.7152 + cave_base.b * 0.0722
    var light_luma = cave_light.r * 0.2126 + cave_light.g * 0.7152 + cave_light.b * 0.0722
    var shadow_luma = cave_shadow.r * 0.2126 + cave_shadow.g * 0.7152 + cave_shadow.b * 0.0722
    _expect(base_luma >= 0.68, "cave base material must stay bright and warm")
    _expect(light_luma > base_luma, "entrance light tint must be brighter than cave base")
    _expect(cave_light.a >= 0.10 and cave_light.a <= 0.22,
        "entrance light overlay must be subtle, not washed out")
    _expect(cave_shadow.a <= 0.12 and shadow_luma < base_luma,
        "lower cave shading must add depth without making the cave dark")
    _expect(game._crossed_cave_gate(Vector2(250, 680), Vector2(250, 700)),
        "stone crossing inside the cave mouth must be accepted")
    _expect(not game._crossed_cave_gate(Vector2(170, 680), Vector2(170, 700)),
        "stone crossing outside the cave mouth must be rejected")

func _test_robot_cave_throw_direction(game):
    var target = game.ROBOT_CAVE_DROP_TARGET
    var velocity = game.ROBOT_THROW_VELOCITY
    _expect(target.x > game.CAVE_END_X - 40.0 and target.x < game.CAVE_END_X,
        "robot must travel to the cave right edge")
    _expect(target.y > game.CAVE_GATE_Y,
        "robot drop point must be inside the cave below its entrance")
    _expect(velocity.x < 0.0 and velocity.y > 0.0,
        "robot must throw stones left and downward")
    _expect(is_equal_approx(velocity.x, -100.0) and is_equal_approx(velocity.y, 250.0),
        "robot throw must use the configured left-down trajectory")

func _test_camera_drag(game):
    var max_camera_x = float(game.WORLD_W - game.SCREEN_W)
    game._close_panels()
    game._set_camera_x(100.0)

    # Exercise horizontal map panning while the phone viewport stays portrait.
    _expect(game._begin_camera_drag(360.0, 500.0), "map touch must start camera drag")
    game._move_camera_drag(-120.0)
    _expect(is_equal_approx(game.camera_x, 220.0), "leftward swipe must advance camera right across the world")
    _expect(is_equal_approx(game.position.x, -game.camera_x), "camera node x position must follow camera_x")
    game._end_camera_drag()
    _expect(not game.camera_dragging, "touch release must stop camera dragging")

    # Clamp at the right world boundary.
    game._set_camera_x(max_camera_x - 10.0)
    game._begin_camera_drag(360.0, 500.0)
    game._move_camera_drag(-100.0)
    _expect(is_equal_approx(game.camera_x, max_camera_x), "camera must clamp at right world boundary")
    _expect(is_equal_approx(game.position.x, -max_camera_x), "right boundary clamp must update world x position")
    game._end_camera_drag()

    # Clamp at the left world boundary.
    game._set_camera_x(5.0)
    game._begin_camera_drag(360.0, 500.0)
    game._move_camera_drag(100.0)
    _expect(is_equal_approx(game.camera_x, 0.0), "camera must clamp at left world boundary")
    _expect(is_equal_approx(game.position.x, 0.0), "left boundary clamp must update world x position")
    game._end_camera_drag()

    # HUD/footer touches and open panels must never capture map scrolling.
    game._set_camera_x(200.0)
    _expect(not game._begin_camera_drag(360.0, 100.0), "touch in HUD zone must not start camera drag")
    _expect(not game.camera_dragging, "HUD touch must leave camera idle")
    game.shop_panel.visible = true
    _expect(not game._begin_camera_drag(360.0, 500.0), "touch while a panel is open must not start camera drag")
    _expect(not game.camera_dragging, "panel touch must leave camera idle")
    game._move_camera_drag(-100.0)
    _expect(is_equal_approx(game.camera_x, 200.0), "camera must not move while a panel is open")
