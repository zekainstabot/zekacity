extends SceneTree

var failures = 0
var checks = 0

func _init():
    call_deferred("_run")

func _expect(condition, message):
    checks += 1
    if not condition:
        failures += 1
        push_error("GAMEPLAY_INVARIANT_FAILED: " + message)

func _near(actual, expected, tolerance, message):
    _expect(abs(float(actual) - float(expected)) <= tolerance,
        "%s (actual=%s expected=%s)" % [message, str(actual), str(expected)])

func _new_game():
    var script = load("res://scripts/game.gd")
    _expect(script != null, "game script resource loads")
    if script == null:
        return null
    var game = script.new()
    game.hint_label = Label.new()
    game.stone_counter_label = Label.new()
    game.zeka_counter_label = Label.new()
    game.prestige_counter_label = Label.new()
    game.level_label = Label.new()
    game.level_bar_fill = ColorRect.new()
    game.prestige_hud_icon = TextureRect.new()
    game.prestige_button = Button.new()
    for panel_name in ["shop_panel", "build_panel", "upgrade_panel", "prestige_panel", "robot_upgrade_panel"]:
        game.set(panel_name, Control.new())
    game.prestige_status_label = Label.new()
    game.prestige_requirement_label = Label.new()
    game.prestige_progress_fill = ColorRect.new()
    game.prestige_reward_label = Label.new()
    game.prestige_reset_label = Label.new()
    game.prestige_confirm_button = Button.new()
    for child in [game.hint_label, game.stone_counter_label, game.zeka_counter_label,
            game.prestige_counter_label, game.level_label, game.level_bar_fill,
            game.prestige_hud_icon, game.prestige_button, game.shop_panel,
            game.build_panel, game.upgrade_panel, game.prestige_panel, game.robot_upgrade_panel,
            game.prestige_status_label, game.prestige_requirement_label,
            game.prestige_progress_fill, game.prestige_reward_label,
            game.prestige_reset_label, game.prestige_confirm_button]:
        game.add_child(child)
    game._make_starting_rocks()
    return game

func _run():
    _test_purchase_and_upgrade_guards()
    _test_spawner_worker_lifecycle()
    _test_robot_target_repair()
    _test_prestige_gate_and_reset_boundary()
    if failures > 0:
        push_error("GAMEPLAY_INVARIANT_TESTS_FAILED failures=%d checks=%d" % [failures, checks])
        quit(1)
        return
    print("GAMEPLAY_INVARIANT_TESTS_OK checks=%d" % checks)
    quit(0)

func _test_purchase_and_upgrade_guards():
    var game = _new_game()
    if game == null:
        return

    game.currency_stone = 1000.0
    for i in range(game.capacity):
        game._buy_robot()
    _expect(game.robots.size() == game.capacity, "robot purchases stop exactly at capacity")
    var balance_at_capacity = game.currency_stone
    game._buy_robot()
    _expect(game.robots.size() == game.capacity, "purchase over capacity does not add a robot")
    _near(game.currency_stone, balance_at_capacity, 0.0001, "blocked robot purchase does not charge currency")

    game.robots.clear()
    game.currency_stone = 0.0
    game._upgrade_robot_speed()
    _expect(game.robot_speed_upgrade_level == 0, "speed upgrade with insufficient funds does not change level")
    game._upgrade_robot_rock_value()
    _expect(game.robot_rock_value_upgrade_level == 0, "rock-value upgrade with insufficient funds does not change level")
    game._upgrade_robot_rest()
    _expect(game.robot_rest_upgrade_level == 0, "rest upgrade with insufficient funds does not change level")
    game.zeka_coins = 0
    game._upgrade_robot_capacity()
    _expect(game.capacity == game.STARTING_ROBOT_CAPACITY, "capacity upgrade with insufficient Zeka coins is rejected")

    game.currency_stone = 1000000.0
    game.robot_speed_upgrade_level = game._max_robot_speed_or_rest_level()
    game._upgrade_robot_speed()
    _expect(game.robot_speed_upgrade_level == game._max_robot_speed_or_rest_level(), "speed upgrade cannot exceed configured maximum")
    game.robot_rest_upgrade_level = game._max_robot_speed_or_rest_level()
    game._upgrade_robot_rest()
    _expect(game.robot_rest_upgrade_level == game._max_robot_speed_or_rest_level(), "rest upgrade cannot exceed configured maximum")
    game.robot_rock_value_upgrade_level = game._max_robot_rock_value_level()
    game._upgrade_robot_rock_value()
    _expect(game.robot_rock_value_upgrade_level == game._max_robot_rock_value_level(), "rock-value upgrade cannot exceed configured maximum")
    game.free()

