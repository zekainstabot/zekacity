extends SceneTree

var failures = 0

func _init():
    call_deferred("_run")

func _expect(condition, message):
    if not condition:
        failures += 1
        push_error("GAMEPLAY_TEST_FAILED: " + message)

func _near(actual, expected, tolerance, message):
    _expect(abs(float(actual) - float(expected)) <= tolerance, "%s (actual=%s expected=%s)" % [message, str(actual), str(expected)])

func _run():
    var script = load("res://scripts/game.gd")
    _expect(script != null, "game.gd must load")
    if script == null:
        quit(1)
        return

    var game = script.new()

    # Starting economy and robot purchase progression.
    _expect(game.currency_stone == 20.0, "starting stone balance must be 20")
    _expect(game._next_robot_cost() == 5, "first robot must cost 5")
    game.robots.append({})
    _expect(game._next_robot_cost() == 8, "second robot cost must follow 1.6x growth")

    # Shared robot upgrades must be monotonic and respect their configured caps.
    _near(game._robot_travel_seconds(), 6.0, 0.0001, "base robot travel time")
    _near(game._robot_rest_seconds(), 6.0, 0.0001, "base robot rest time")
    game.robot_speed_upgrade_level = 1
    game.robot_rest_upgrade_level = 1
    _near(game._robot_travel_seconds(), 5.98, 0.0001, "speed upgrade effect")
    _near(game._robot_rest_seconds(), 5.98, 0.0001, "rest upgrade effect")
    game.robot_speed_upgrade_level = game._max_robot_speed_or_rest_level() + 10
    game.robot_rest_upgrade_level = game._max_robot_speed_or_rest_level() + 10
    _near(game._robot_travel_seconds(), 2.0, 0.0001, "travel time lower cap")
    _near(game._robot_rest_seconds(), 2.0, 0.0001, "rest time lower cap")

    game.robot_rock_value_upgrade_level = 1
    _near(game._robot_rock_value(), 1.02, 0.0001, "rock value upgrade effect")
    game.robot_rock_value_upgrade_level = game._max_robot_rock_value_level() + 10
    _near(game._robot_rock_value(), 10.0, 0.0001, "rock value upper cap")

    _expect(game._robot_upgrade_price(7, 0) == 7, "upgrade base price")
    _expect(game._robot_upgrade_price(7, 1) == 10, "upgrade price growth")
    _expect(game._robot_upgrade_price(7, 1000) <= game.ROBOT_MAX_UPGRADE_PRICE, "upgrade price must not overflow")

    # Rebirth progression must increase requirements and reward predictably.
    _expect(game._next_rebirth_stone_requirement() == 1000, "first rebirth requirement")
    _expect(game._next_rebirth_zeka_reward() == 20, "first rebirth reward")
    game.rebirth_count = 1
    _expect(game._next_rebirth_stone_requirement() == 2500, "second rebirth requirement")
    _expect(game._next_rebirth_zeka_reward() == 24, "second rebirth reward rounds up")

    # Cave entrance is a straight horizontal gate and only accepts crossings inside its span.
    _expect(game._crossed_cave_gate(Vector2(260, 430), Vector2(270, 410)), "valid downward gate crossing")
    _expect(not game._crossed_cave_gate(Vector2(200, 430), Vector2(210, 410)), "crossing outside gate span")
    _expect(not game._crossed_cave_gate(Vector2(260, 410), Vector2(270, 430)), "reverse gate crossing")
    _expect(not game._crossed_cave_gate(Vector2(260, 430), Vector2(270, 430)), "parallel movement must not cross gate")

    # Cave ceiling interpolation must stay grounded in the authored polyline.
    game.cave_roof_points = [Vector2(218, 405), Vector2(318, 425)]
    _near(game._cave_roof_y(268), 415.0, 0.0001, "cave roof interpolation")
    _near(game._cave_roof_y(100), 450.0, 0.0001, "cave roof fallback before first point")

    game.free()
    if failures > 0:
        push_error("GAMEPLAY_TESTS_FAILED count=%d" % failures)
        quit(1)
        return

    print("GAMEPLAY_LOGIC_TESTS_OK")
    quit(0)
