extends SceneTree

var failures = 0
var checks = 0

func _init():
    call_deferred("_run")

func _expect(condition, message):
    checks += 1
    if not condition:
        failures += 1
        push_error("ADVANCED_REGRESSION_FAILED: " + message)

func _near(actual, expected, tolerance, message):
    _expect(abs(float(actual) - float(expected)) <= tolerance, "%s actual=%s expected=%s" % [message, str(actual), str(expected)])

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
    game.prestige_status_label = Label.new()
    game.prestige_requirement_label = Label.new()
    game.prestige_progress_fill = ColorRect.new()
    game.prestige_reward_label = Label.new()
    game.prestige_reset_label = Label.new()
    game.prestige_confirm_button = Button.new()
    for panel_name in ["shop_panel", "build_panel", "upgrade_panel", "prestige_panel", "robot_upgrade_panel"]:
        game.set(panel_name, Control.new())
    for child in [game.hint_label, game.stone_counter_label, game.zeka_counter_label,
            game.prestige_counter_label, game.level_label, game.level_bar_fill,
            game.prestige_hud_icon, game.prestige_button, game.prestige_status_label,
            game.prestige_requirement_label, game.prestige_progress_fill, game.prestige_reward_label,
            game.prestige_reset_label, game.prestige_confirm_button, game.shop_panel,
            game.build_panel, game.upgrade_panel, game.prestige_panel, game.robot_upgrade_panel]:
        game.add_child(child)
    game._make_starting_rocks()
    return game

func _run():
    _test_prestige_boundaries()
    _test_robot_reservation_invariants()
    _test_robot_horizontal_travel()
    _test_robot_throw_enters_cave_mouth()
    _test_delivery_exactly_once()
    _test_physics_delta_fuzz()
    if failures > 0:
        push_error("ADVANCED_REGRESSION_TESTS_FAILED failures=%d checks=%d" % [failures, checks])
        quit(1)
        return
    print("ADVANCED_REGRESSION_TESTS_OK checks=%d" % checks)
    quit(0)

func _test_prestige_boundaries():
    var game = _new_game()
    if game == null:
        quit(1)
        return
    var expected_caps = [500, 1200, 2900, 7000, 16800, 40400, 97000, 233000]
    for i in range(expected_caps.size()):
        _expect(game._level_cap_for_prestige(i) == expected_caps[i], "prestige level cap index %d" % i)

    game.total_delivered = 499
    game._refresh_ui()
    _expect(game.prestige_button.disabled, "prestige remains locked one delivery below cap")
    _expect(game.prestige_hud_icon.modulate == Color(0.38, 0.40, 0.43, 1.0), "prestige icon remains grey below cap")
    game.prestige_count = 0
    game.total_delivered = 500
    game._refresh_ui()
    _expect(not game.prestige_button.disabled, "prestige unlocks exactly at level cap")
    _expect(game.prestige_hud_icon.modulate == Color(1.0, 0.88, 0.48, 1.0), "prestige icon turns gold at cap")
    _expect(game.level_bar_fill.rect_size == Vector2(354.0, 18.0), "level progress bar reaches full width")
    _expect(game.level_label.text.find("100%") >= 0, "level label shows 100 percent")

    game.total_delivered = 499
    game.prestige_count = 0
    game._open_prestige()
    _expect(game.prestige_count == 0, "locked prestige cannot change prestige count")
    _expect(game.zeka_coins == 0, "locked prestige grants no reward")
    game.total_delivered = 500
    game.currency_stone = 987.0
    game.robot_speed_upgrade_level = 4
    game.robot_rock_value_upgrade_level = 5
    game.robot_rest_upgrade_level = 6
    game.spawner_built = true
    game.spawner_upgrade_level = 3
    game.capacity = 9
    game.robot_capacity_upgrade_level = 2
    game.robots.append({"state": "idle", "target": -1, "pos": Vector2.ZERO})
    game._perform_prestige()
    _expect(game.prestige_count == 1, "eligible prestige increments count once")
    _expect(game.zeka_coins == 20, "first prestige grants 20 Zeka coins")
    _near(game.currency_stone, 20.0, 0.0001, "prestige resets stone to starting amount")
    _expect(game.robot_speed_upgrade_level == 0 and game.robot_rock_value_upgrade_level == 0 and game.robot_rest_upgrade_level == 0, "prestige resets all shared robot upgrades")
    _expect(game.robots.empty(), "prestige clears robots")
    _expect(not game.spawner_built and game.spawner_upgrade_level == 0, "prestige resets spawner")
    _expect(game.capacity == 5 and game.robot_capacity_upgrade_level == 0, "prestige resets capacity upgrades")
    _expect(game.total_delivered == 0, "prestige resets level progress")
    _expect(game._level_cap_for_prestige(game.prestige_count) == 1200, "next level starts with second cap")
    _expect(game._next_prestige_zeka_reward() == 24, "second prestige reward grows predictably")
    game.free()