func _test_spawner_worker_lifecycle():
    var game = _new_game()
    if game == null:
        return

    game.currency_stone = 1000.0
    game._upgrade_spawner()
    _expect(game.spawner_upgrade_level == 0, "spawner cannot be upgraded before construction")
    game.robots.append({
        "pos": Vector2(100, 455), "state": "idle", "target": -1,
        "carried": false, "wait": 0.0, "resting": false, "idle_since": 0.0
    })
    game._assign_spawner_robot()
    _expect(game.spawner_assigned_robots == 0, "worker cannot be assigned before spawner construction")

    game._build_spawner()
    _expect(game.spawner_built, "spawner construction succeeds with enough stone")
    var balance_after_build = game.currency_stone
    game._build_spawner()
    _near(game.currency_stone, balance_after_build, 0.0001, "duplicate spawner construction is not charged")
    game.zeka_coins = 1000
    game._upgrade_spawner()
    _expect(game.spawner_upgrade_level == 1, "built spawner accepts a valid upgrade")

    game._assign_spawner_robot()
    _expect(game.spawner_assigned_robots == 1, "idle robot can be assigned to built spawner")
    _expect(game.robots[0]["state"] == "spawner", "assigned worker enters spawner state")
    var upgraded_rate = game._spawner_rate()
    _expect(game._spawner_interval() < game.SPAWNER_BASE_INTERVAL,
        "spawner upgrade and worker increase production rate")
    _expect(upgraded_rate > 1.0 / game.SPAWNER_BASE_INTERVAL,
        "spawner displayed production rate increases after upgrade and worker assignment")

    game._remove_spawner_robot()
    _expect(game.spawner_assigned_robots == 0, "worker can be removed from spawner")
    _expect(game.robots[0]["state"] == "to_rock" or game.robots[0]["state"] == "idle",
        "removed worker returns to normal robot lifecycle")

    game.robots.clear()
    for i in range(game.SPAWNER_ROBOT_CAPACITY + 1):
        game.robots.append({
            "pos": Vector2(100, 455), "state": "idle", "target": -1,
            "carried": false, "wait": 0.0, "resting": false, "idle_since": float(i)
        })
    for i in range(game.SPAWNER_ROBOT_CAPACITY):
        game._assign_spawner_robot()
    _expect(game.spawner_assigned_robots == game.SPAWNER_ROBOT_CAPACITY, "spawner accepts workers up to its configured limit")
    var worker_states_before = 0
    for bot in game.robots:
        if bot["state"] == "spawner":
            worker_states_before += 1
    game._assign_spawner_robot()
    var worker_states_after = 0
    for bot in game.robots:
        if bot["state"] == "spawner":
            worker_states_after += 1
    _expect(worker_states_after == worker_states_before, "spawner rejects workers beyond capacity")
    _expect(game.spawner_assigned_robots == game.SPAWNER_ROBOT_CAPACITY, "worker counter remains capped")
    game.free()

func _test_robot_target_repair():
    var game = _new_game()
    if game == null:
        return
    game.robots = [
        {"state": "to_rock", "target": 9999, "wait": 0.0, "carried": false, "pos": Vector2.ZERO},
        {"state": "to_rock", "target": 2, "wait": 0.0, "carried": false, "pos": Vector2.ZERO},
        {"state": "to_rock", "target": 4, "wait": 0.0, "carried": false, "pos": Vector2.ZERO}
    ]
    game._process_robots(0.016)
    _expect(game.robots[0]["state"] == "idle", "out-of-range robot target resets robot to idle")
    _expect(game.robots[0]["target"] == -1, "invalid target index is cleared")

    game._adjust_targets_after_removal(2)
    _expect(game.robots[1]["state"] == "idle" and game.robots[1]["target"] == -1,
        "robot targeting removed rock is safely released")
    _expect(game.robots[2]["target"] == 3, "robot target after removed index shifts down by one")

    var partial_move = game._move_toward(Vector2.ZERO, Vector2(10, 0), 3.0)
    _near(partial_move.x, 3.0, 0.0001, "movement advances by requested distance")
    var final_move = game._move_toward(Vector2(9, 0), Vector2(10, 0), 3.0)
    _near(final_move.x, 10.0, 0.0001, "movement clamps exactly at destination")
    game.free()

func _test_prestige_gate_and_reset_boundary():
    var game = _new_game()
    if game == null:
        return
    game.prestige_count = 0
    game.total_delivered = 499
    game.zeka_coins = 3
    game._open_prestige()
    _expect(not game.prestige_confirm_button.disabled, "prestige panel exposes its action control")
    _expect(game.prestige_confirm_button.disabled, "prestige remains locked one stone below level cap")
    game._perform_prestige()
    _expect(game.prestige_count == 0, "prestige one below level cap is rejected")
    _expect(game.zeka_coins == 3, "rejected prestige grants no coins")
    _expect(game.total_delivered == 499, "rejected prestige preserves level progress")

    game.total_delivered = 500
    game._refresh_prestige_panel()
    _expect(not game.prestige_confirm_button.disabled, "prestige becomes available exactly at level cap")
    game._perform_prestige()
    _expect(game.prestige_count == 1, "confirmed prestige advances prestige count")
    _expect(game.total_delivered == 0, "successful prestige resets level progress")
    _expect(game.zeka_coins == 23, "successful first prestige grants exactly 20 coins")
    _expect(game._level_cap_for_prestige(game.prestige_count) == 1200, "prestige advances to next level cap")
    game.free()
