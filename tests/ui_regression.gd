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
    _test_all_button_connections(game)
    yield(self, "idle_frame")
    _test_panel_navigation(game)
    _test_prestige_chamber(game)
    _test_button_label_collisions(game)
    _test_portrait_layout(game)
    _test_cave_geometry_and_lighting(game)
    _test_robot_cave_throw_direction(game)
    _test_rock_delivery_reward_popup(game)
    _test_spawner_ground_button_confirmation(game)
    _test_spawner_production_rate_and_rock_cap(game)
    _test_spawner_outlet_alignment(game)
    _test_camera_drag(game)
    _test_primary_button_actions(game)
    _test_button_affordability_visual_states(game)
    _test_bottom_navigation_appearance(game)
    _test_resource_hud_labels(game)
    _test_save_restore(game)

    game.queue_free()
    yield(self, "idle_frame")
    var save_file = File.new()
    if save_file.file_exists("user://zekacity_save.json"):
        var save_dir = Directory.new()
        save_dir.remove("user://zekacity_save.json")

    if failures > 0:
        push_error("UI_REGRESSION_TESTS_FAILED count=%d" % failures)
        quit(1)
        return

    print("UI_PANEL_CLOSE_PORTRAIT_CAMERA_TESTS_OK")
    quit(0)

func _test_bottom_navigation_appearance(game):
    var expected_labels = ["Shop", "Robots", "Build", "Prestige", "Locked"]
    var expected_icon_paths = [
        "res://assets/icons/shop.svg",
        "res://assets/icons/robots.svg",
        "res://assets/icons/build.svg",
        "res://assets/icons/prestige.svg",
        "res://assets/icons/locked.svg"
    ]
    var buttons = game.bottom_navigation_buttons
    _expect(buttons.size() == 5, "bottom navigation must contain exactly five buttons")
    if buttons.size() != 5:
        return
    for i in range(buttons.size()):
        var button = buttons[i]
        var icon_texture = null
        var caption_label = null
        for child in button.get_children():
            if child is TextureRect:
                icon_texture = child
            elif child is Label and child.text == expected_labels[i]:
                caption_label = child
        _expect(button.text == "", "bottom navigation button %d must use stacked labels" % i)
        _expect(caption_label != null, "bottom navigation caption %s must exist" % expected_labels[i])
        _expect(icon_texture != null, "bottom navigation button %s must have a dedicated image icon" % expected_labels[i])
        if icon_texture != null:
            _expect(icon_texture.texture != null, "bottom navigation icon resource must load: %s" % expected_icon_paths[i])
            _expect(icon_texture.rect_size.x == 28.0 and icon_texture.rect_size.y == 28.0,
                "bottom navigation icon must use a compact 24px display area")
        if caption_label != null:
            _expect(caption_label.rect_size.x >= button.rect_size.x - 12.0, "navigation caption must use nearly the full button width")
            if icon_texture != null:
                _expect(icon_texture.rect_position.y + icon_texture.rect_size.y < caption_label.rect_position.y,
                    "navigation icon and caption must have a clear vertical gap")
            _expect(caption_label.rect_position.y >= 54.0 and caption_label.rect_size.y >= 28.0,
                "navigation caption must stay in its own lower text area")
        _expect(button.clip_text, "bottom navigation labels must never wrap")
        var normal_style = button.get_stylebox("normal")
        _expect(normal_style is StyleBoxFlat, "bottom navigation button %s must use a custom cream style" % expected_labels[i])
        if normal_style is StyleBoxFlat:
            _expect(normal_style.bg_color.r > 0.78 and normal_style.bg_color.g > 0.70 and normal_style.bg_color.b > 0.55,
                "bottom navigation button %s must use a cream background" % expected_labels[i])
    _expect(buttons[4].disabled, "the fifth bottom navigation button must remain locked")

