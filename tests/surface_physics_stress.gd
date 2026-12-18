extends SceneTree

func _init():
    call_deferred("_run")

func _run():
    var script = load("res://scripts/game.gd")
    if script == null:
        push_error("SURFACE_PHYSICS_FAILED: game script could not load")
        quit(1)
        return
    var game = script.new()
    game.ground_rocks.clear()

    # Dense mixed-velocity pile with overlapping starts exercises collision recovery.
    for i in range(75):
        var col = i % 15
        var row = int(i / 15)
        game.ground_rocks.append({
            "pos": Vector2(280.0 + col * 15.0, 130.0 + row * 8.0),
            "radius": game.ROCK_RADIUS,
            "vel": Vector2(float((i % 7) - 3) * 12.0, float(i % 5) * 18.0),
            "rotation": 0.0,
            "reserved_by": -1
        })

    for frame in range(360):
        game._process_ground_rocks(1.0 / 60.0)
        if game.ground_rocks.size() != 75:
            push_error("SURFACE_PHYSICS_FAILED: rock count changed at frame %d" % frame)
            quit(1)
            return
        for rock in game.ground_rocks:
            var p = rock["pos"]
            var v = rock["vel"]
            if is_nan(p.x) or is_nan(p.y) or is_nan(v.x) or is_nan(v.y) or is_inf(p.x) or is_inf(p.y) or is_inf(v.x) or is_inf(v.y):
                push_error("SURFACE_PHYSICS_FAILED: non-finite state at frame %d" % frame)
                quit(1)
                return
            if p.x < game.ROCK_RADIUS - 0.01 or p.x > game.WORLD_W - game.ROCK_RADIUS + 0.01:
                push_error("SURFACE_PHYSICS_FAILED: rock escaped horizontal world bounds at frame %d" % frame)
                quit(1)
                return
            if p.y + game.ROCK_RADIUS > game.SURFACE_Y - 9.0 + 0.05:
                push_error("SURFACE_PHYSICS_FAILED: rock penetrated surface at frame %d" % frame)
                quit(1)
                return
            if abs(v.x) > 5000.0 or abs(v.y) > 5000.0:
                push_error("SURFACE_PHYSICS_FAILED: runaway velocity at frame %d" % frame)
                quit(1)
                return

    print("SURFACE_PHYSICS_STRESS_OK rocks=75 frames=360")
    game.free()
    quit(0)
