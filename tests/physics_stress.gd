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
        Vector2(72, 690), Vector2(150, 720), Vector2(250, 700),
        Vector2(360, 735), Vector2(480, 705), Vector2(600, 730),
        Vector2(720, 700)
    ]
    game.bulldozer_active = false

    var initial_count = 480
    var columns = 12
    for i in range(initial_count):
        var col = i % columns
        var row = int(i / columns)
        game.cave_rocks.append({
            "pos": Vector2(220.0 + col * 19.0, 760.0 + row * 8.0),
            "vel": Vector2(0.0, 0.0),
            "radius": 9.0
        })

    var started = OS.get_ticks_msec()
    for frame in range(180):
        game._process_cave_rocks(1.0 / 60.0)
        for rock in game.cave_rocks:
            var p = rock["pos"]
            var v = rock["vel"]
            if abs(p.x) > 100000.0 or abs(p.y) > 100000.0 or abs(v.x) > 100000.0 or abs(v.y) > 100000.0:
                push_error("Non-finite or runaway rock state at frame %d" % frame)
                quit(1)
                return

    if game.cave_rocks.size() < int(initial_count * 0.8):
        push_error("Excessive cave rock loss through the open exit")
        game.free()
        quit(1)
        return

    var elapsed = OS.get_ticks_msec() - started
    print("CAVE_PHYSICS_STRESS_OK rocks=%d/%d frames=180 elapsed_ms=%d" % [game.cave_rocks.size(), initial_count, elapsed])
    game.free()
    quit(0)