func _test_save_restore(game):
    game.currency_stone = 987.5
    game.zeka_coins = 64
    game.spawner_built = true
    game.spawner_upgrade_level = 3
    game.robot_speed_upgrade_level = 4
    game.robot_rock_value_upgrade_level = 5
    game.robot_rest_upgrade_level = 6
    game.robot_capacity_upgrade_level = 2
    game.capacity = 9
    game.total_delivered = 4321
    game.prestige_count = 2
    game.spawner_position = Vector2(612.0, 418.0)
    game.robots = [{
        "pos": Vector2(123.0, 456.0),
        "state": "idle",
        "target": -1,
        "carried": false,
        "wait": 1.25,
        "resting": true,
        "facing": -1.0
    }]
    game.ground_rocks = [{
        "pos": Vector2(222.0, 333.0),
        "vel": Vector2(4.0, -2.0),
        "radius": 9.0,
        "reserved_by": -1
    }]
    _expect(game._save_game(), "autosave must write the local save file")
    game.currency_stone = 1.0
    game.zeka_coins = 0
    game.spawner_built = false
    game.robots.clear()
    game.ground_rocks.clear()
    _expect(game._load_game(), "saved game must load successfully")
    _expect(is_equal_approx(game.currency_stone, 987.5), "save must restore stone currency")
    _expect(game.zeka_coins == 64, "save must restore Zeka Coins")
    _expect(game.spawner_built and game.spawner_upgrade_level == 3, "save must restore the Spawner and its upgrades")
    _expect(game.robot_speed_upgrade_level == 4 and game.robot_rock_value_upgrade_level == 5 and game.robot_rest_upgrade_level == 6,
        "save must restore all shared robot upgrades")
    _expect(game.robot_capacity_upgrade_level == 2 and game.capacity == 9, "save must restore robot capacity progression")
    _expect(game.total_delivered == 4321 and game.prestige_count == 2, "save must restore delivery and Prestige progress")
    _expect(game.spawner_position == Vector2(612.0, 418.0), "save must restore the building position")
    _expect(game.robots.size() == 1 and game.robots[0]["pos"] == Vector2(123.0, 456.0),
        "save must restore robot state and Vector2 position")
    _expect(game.ground_rocks.size() == 1 and game.ground_rocks[0]["pos"] == Vector2(222.0, 333.0),
        "save must restore loose rocks and Vector2 position")

func _test_resource_hud_labels(game):
    _expect(game.stone_counter_label.rect_position.y >= game.HUD_SAFE_TOP,
        "Stone counter must respect the top safe area")
    _expect(game.zeka_counter_label.rect_position.y >= game.HUD_SAFE_TOP,
        "Zeka counter must respect the top safe area")
    _expect(game.prestige_counter_label.rect_position.y >= game.HUD_SAFE_TOP,
        "Prestige counter must respect the top safe area")
    _expect(game.level_bar_background.rect_position.y >= game.HUD_SAFE_TOP,
        "Level bar must respect the top safe area")
    _expect(game.hint_label.rect_position.y >= game.HUD_SAFE_TOP,
        "Hint text must respect the top safe area")
    game.currency_stone = 123.0
    game.zeka_coins = 45
    game.prestige_count = 2
    game._refresh_ui()
    _expect(game.stone_counter_label.text == "S  STONE: 123",
        "stone HUD must retain its label and visible icon marker after refresh")
    _expect(game.zeka_counter_label.text == "Z  ZEKA: 45",
        "Zeka HUD must retain its label and visible icon marker after refresh")
    _expect(game.prestige_counter_label.text == "P  PRESTIGE: 2",
        "Prestige HUD must retain its label and visible icon marker after refresh")
    game.currency_stone = float(game.STARTING_CURRENCY)
    game.zeka_coins = 0
    game.prestige_count = 0
    game._refresh_ui()

