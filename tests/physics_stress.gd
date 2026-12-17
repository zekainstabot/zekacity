extends SceneTree

func _init():
    call_deferred("_run")

func _run():
    var game_script = load("res://scripts/game.gd")
    if game_script == null:
        push_error("Could not load game.gd")
        quit(1)
        return

    var game = game_script.new()
    game.cave_roof_points = [
        Vector2(218, 405), Vector2(310, 438), Vector2(390, 422),
        Vector2(490, 455), Vector2(610, 430), Vector2(735, 448),
        Vector2(860, 418), Vector2(1000, 445), Vector2(1130, 420),
        Vector2(1280, 450)
    ]
    game.bulldozer_active = false

    var initial_count = 480
    var columns = 40
    for i in range(initial_count):
        var col = i % columns
        var row = int(i / columns)
        game.cave_rocks.append({
            "pos": Vector2(250.0 + col * 19.0, 475.0 + row * 8.0),
            "vel": Vector2(0.0, 0.0),
            "radius": 9.0
        })

    var started = OS.get_ticks_msec()
    for frame in range(180):
        game._process_cave_rocks(1.0 / 60.0)
        if game.cave_rocks.size() != initial_count:
            push_error("Unexpected rock removal during enclosed stress test at frame %d" % frame)
            quit(1)
            return
        for rock in game.cave_rocks:
            var p = rock["pos"]
            var v = rock["vel"]
            if abs(p.x) > 100000.0 or abs(p.y) > 100000.0 or abs(v.x) > 100000.0 or abs(v.y) > 100000.0:
                push_error("Non-finite or runaway rock state at frame %d" % frame)
                quit(1)
                return

    var elapsed = OS.get_ticks_msec() - started
    print("CAVE_PHYSICS_STRESS_OK rocks=%d frames=180 elapsed_ms=%d" % [game.cave_rocks.size(), elapsed])
    game.free()
    quit(0)
