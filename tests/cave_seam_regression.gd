extends SceneTree

func _init():
    call_deferred("_run")

func _run():
    var script = load("res://scripts/game.gd")
    if script == null:
        push_error("Could not load game.gd for cave seam regression")
        quit(1)
        return

    var game = script.new()
    # Palette regression: earth must read as warm cream/tan while cave and
    # loose stones stay neutral gray rather than reverting to brown.
    if not (game.GROUND_SOIL_COLOR.r > game.GROUND_SOIL_COLOR.g and game.GROUND_SOIL_COLOR.g > game.GROUND_SOIL_COLOR.b):
        push_error("Underground soil palette is no longer warm cream/tan")
        game.free()
        quit(1)
        return
    if abs(game.CAVE_INTERIOR_COLOR.r - game.CAVE_INTERIOR_COLOR.b) > 0.06:
        push_error("Cave interior palette is no longer neutral gray")
        game.free()
        quit(1)
        return
    if abs(game.ROCK_BASE_COLOR.r - game.ROCK_BASE_COLOR.b) > 0.06:
        push_error("Loose stone palette is no longer neutral gray")
        game.free()
        quit(1)
        return

    game.cave_roof_points = [
        Vector2(48, 478), Vector2(53, 493), Vector2(60, 510),
        Vector2(68, 526), Vector2(77, 541), Vector2(88, 555),
        Vector2(102, 570), Vector2(120, 585), Vector2(142, 598),
        Vector2(168, 612), Vector2(198, 624), Vector2(232, 630),
        Vector2(270, 628), Vector2(310, 620), Vector2(350, 614),
        Vector2(390, 612), Vector2(430, 610), Vector2(478, 610)
    ]
    game.cave_floor_points = [
        Vector2(48, 674), Vector2(53, 688), Vector2(62, 704),
        Vector2(75, 719), Vector2(92, 732), Vector2(113, 743),
        Vector2(140, 750), Vector2(171, 754), Vector2(204, 753),
        Vector2(238, 750), Vector2(272, 752), Vector2(306, 749),
        Vector2(340, 753), Vector2(374, 750), Vector2(408, 754),
        Vector2(442, 751), Vector2(478, 752)
    ]

    var outline = game._build_cave_outline()
    var roof_count = game.cave_roof_points.size()
    var floor_count = game.cave_floor_points.size()
    if outline.size() != roof_count + floor_count:
        push_error("Cave fill outline does not contain every collision contour point")
        game.free()
        quit(1)
        return

    # The fill polygon must trace the exact roof and reverse floor contours.
    for i in range(roof_count):
        var expected = game.cave_roof_points[i] - Vector2(game.CAVE_START_X, 0)
        if outline[i].distance_to(expected) > 0.001:
            push_error("Cave roof fill diverges from collision contour at point %d" % i)
            game.free()
            quit(1)
            return
    for i in range(floor_count):
        var source_index = floor_count - 1 - i
        var expected = game.cave_floor_points[source_index] - Vector2(game.CAVE_START_X, 0)
        if outline[roof_count + i].distance_to(expected) > 0.001:
            push_error("Cave floor fill diverges from collision contour at point %d" % source_index)
            game.free()
            quit(1)
            return

    # At the mouth, the opening must remain taller than a rock and meet the surface.
    var mouth_top = game._cave_roof_y(game.CAVE_START_X)
    var mouth_floor = game._cave_floor_y(game.CAVE_START_X)
    if abs(mouth_top - game.CAVE_MOUTH_TOP_Y) > 0.001:
        push_error("Cave mouth roof no longer aligns with the configured entrance")
        game.free()
        quit(1)
        return
    if mouth_floor - mouth_top < game.ROCK_RADIUS * 2.0:
        push_error("Cave mouth is too narrow for a rock to pass")
        game.free()
        quit(1)
        return
    if game.CAVE_EDGE_OVERDRAW_WIDTH < 2.0:
        push_error("Cave edge overdraw is too small to cover antialias seams")
        game.free()
        quit(1)
        return

    print("CAVE_SEAM_REGRESSION_OK outline_points=%d mouth_clearance=%.1f edge_overdraw=%.1f" % [
        outline.size(), mouth_floor - mouth_top, game.CAVE_EDGE_OVERDRAW_WIDTH
    ])
    game.free()
    quit(0)