func _test_robot_reservation_invariants():
    var game = _new_game()
    if game == null:
        return
    game.robots.clear()
    game.ground_rocks.clear()
    for i in range(12):
        game.ground_rocks.append({
            "pos": Vector2(100.0 + i * 22.0, 430.0),
            "radius": game.ROCK_RADIUS,
            "vel": Vector2.ZERO,
            "rotation": 0.0,
            "reserved_by": -1
        })
    for i in range(8):
        game.robots.append({
            "pos": Vector2(80.0 + i * 5.0, 430.0),
            "state": "idle",
            "target": -1,
            "carried": false,
            "idle_since": float(i)
        })
    game._assign_idle_robots()
    var seen_rocks = {}
    var seen_robots = {}
    for rock_index in range(game.ground_rocks.size()):
        var owner = int(game.ground_rocks[rock_index].get("reserved_by", -1))
        if owner >= 0:
            _expect(not seen_rocks.has(rock_index), "rock has at most one reservation")
            _expect(not seen_robots.has(owner), "robot owns at most one rock")
            seen_rocks[rock_index] = true
            seen_robots[owner] = true
            _expect(owner < game.robots.size(), "reservation owner index stays valid")
            if owner < game.robots.size():
                _expect(game.robots[owner]["state"] == "to_rock", "reserved robot is travelling to rock")
                _expect(int(game.robots[owner]["target"]) == rock_index, "robot target matches reservation")
    _expect(seen_rocks.size() == 8, "all idle robots receive distinct rocks when enough rocks exist")
    game._adjust_targets_after_removal(3)
    for bot in game.robots:
        if bot["state"] == "to_rock":
            _expect(bot["target"] >= 0 and bot["target"] < game.ground_rocks.size(), "target index remains in range after removal adjustment")
    game.free()

func _test_robot_horizontal_travel():
    var game = _new_game()
    if game == null:
        return
    game.ground_rocks = [{
        "pos": Vector2(400.0, 455.0),
        "radius": game.ROCK_RADIUS,
        "vel": Vector2.ZERO,
        "rotation": 0.0,
        "reserved_by": 0
    }]
    game.robots = [{
        "pos": Vector2(100.0, 455.0),
        "state": "to_rock",
        "target": 0,
        "wait": 0.0,
        "resting": false,
        "carried": false,
        "throw_anim": 0.0,
        "walk_phase": 0.0,
        "facing": 1.0,
        "idle_since": 0.0
    }]
    game._process_robots(0.1)
    _near(game.robots[0]["pos"].y, 455.0, 0.0001, "robot stays on ground height while approaching a rock")
    _expect(game.robots[0]["pos"].x > 100.0, "robot moves horizontally toward a rock")
    var bot = game.robots[0]
    bot["state"] = "to_shaft"
    bot["pos"] = Vector2(200.0, 455.0)
    bot["carried"] = true
    bot["wait"] = 0.0
    game.robots[0] = bot
    game._process_robots(0.1)
    _near(game.robots[0]["pos"].y, 455.0, 0.0001, "robot stays on ground height while carrying a rock")
    _expect(game.robots[0]["pos"].x < 200.0, "robot carries the rock horizontally toward the cave entrance")
    _near(game.ROBOT_CAVE_DROP_TARGET.y, game.SURFACE_Y - 25.0, 0.0001, "robot drop point is at surface level")
    game.free()