func _test_panel_close_buttons(game):
    var panel_names = [
        "shop_panel",
        "premium_shop_panel",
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

func _test_prestige_chamber(game):
    game.total_delivered = 250
    game.prestige_count = 0
    game._open_prestige()
    _expect(game.prestige_panel.visible, "Prestige button must open the Prestige Chamber before the milestone")
    _expect(game.prestige_status_label.text.find("ASCENSION IN PROGRESS") >= 0, "Prestige Chamber must show the current era status")
    _expect(game.prestige_reward_label.text == "+20 ZEKA COINS", "Prestige Chamber must preview the next permanent reward")
    _expect(game.prestige_confirm_button.disabled, "Prestige action must remain locked before the milestone")
    _expect(game.prestige_progress_fill.rect_size.x > 0.0, "Prestige Chamber must visualize current progress")
    _expect(game.prestige_confirm_button.disabled, "Prestige confirmation must stay locked before the required milestone")
    game.total_delivered = 500
    game._refresh_prestige_panel()
    _expect(not game.prestige_confirm_button.disabled, "Prestige confirmation must unlock at the exact milestone")
    game.prestige_confirm_button.emit_signal("pressed")
    _expect(game.prestige_confirmation_dialog.visible, "Prestige must require a separate confirmation dialog")
    _expect(game.prestige_count == 0, "Opening confirmation must not execute Prestige immediately")
    game.prestige_confirmation_dialog.hide()
    game._close_panels()
    game.total_delivered = 0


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
    _expect(game.SURFACE_Y < game.CAVE_ROOF_Y and game.CAVE_ROOF_Y < game.CAVE_FLOOR, "cave must sit below the surface with a solid roof")
    _expect(game.CAVE_START_X == 48.0 and game.CAVE_END_X == 478.0, "cave must start at the far left and extend about six finger widths")
    _expect(game.CAVE_MOUTH_BOTTOM_Y - game.CAVE_MOUTH_TOP_Y == 196.0 and game.CAVE_MOUTH_WIDTH == 80.0, "cave mouth must keep its original height and use an 80px horizontal opening")
    _expect(game.CAVE_FLOOR - game.CAVE_ROOF_Y == 160.0, "cave chamber must be about two to three finger heights")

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
    var sky_top = game.SKY_TOP_COLOR
    var sky_horizon = game.SKY_HORIZON_COLOR
    _expect(sky_top.b > sky_top.r and sky_top.b > sky_top.g,
        "sky must use a natural blue palette, not green")
    _expect(sky_horizon.b > sky_horizon.r and sky_horizon.b > sky_horizon.g,
        "sky near the horizon must remain blue and softly lit")
    var draw_code = game.get_script().source_code
    _expect(draw_code.find("Rect2(0, 410, WORLD_W, SURFACE_Y - 410.0)") >= 0,
        "green foreground must begin below the blue sky and distant ridge")
    _expect(draw_code.find("Color(0.39, 0.57, 0.68, 0.76)") >= 0,
        "distant horizon must use a blue-grey ridge, not green sky")
    var aperture_draw_index = draw_code.find("draw_rect(aperture_rect, Color(0.12, 0.14, 0.15, 1.0), true)")
    var cave_decor_index = draw_code.find("for pebble in [Vector2(70, 786)")
    _expect(aperture_draw_index > cave_decor_index and aperture_draw_index >= 0,
        "dark rectangular cave aperture must be drawn after chamber decorations so it stays visibly open")
    _expect(draw_code.find("draw_line(Vector2(CAVE_MOUTH_WIDTH - 3.0") > aperture_draw_index,
        "cave opening must have a visible inner depth edge")
    _expect(abs(game.CAVE_MOUTH_TOP_Y - game.SURFACE_Y) <= 3.0,
        "dark cave opening must meet the ground-surface line")
    _expect(draw_code.find("draw_set_transform(Vector2(CAVE_START_X, 0.0)") >= 0 and draw_code.find("_build_cave_outline()") >= 0,
        "surface entrance must connect to the underground chamber through a sloping tunnel")
    var cave = game.CAVE_INTERIOR_COLOR
    var entrance_light = game.CAVE_LIGHT_COLOR
    var roof_line = game.CAVE_ROOF_LINE_COLOR
    var soil = game.GROUND_SOIL_COLOR
    _expect(cave.r < soil.r and cave.g < soil.g and cave.b < soil.b,
        "cave hollow must be visibly darker than the surrounding soil")
    _expect(entrance_light.a <= 0.25,
        "cave entrance bounce light must remain subtle")
    _expect(roof_line.r > 0.65 and roof_line.g > 0.65 and roof_line.b > 0.65,
        "cave roof contour must be clearly visible in light grey or white")
    _expect(game.SURFACE_Y < game.CAVE_ROOF_Y,
        "solid soil must remain between the surface and cave roof")
    _expect(game.cave_roof_points.size() >= 18,
        "cave soil collision must use the detailed physical roof contour")
    _expect(game._cave_roof_y(48.0) < game._cave_roof_y(246.0),
        "sloped entrance soil must physically block objects along the visible roof")
    _expect(game._cave_roof_y(246.0) > game._cave_roof_y(478.0),
        "underground chamber ceiling collision must follow the uneven rock profile")
    _expect(game.cave_floor_points.size() >= 15 and game._cave_floor_y(48.0) > game._cave_roof_y(48.0),
        "entrance floor collision must follow the visible lower cave wall")
    var robot_body = game.ROBOT_BODY_COLOR
    var soil_color = game.GROUND_SOIL_COLOR
    _expect(abs(robot_body.r - soil_color.r) + abs(robot_body.g - soil_color.g) + abs(robot_body.b - soil_color.b) > 0.35,
        "robot body must have clear color contrast against the soil")
    _expect(game.CAVE_ROOF_Y < game.CAVE_FLOOR and game.CAVE_FLOOR < game.WORLD_H,
        "cave floor must remain inside the underground world")
    _expect(game.CAVE_START_X == 48.0,
        "cave mouth must keep a visible 48px gap from the phone edge")
    _expect(game.CAVE_END_X == 478.0,
        "cave chamber must extend about six finger widths")
    _expect(game.CAVE_MOUTH_BOTTOM_Y - game.CAVE_MOUTH_TOP_Y == 196.0 and game.CAVE_MOUTH_WIDTH == 80.0 and game.CAVE_MOUTH_END_X == 128.0,
        "cave mouth must retain 196px height and 80px width")
    _expect(game.CAVE_FLOOR - game.CAVE_ROOF_Y == 160.0,
        "cave chamber must remain about two to three finger heights")
    _expect(is_equal_approx(game.CAVE_MOUTH_TOP_Y, 478.0) and is_equal_approx(game.CAVE_MOUTH_BOTTOM_Y, game._cave_floor_y(48.0)),
        "delivery gate must match the full visible vertical cave aperture")
    var cave_source = game.get_script().source_code
    _expect(game.cave_roof_points.size() >= 18 and game.cave_floor_points.size() >= 15,
        "steep entrance shaft must curve naturally into the underground chamber")
    _expect(game._cave_roof_y(72.0) > game._cave_roof_y(48.0) + 35.0,
        "cave entrance must descend steeply near the left edge before curving into the chamber")
    _expect(game.ROBOT_CAVE_DROP_TARGET.x > 0.0 and game.ROBOT_CAVE_DROP_TARGET.x < game.CAVE_END_X,
        "robot must throw from inside the cave chamber")
    # Only a right-to-left world crossing through the small vertical mouth is accepted.
    _expect(game._crossed_cave_gate(Vector2(60, 510), Vector2(40, 510)),
        "stone crossing the left-edge mouth within its 196px height must be accepted")
    _expect(not game._crossed_cave_gate(Vector2(60, 460), Vector2(40, 460)),
        "stone crossing above the mouth must be rejected")
    _expect(game._crossed_cave_gate(Vector2(60, 650), Vector2(40, 650)),
        "stone crossing through the lower part of the visible mouth must be accepted")
    _expect(not game._crossed_cave_gate(Vector2(60, 700), Vector2(40, 700)),
        "stone crossing below the visible cave opening must be rejected")
    _expect(not game._crossed_cave_gate(Vector2(60, 510), Vector2(52, 510)),
        "stone moving away from the mouth must be rejected")

func _test_robot_cave_throw_direction(game):
    var target = game.ROBOT_CAVE_DROP_TARGET
    var velocity = game.ROBOT_THROW_VELOCITY
    _expect(target.x >= 100.0 and target.x <= 180.0,
        "robot must travel near the closed right side of the cave")
    _expect(target.y >= game.SURFACE_Y - 40.0 and target.y < game.SURFACE_Y,
        "robot must stand on the cave floor before throwing")
    _expect(velocity.x < 0.0 and velocity.y < 0.0,
        "robot must throw stones left and upward through the surface-level cave mouth")
    _expect(is_equal_approx(velocity.x, -240.0) and is_equal_approx(velocity.y, -40.0),
        "robot throw must reach the ground-surface entrance from the cave floor")

func _test_robot_vintage_visual_palette(game):
    var enamel = game.ROBOT_ENAMEL_COLOR
    var body = game.ROBOT_BODY_COLOR
    var brass = game.ROBOT_BRASS_COLOR
    _expect(enamel.r > enamel.b and enamel.g > enamel.b,
        "robot enamel must use a warm aged-ivory palette")
    _expect(body.r > body.g and body.g > body.b,
        "robot body must use warm painted tin rather than a modern teal shell")
    _expect(brass.r > brass.g and brass.g > brass.b,
        "robot details must use muted brass accents")
    _expect(game.ROBOT_ENAMEL_LIGHT.r > enamel.r,
        "robot enamel must include a lighter highlight for dimensional paint")

func _test_rock_delivery_reward_popup(game):
    game.currency_stone = 10.0
    game.total_delivered = 0
    game.reward_popups.clear()
    var start = Vector2(53.0, 610.0)
    game.flying_rocks = [{
        "pos": start,
        "vel": Vector2(-100.0, 0.0),
        "radius": game.ROCK_RADIUS,
        "accepted": false,
        "settled": false
    }]
    game._process_flying_rocks(0.05)
    _expect(is_equal_approx(game.currency_stone, 10.0 + game._robot_rock_value()),
        "stone must award its value when thrown stone enters through the narrow left-edge cave mouth")
    _expect(game.total_delivered == 1, "each accepted stone must count as one delivery")
    _expect(game.reward_popups.size() == 1, "a delivery must create one floating reward amount")
    if game.reward_popups.size() == 1:
        var popup_data = game.reward_popups[0]
        var popup = popup_data["node"]
        _expect(popup.text == "+%.2f" % game._robot_rock_value(),
            "floating reward must display the exact earned stone amount")
        _expect(is_equal_approx(popup_data["remaining"], 0.65),
            "floating reward must remain visible briefly")
        var original_y = popup.rect_position.y
        game._process_reward_popups(0.10)
        _expect(popup.rect_position.y < original_y,
            "floating reward must drift upward above the delivered stone")
        _expect(popup.modulate.a < 1.0,
            "floating reward must fade while visible")

func _test_spawner_outlet_alignment(game):
    var outlet = game._spawner_outlet_position()
    _expect(outlet == game.spawner_position + Vector2(58.0, 20.0),
        "spawner rock origin must be attached to the visible chute mouth")
    _expect(game.get_script().source_code.find("_spawner_outlet_position()") >= 0,
        "spawner must use the shared outlet-position helper")
    var source = game.get_script().source_code
    _expect(source.find('"pos": _spawner_outlet_position()') >= 0,
        "newly spawned stones must originate at the visible chute outlet")
    var building_start = source.find("func _draw_building(")
    var building_end = source.find("func _spawner_outlet_position()", building_start)
    var building_code = source.substr(building_start, building_end - building_start)
    _expect(building_code.find('if label_text == "Stone Spawner":') >= 0,
        "the visible gravity chute must be exclusive to the Stone Spawner")

func _test_spawner_production_rate_and_rock_cap(game):
    _expect(is_equal_approx(game._spawner_interval(), 7.0),
        "spawner must start with a seven-second production interval")
    game.spawner_upgrade_level = 1
    _expect(is_equal_approx(game._spawner_interval(), 6.98),
        "each spawner upgrade must reduce interval by 0.02 seconds")
    game.spawner_upgrade_level = 16
    _expect(is_equal_approx(game._spawner_interval(), 6.68),
        "sixteen upgrades must reduce the interval by 0.32 seconds")
    game.spawner_upgrade_level = 300
    _expect(is_equal_approx(game._spawner_interval(), 1.0),
        "spawner interval must stop at one second after enough upgrades")

    game.spawner_upgrade_level = 0
    game.spawner_assigned_robots = 1
    _expect(is_equal_approx(game._spawner_interval(), 5.84),
        "one assigned robot must compound production speed by 20 percent")
    game.spawner_assigned_robots = 2
    _expect(is_equal_approx(game._spawner_interval(), 4.87),
        "two assigned robots must compound the 20 percent speed bonus")
    game.spawner_assigned_robots = 0
    _expect(is_equal_approx(game._round_up_two_decimals(1.231), 1.24),
        "values beyond two decimal places must round upward")
    _expect(is_equal_approx(game._round_up_two_decimals(1.23), 1.23),
        "values with two decimal places must remain unchanged")

    game.spawner_upgrade_level = 300
    game.spawner_assigned_robots = 5
    _expect(is_equal_approx(game._spawner_interval(), 1.0),
        "robot bonuses must never reduce the interval below one second")
    game.spawner_upgrade_level = 0
    game.spawner_assigned_robots = 0

    game.spawner_built = true
    game.ground_rocks.clear()
    game.spawner_falling_rocks.clear()
    for i in range(game.MAX_GROUND_ROCKS):
        game.ground_rocks.append({"pos": Vector2(430, 460), "radius": game.ROCK_RADIUS,
            "vel": Vector2.ZERO, "rotation": 0.0, "reserved_by": -1})
    game.spawner_timer = 0.0
    game._process_spawner(1.0)
    _expect(game.spawner_falling_rocks.empty(),
        "spawner must stop creating stones at the world-rock cap")
    game.ground_rocks.pop_back()
    game.spawner_timer = 0.0
    game._process_spawner(0.01)
    _expect(game.spawner_falling_rocks.size() == 1,
        "spawner must resume after a robot clears one stone slot")
    game.spawner_built = false
    game.ground_rocks.clear()
    game.spawner_falling_rocks.clear()

func _test_spawner_ground_button_confirmation(game):
    var site_button = game.spawner_site_button
    _expect(site_button != null and is_instance_valid(site_button),
        "stone spawner site must use a real ground button")
    if site_button == null or not is_instance_valid(site_button):
        return
    _expect(site_button.text.find("🔨") >= 0 and site_button.text.find("%d 🪨" % game.SPAWNER_BUILD_COST) >= 0,
        "ground button must display the hammer icon and 10-stone construction price")
    _expect(site_button.rect_size.x < 150.0 and site_button.rect_size.y < 65.0,
        "ground construction button must not be a large rectangular building placeholder")
    var starting_currency = game.currency_stone
    game.spawner_built = false
    game.build_mode = false
    game.currency_stone = game.SPAWNER_BUILD_COST
    game._request_build_spawner()
    _expect(game.spawner_built,
        "construction site must build directly while Build mode is off")
    game.spawner_built = false
    game.currency_stone = game.SPAWNER_BUILD_COST - 1
    game.currency_stone = game.SPAWNER_BUILD_COST - 1
    game._refresh_ui()
    _expect(site_button.modulate == Color(0.52, 0.54, 0.56, 1.0),
        "construction site must be gray when the player cannot afford it")
    game._request_build_spawner()
    _expect(not game.spawner_built and game.hint_label.text.find("need") >= 0,
        "insufficient stones must show a clear warning and block construction")
    game.currency_stone = starting_currency
    game._refresh_ui()
    game._request_build_spawner()
    _expect(game.spawner_built,
        "tapping the ground construction button with enough stones must build the Spawner")
    _expect(is_equal_approx(game.currency_stone, starting_currency - game.SPAWNER_BUILD_COST),
        "one-tap construction must deduct exactly 10 stones")
    _expect(not game.spawner_site_button.visible,
        "ground build button must disappear after construction")
    game.spawner_built = false
    game.currency_stone = starting_currency
    game._refresh_ui()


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


func _test_all_button_connections(game):
    var root_ui = game.ui_layer.get_child(0)
    var result = _check_button_connections_recursive(root_ui, game, "root_ui")
    _expect(result.button_count > 0, "UI must contain interactive buttons")
    _expect(result.unconnected_count == 0,
        "every UI button must have a pressed handler connected to the game")

func _check_button_connections_recursive(parent, game, parent_path):
    var result = {"button_count": 0, "unconnected_count": 0}
    for child in parent.get_children():
        if child is Button:
            result.button_count += 1
            var connected = false
            for connection in child.get_signal_connection_list("pressed"):
                var target = connection.get("target")
                var method = connection.get("method")
                if is_instance_valid(target) and target.has_method(method):
                    connected = true
                    break
            if not connected:
                result.unconnected_count += 1
                _expect(false, "%s/%s must connect to a valid game action" % [parent_path, child.name])
        if child is Control and child.get_child_count() > 0:
            var nested = _check_button_connections_recursive(child, game, parent_path + "/" + child.name)
            result.button_count += nested.button_count
            result.unconnected_count += nested.unconnected_count
    return result

func _test_panel_navigation(game):
    var bottom_nav = game.build_button.get_parent()
    var shop_nav_button = null
    for nav_child in bottom_nav.get_children():
        if nav_child is Button and nav_child == game.bottom_navigation_buttons[0]:
            shop_nav_button = nav_child
            break
    _expect(shop_nav_button != null, "Shop navigation button must exist")
    if shop_nav_button != null:
        shop_nav_button.emit_signal("pressed")
    _expect(game.premium_shop_panel.visible, "Shop navigation must open Premium Shop")
    _expect(game._any_panel_open(), "open Premium Shop must block map drag")
    game._close_panels()

    game._handle_world_tap(Vector2(350.0, 400.0))
    _expect(game.shop_panel.visible, "robot workshop world tap must open Buy Robots panel")
    game._close_panels()

    game.currency_stone = 20.0
    game.spawner_built = false
    game.build_mode = false
    var build_balance_before = game.currency_stone
    game.build_button.emit_signal("pressed")
    _expect(game.build_panel.visible, "Build navigation must open the building list")
    _expect(not game.spawner_built, "opening Build alone must not construct the Spawner")
    _expect(is_equal_approx(game.currency_stone, build_balance_before),
        "opening Build must not deduct stones")
    _expect(game.build_prestige_value_label.text == str(game.SPAWNER_prestige_REQUIREMENT),
        "building list must show Prestige requirement in its own box")
    _expect(game.build_stone_value_label.text == str(game.SPAWNER_BUILD_COST),
        "building list must show Stone requirement in its own box")
    game._close_panels()
    game.spawner_site_button.emit_signal("pressed")
    _expect(game.spawner_built, "tapping the construction site must construct the Spawner")
    _expect(is_equal_approx(game.currency_stone, build_balance_before - game.SPAWNER_BUILD_COST),
        "construction site must deduct exactly the displayed 10-stone cost")
    _expect(not game.spawner_site_button.visible,
        "the construction-site button must disappear after construction")
    _expect(not game.shop_panel.visible and not game.premium_shop_panel.visible,
        "Build action must leave the main world visible")
    game.spawner_built = false
    game.currency_stone = build_balance_before
    game._refresh_ui()

    game.total_delivered = game._level_cap_for_prestige(game.prestige_count)
    game._refresh_ui()
    game.prestige_button.emit_signal("pressed")
    _expect(game.prestige_panel.visible, "Prestige navigation must open Prestige Chamber when unlocked")
    game._close_panels()
    game.total_delivered = 0
    game._refresh_ui()

    game.spawner_built = true
    game._handle_world_tap(game.spawner_position)
    _expect(game.upgrade_panel.visible, "built Stone Spawner world tap must open its upgrade panel")
    game._close_panels()
    game.spawner_built = false
    game._refresh_ui()

    var all_panels = [
        game.shop_panel, game.premium_shop_panel, game.build_panel,
        game.upgrade_panel, game.prestige_panel, game.robot_upgrade_panel
    ]
    for panel in all_panels:
        _expect(panel != null and is_instance_valid(panel), "every declared panel must be instantiated")
        if panel != null and is_instance_valid(panel):
            _expect(not panel.visible, "panel navigation test must leave all panels closed")

func _test_primary_button_actions(game):
    # Each purchase action is exercised with test-only balances and then the
    # game state is restored so the remaining regression tests stay isolated.
    game.currency_stone = 1000.0
    game.zeka_coins = 1000
    game._refresh_ui()

    var old_robot_count = game.robots.size()
    game.robot_button.emit_signal("pressed")
    _expect(game.robots.size() == old_robot_count + 1, "Buy Robots button must purchase one robot")
    _expect(game.currency_stone < 1000.0, "robot purchase must deduct its stone price")

    var old_capacity = game.capacity
    game.robot_capacity_upgrade_button.emit_signal("pressed")
    _expect(game.capacity == old_capacity + game.ROBOT_CAPACITY_UPGRADE_STEP,
        "Robot Capacity button must increase capacity")
    _expect(game.zeka_coins < 1000, "Robot Capacity button must deduct Zeka Coins")

    var old_speed = game.robot_speed_upgrade_level
    game.robot_speed_upgrade_button.emit_signal("pressed")
    _expect(game.robot_speed_upgrade_level == old_speed + 1, "Speed upgrade button must increase its level")
    var old_value = game.robot_rock_value_upgrade_level
    game.robot_rock_value_upgrade_button.emit_signal("pressed")
    _expect(game.robot_rock_value_upgrade_level == old_value + 1, "Stone Value button must increase its level")
    var old_rest = game.robot_rest_upgrade_level
    game.robot_rest_upgrade_button.emit_signal("pressed")
    _expect(game.robot_rest_upgrade_level == old_rest + 1, "Rest upgrade button must increase its level")

    # A store offer is intentionally non-purchasable until billing is integrated.
    game._open_premium_shop()
    var offer_button = null
    for child in game.premium_shop_panel.get_children():
        if child is Button and child.text.find("COINS") >= 0:
            offer_button = child
            break
    _expect(offer_button != null, "Premium Shop must expose offer buttons")
    if offer_button != null:
        offer_button.emit_signal("pressed")
        _expect(game.hint_label.text.find("not active yet") >= 0,
            "Premium offer must clearly report that checkout is not active")
    game._close_panels()

    # The fixed construction-site button builds directly; Build mode is optional.
    game.currency_stone = 100.0
    game.spawner_built = false
    game.build_mode = false
    game.spawner_site_button.emit_signal("pressed")
    _expect(game.spawner_built, "construction-site button must build the Stone Spawner without Build mode")
    _expect(is_equal_approx(game.currency_stone, 90.0), "building the Spawner must deduct exactly 10 stones")

    # Exercise the Spawner's upgrade and robot assignment/removal controls.
    game.zeka_coins = 1000
    game._refresh_ui()
    var old_spawner_level = game.spawner_upgrade_level
    game.spawner_upgrade_button.emit_signal("pressed")
    _expect(game.spawner_upgrade_level == old_spawner_level + 1,
        "Spawner Upgrade button must increase its level")
    game._refresh_ui()
    var old_assigned = game.spawner_assigned_robots
    for i in range(game.robots.size()):
        var available_bot = game.robots[i]
        available_bot["state"] = "idle"
        available_bot["target"] = -1
        available_bot["carried"] = false
        game.robots[i] = available_bot
    game._refresh_ui()
    game.spawner_robot_button.emit_signal("pressed")
    _expect(game.spawner_assigned_robots == old_assigned + 1,
        "Assign Robot button must assign an available robot")
    game.spawner_remove_robot_button.emit_signal("pressed")
    _expect(game.spawner_assigned_robots == old_assigned,
        "Remove Robot button must return one assigned robot")

    # Locked controls must remain inert and disabled.
    var bottom = game.build_button.get_parent()
    var locked_button = game.bottom_navigation_buttons[4] if game.bottom_navigation_buttons.size() == 5 else null
    _expect(locked_button != null and locked_button.disabled,
        "future feature button must remain disabled")
    game._close_panels()


func _test_button_affordability_visual_states(game):
    # Robot speed: insufficient balance -> affordable -> purchase drains balance.
    game.robot_speed_upgrade_level = 0
    var speed_cost = game._robot_upgrade_price(game.ROBOT_SPEED_UPGRADE_BASE_COST, 0)
    game.currency_stone = speed_cost - 1
    game._refresh_ui()
    _expect(game.robot_speed_upgrade_button.disabled, "unaffordable Speed upgrade must be disabled")
    _expect(game.robot_speed_upgrade_button.modulate.r < 0.9, "unaffordable Speed upgrade must look muted")
    game.currency_stone = speed_cost
    game._refresh_ui()
    _expect(not game.robot_speed_upgrade_button.disabled, "exactly affordable Speed upgrade must be enabled")
    _expect(game.robot_speed_upgrade_button.modulate == Color(1, 1, 1, 1),
        "affordable Speed upgrade must restore its normal tint")
    game.robot_speed_upgrade_button.emit_signal("pressed")
    _expect(game.robot_speed_upgrade_level == 1, "affordable Speed click must apply exactly one upgrade")
    _expect(game.currency_stone < speed_cost, "Speed upgrade click must deduct its price")
    _expect(game.robot_speed_upgrade_button.disabled, "after spending below next price Speed must disable immediately")
    _expect(game.robot_speed_upgrade_button.modulate.r < 0.9,
        "after spending below next price Speed must immediately become muted")
    var speed_next_cost = game._robot_upgrade_price(game.ROBOT_SPEED_UPGRADE_BASE_COST, 1)
    game.currency_stone = speed_next_cost
    game._refresh_ui()
    _expect(not game.robot_speed_upgrade_button.disabled and game.robot_speed_upgrade_button.modulate == Color(1, 1, 1, 1),
        "earning enough stones again must restore Speed button appearance")

    # Robot purchase and capacity upgrade must follow both resource and cap conditions.
    game.robots.clear()
    game.capacity = game.STARTING_ROBOT_CAPACITY
    game.currency_stone = game._next_robot_cost() - 1
    game._refresh_ui()
    _expect(game.robot_button.disabled and game.robot_button.modulate.r < 0.9,
        "Buy Robot must be muted and disabled without enough stones")
    game.currency_stone = game._next_robot_cost()
    game._refresh_ui()
    _expect(not game.robot_button.disabled and game.robot_button.modulate == Color(1, 1, 1, 1),
        "Buy Robot must regain normal appearance at exact price")
    game.robot_button.emit_signal("pressed")
    _expect(game.robot_button.disabled, "Buy Robot must disable immediately when the purchase spends below the next cost")
    _expect(game.robot_button.modulate.r < 0.9, "Buy Robot must immediately show muted appearance after spending")

    game.zeka_coins = game._next_robot_capacity_upgrade_cost() - 1
    game._refresh_ui()
    _expect(game.robot_capacity_upgrade_button.disabled and game.robot_capacity_upgrade_button.modulate.r < 0.9,
        "capacity upgrade must be muted without enough Zeka Coins")
    game.zeka_coins = game._next_robot_capacity_upgrade_cost()
    game._refresh_ui()
    _expect(not game.robot_capacity_upgrade_button.disabled and game.robot_capacity_upgrade_button.modulate == Color(1, 1, 1, 1),
        "capacity upgrade must restore normal tint when affordable")
    game.robot_capacity_upgrade_button.emit_signal("pressed")
    _expect(game.robot_capacity_upgrade_button.disabled and game.robot_capacity_upgrade_button.modulate.r < 0.9,
        "capacity upgrade must immediately mute after its purchase consumes the balance")

    # Spawner controls must reflect built-state, available robots, assigned slots and currency.
    game.spawner_built = false
    game.zeka_coins = 10000
    game._refresh_ui()
    _expect(game.spawner_upgrade_button.disabled and game.spawner_upgrade_button.modulate.r < 0.9,
        "Spawner upgrade must remain muted until the building exists")
    game.spawner_built = true
    game.robots.clear()
    game.spawner_assigned_robots = 0
    game._refresh_ui()
    _expect(game.spawner_robot_button.disabled and game.spawner_robot_button.modulate.r < 0.9,
        "Assign Robot must be muted when no idle robot is available")
    _expect(game.spawner_remove_robot_button.disabled and game.spawner_remove_robot_button.modulate.r < 0.9,
        "Remove Robot must be muted when no robot is assigned")
    game.robots.append({"pos": Vector2(105,455), "state":"idle", "target":-1, "carried":false,
        "wait":0.0, "resting":false, "idle_since":0.0, "facing":-1.0})
    game._refresh_ui()
    _expect(not game.spawner_robot_button.disabled and game.spawner_robot_button.modulate == Color(1,1,1,1),
        "Assign Robot must become active when an idle robot exists")
    game.spawner_robot_button.emit_signal("pressed")
    _expect(game.spawner_remove_robot_button.disabled == false,
        "Remove Robot must become active immediately after assignment")
    _expect(game.spawner_robot_button.disabled,
        "Assign Robot must disable immediately when no idle robot remains")
    game.spawner_remove_robot_button.emit_signal("pressed")
    _expect(game.spawner_remove_robot_button.disabled,
        "Remove Robot must disable immediately after removing the last assigned robot")

    # Prestige: button tint and availability must track milestone changes both ways.
    game.total_delivered = 0
    game._refresh_ui()
    _expect(game.prestige_button.disabled and game.prestige_button.modulate.r < 0.9,
        "Prestige navigation must be muted before the era milestone")
    game.total_delivered = game._level_cap_for_prestige(game.prestige_count)
    game._refresh_ui()
    _expect(not game.prestige_button.disabled and game.prestige_button.modulate == Color(1,1,1,1),
        "Prestige navigation must regain normal tint at the milestone")

    # Restore a neutral state for later tests.
    game._close_panels()
    game.currency_stone = float(game.STARTING_CURRENCY)
    game.zeka_coins = 0
    game.total_delivered = 0
    game.spawner_built = false
    game.spawner_assigned_robots = 0
    game.spawner_upgrade_level = 0
    game.robots.clear()
    game.robot_speed_upgrade_level = 0
    game.robot_rock_value_upgrade_level = 0
    game.robot_rest_upgrade_level = 0
    game.robot_capacity_upgrade_level = 0
    game.capacity = game.STARTING_ROBOT_CAPACITY
    game._refresh_ui()
