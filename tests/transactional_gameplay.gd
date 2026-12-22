extends SceneTree

var failures = 0

func _init():
    call_deferred("_run")

func _expect(condition, message):
    if not condition:
        failures += 1
        push_error("TRANSACTION_TEST_FAILED: " + message)

func _near(actual, expected, tolerance, message):
    _expect(abs(float(actual) - float(expected)) <= tolerance, "%s (actual=%s expected=%s)" % [message, str(actual), str(expected)])

func _new_game():
    var script = load("res://scripts/game.gd")
    if script == null:
        _expect(false, "game script loads")
        return null
    var game = script.new()
    game.hint_label = Label.new()
    game._make_starting_rocks()
    return game

func _run():
    var game = _new_game()
    if game == null:
        quit(1)
        return

    # Robot purchase: exact debit, increasing price, capacity and insufficient funds.
    game.currency_stone = 100.0
    game._buy_robot()
    _expect(game.robots.size() == 1, "first robot is purchased")
    _near(game.currency_stone, 95.0, 0.0001, "first robot debit")
    _expect(game.robots[0]["state"] == "to_rock", "purchased robot receives an available rock")
    game._buy_robot()
    _expect(game.robots.size() == 2, "second robot is purchased")
    _near(game.currency_stone, 87.0, 0.0001, "second robot debit")
    var reservations = {}
    for rock in game.ground_rocks:
        var owner = int(rock.get("reserved_by", -1))
        if owner >= 0:
            _expect(not reservations.has(owner), "reservation owner is unique")
            reservations[owner] = true
    _expect(reservations.size() == 2, "each active robot reserves a distinct rock")

    game.currency_stone = 0.0
    game._buy_robot()
    _expect(game.robots.size() == 2, "insufficient funds cannot create a robot")

    # Capacity upgrades consume Zeka coins and increase capacity by exactly two.
    game.zeka_coins = 25
    game._upgrade_robot_capacity()
    _expect(game.capacity == 7, "robot capacity increases by two")
    _expect(game.zeka_coins == 0, "capacity upgrade charges its exact price")
    game._upgrade_robot_capacity()
    _expect(game.capacity == 7, "capacity cannot increase without enough Zeka coins")

    # Global upgrades charge currency and update the shared stat.
    game.currency_stone = 1000.0
    var before_speed_cost = game._robot_upgrade_price(game.ROBOT_SPEED_UPGRADE_BASE_COST, 0)
    game._upgrade_robot_speed()
    _expect(game.robot_speed_upgrade_level == 1, "speed upgrade increments one level")
    _near(game.currency_stone, 1000.0 - before_speed_cost, 0.0001, "speed upgrade exact debit")
    var before_value = game._robot_rock_value()
    game._upgrade_robot_rock_value()
    _expect(game.robot_rock_value_upgrade_level == 1, "rock value upgrade increments one level")
    _expect(game._robot_rock_value() > before_value, "rock value upgrade increases reward")
    game._upgrade_robot_rest()
    _expect(game.robot_rest_upgrade_level == 1, "rest upgrade increments one level")

    # Spawner construction, worker assignment cap, rate and worker return.
    game.currency_stone = 100.0
    game.spawner_built = false
    game.build_mode = true
    game._build_spawner()
    _expect(game.spawner_built, "spawner can be built once")
    _near(game.currency_stone, 90.0, 0.0001, "spawner construction debit")
    # Put purchased robots into a known idle state before testing worker assignment.
    # The earlier purchase assertions already verified their rock reservations.
    for i in range(game.robots.size()):
        var idle_bot = game.robots[i]
        idle_bot["state"] = "idle"
        idle_bot["target"] = -1
        idle_bot["carried"] = false
        game.robots[i] = idle_bot
    var base_rate = game._spawner_rate()
    game._assign_spawner_robot()
    _expect(game.spawner_assigned_robots == 1, "one idle robot assigned to spawner")
    _expect(game._spawner_rate() > base_rate, "assigned worker increases spawner rate")
    game._remove_spawner_robot()
    _expect(game.spawner_assigned_robots == 0, "worker can return from spawner")
    _expect(game.robots.size() == 2, "returning worker is not duplicated or lost")

    # Spawner timer emits one falling rock and resets to a positive interval.
    game.spawner_timer = 0.0
    var falling_before = game.spawner_falling_rocks.size()
    game._process_spawner(0.016)
    _expect(game.spawner_falling_rocks.size() == falling_before + 1, "spawner emits a rock when timer expires")
    _expect(game.spawner_timer > 0.0, "spawner timer resets after emission")

    # Movement helper never overshoots and reaches close targets exactly.
    var moved = game._move_toward(Vector2.ZERO, Vector2(10, 0), 3.0)
    _near(moved.x, 3.0, 0.0001, "move_toward advances by requested distance")
    var arrived = game._move_toward(Vector2(9, 0), Vector2(10, 0), 3.0)
    _near(arrived.x, 10.0, 0.0001, "move_toward clamps at destination")

    # Invalid robot targets are safely reset instead of indexing outside the rock array.
    game.robots[0]["state"] = "to_rock"
    game.robots[0]["target"] = 9999
    game.robots[0]["wait"] = 0.0
    game._process_robots(0.016)
    _expect(game.robots[0]["state"] == "idle", "invalid robot target resets to idle")
    _expect(game.robots[0]["target"] == -1, "invalid target index is cleared")

    # Removing a rock shifts later robot targets and clears the removed target.
    game.robots[0]["state"] = "to_rock"
    game.robots[0]["target"] = 2
    game.robots[1]["state"] = "to_rock"
    game.robots[1]["target"] = 4
    game._adjust_targets_after_removal(2)
    _expect(game.robots[0]["state"] == "idle", "robot targeting removed rock becomes idle")
    _expect(game.robots[1]["target"] == 3, "later target index shifts down")

    # A rock crossing the horizontal cave gate is delivered exactly once and paid.
    game.flying_rocks = [{
        "pos": Vector2(60.0, 510.0),
        "vel": Vector2(-1000, 0),
        "radius": game.ROCK_RADIUS,
        "accepted": false,
        "settled": false
    }]
    var delivered_before = game.total_delivered
    var money_before = game.currency_stone
    var cave_before = game.cave_rocks.size()
    game._process_flying_rocks(0.02)
    _expect(game.total_delivered == delivered_before + 1, "gate crossing increments delivery count")
    _near(game.currency_stone, money_before + game._robot_rock_value(), 0.0001, "gate crossing pays current rock value")
    _expect(game.cave_rocks.size() == cave_before + 1, "delivered rock enters cave simulation")
    _expect(game.flying_rocks.empty(), "delivered rock leaves flying list")

    # Rebirth clears progression, returns starting resources and grants the reward.
    for panel_name in ["shop_panel", "build_panel", "upgrade_panel", "prestige_panel", "robot_upgrade_panel"]:
        game.set(panel_name, Control.new())
        game.add_child(game.get(panel_name))
    game.currency_stone = 2500.0
    game.robot_speed_upgrade_level = 3
    game.robot_rock_value_upgrade_level = 4
    game.robot_rest_upgrade_level = 2
    game.spawner_built = true
    game.spawner_upgrade_level = 2
    game.capacity = 9
    game.total_delivered = 500
    game._perform_prestige()
    _expect(game.prestige_count == 1, "prestige count increments")
    _expect(game.zeka_coins == 20, "first prestige grants 20 Zeka coins")
    _near(game.currency_stone, game.STARTING_CURRENCY, 0.0001, "prestige restores starting stone")
    _expect(game.robot_speed_upgrade_level == 0 and game.robot_rock_value_upgrade_level == 0 and game.robot_rest_upgrade_level == 0, "prestige resets all shared robot upgrades")
    _expect(game.robots.empty(), "prestige clears purchased robots")
    _expect(game.spawner_built == false and game.spawner_upgrade_level == 0, "prestige resets spawner")
    _expect(game.capacity == game.STARTING_ROBOT_CAPACITY, "prestige resets robot capacity")
    _expect(game.total_delivered == 0, "prestige resets delivered count")

    game.hint_label.free()
    game.free()
    if failures > 0:
        push_error("TRANSACTION_TESTS_FAILED count=%d" % failures)
        quit(1)
        return
    print("TRANSACTIONAL_GAMEPLAY_TESTS_OK")
    quit(0)