func _test_robot_throw_enters_cave_mouth():
    var game = _new_game()
    if game == null:
        return
    var launch = game.ROBOT_CAVE_DROP_TARGET + Vector2(-24.0, -12.0)
    var previous = launch
    var velocity = game.ROBOT_THROW_VELOCITY
    var entered = false
    for step in range(100):
        velocity.y += game.GRAVITY * 0.01
        var current = previous + velocity * 0.01
        if game._crossed_cave_gate(previous, current):
            entered = true
            break
        previous = current
    _expect(entered, "robot's throw trajectory enters the surface-level cave opening")
    _near(game.ROBOT_CAVE_DROP_TARGET.x, 180.0, 0.0001, "robot throws from a short distance beside the inset cave entrance")
    game.free()

func _test_delivery_exactly_once():
    var game = _new_game()
    if game == null:
        return
    game.flying_rocks = [{
        "pos": Vector2(60.0, 510.0),
        "vel": Vector2(-1000.0, 0.0),
        "radius": game.ROCK_RADIUS,
        "accepted": false,
        "settled": false
    }]
    var money_before = game.currency_stone
    game._process_flying_rocks(0.02)
    _expect(game.total_delivered == 1, "crossing gate increments delivery count once")
    _near(game.currency_stone, money_before + game._robot_rock_value(), 0.0001, "delivery pays exactly current rock value")
    _expect(game.flying_rocks.empty(), "delivered rock is removed from flying collection")
    _expect(game.cave_rocks.size() == 1, "delivered rock transfers to cave collection")
    game._process_flying_rocks(0.02)
    _expect(game.total_delivered == 1, "same rock cannot be delivered twice")
    _near(game.currency_stone, money_before + game._robot_rock_value(), 0.0001, "duplicate delivery cannot duplicate currency")
    game.free()

func _test_physics_delta_fuzz():
    var game = _new_game()
    if game == null:
        return
    game.cave_roof_points = [Vector2(game.CAVE_START_X, 690), Vector2(110, 715), Vector2(220, 700), Vector2(330, 725), Vector2(game.CAVE_END_X, 700)]
    game.cave_rocks.clear()
    var rng = RandomNumberGenerator.new()
    rng.seed = 783421
    for i in range(28):
        game.cave_rocks.append({
            "pos": Vector2(rng.randf_range(100.0, 470.0), rng.randf_range(850.0, 1420.0)),
            "vel": Vector2(rng.randf_range(-120.0, 120.0), rng.randf_range(-40.0, 40.0)),
            "radius": game.ROCK_RADIUS
        })
    for frame in range(900):
        var delta = rng.randf_range(0.001, 0.05)
        game._process_cave_rocks(delta)
        _expect(game.cave_rocks.size() <= 28, "cave physics does not create duplicate rocks")
        for rock in game.cave_rocks:
            var p = rock["pos"]
            var v = rock["vel"]
            _expect(not is_nan(p.x) and not is_nan(p.y) and not is_inf(p.x) and not is_inf(p.y), "cave rock position remains finite")
            _expect(not is_nan(v.x) and not is_nan(v.y) and not is_inf(v.x) and not is_inf(v.y), "cave rock velocity remains finite")
            _expect(p.x >= game.CAVE_START_X + game.ROCK_RADIUS - 0.1 and p.x <= game.CAVE_END_X - game.ROCK_RADIUS + 0.1, "cave rocks remain inside side walls")
            _expect(p.y + game.ROCK_RADIUS <= game.CAVE_FLOOR + 0.1, "cave rocks do not pass through floor")
            _expect(abs(v.x) < 10000.0 and abs(v.y) < 10000.0, "cave velocity remains bounded")
    game.free()
