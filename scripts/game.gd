extends Node2D

const WORLD_W = 1280
const WORLD_H = 720
const SURFACE_Y = 190.0
const CAVE_FLOOR = 660.0
const HOLE_X_MIN = 72.0
const HOLE_X_MAX = 184.0
const GRAVITY = 820.0
const ROCK_RADIUS = 9.0
const CAVE_GATE_FROM_X = 218.0
const CAVE_GATE_TO_X = 318.0
const CAVE_GATE_Y = 423.0
# Reward value intentionally left at zero until the game economy is designed.
const ROCK_REWARD = 0

var rocks = []
var held = false
var hold_start = Vector2()
var hold_now = Vector2()
var thrown_count = 0
var accepted_count = 0
var money = 0
var filled_amount = 0.0
var score_label
var hint_label
var money_label
var last_time = 0.0

func _ready():
    set_process(true)
    set_process_input(true)
    _make_ui()

func _make_ui():
    var layer = CanvasLayer.new()
    add_child(layer)
    score_label = Label.new()
    score_label.rect_position = Vector2(24, 18)
    score_label.add_color_override("font_color", Color(0.9, 0.88, 0.78))
    score_label.add_color_override("font_color_shadow", Color(0, 0, 0, 0.8))
    score_label.text = "سنگ‌های انداخته‌شده: 0"
    layer.add_child(score_label)
    hint_label = Label.new()
    hint_label.rect_position = Vector2(24, 48)
    hint_label.add_color_override("font_color", Color(0.78, 0.77, 0.69))
    hint_label.text = "سنگ را به سمت خط ورودی غار پرتاب کن"
    layer.add_child(hint_label)
    money_label = Label.new()
    money_label.rect_position = Vector2(1030, 18)
    money_label.add_color_override("font_color", Color(0.95, 0.82, 0.48))
    money_label.text = "پول: بعداً تعیین می‌شود"
    layer.add_child(money_label)

func _input(event):
    if event is InputEventMouseButton and event.button_index == BUTTON_LEFT:
        if event.pressed:
            _begin_throw(event.position)
        else:
            _release_throw(event.position)
    elif event is InputEventMouseMotion and held:
        hold_now = event.position
        update()
    elif event is InputEventScreenTouch:
        if event.pressed:
            _begin_throw(event.position)
        else:
            _release_throw(event.position)
    elif event is InputEventScreenDrag and held:
        hold_now = event.position
        update()

func _begin_throw(point):
    if point.x > 260.0 and point.x < 470.0 and point.y > 105.0 and point.y < 205.0:
        held = true
        hold_start = point
        hold_now = point
        hint_label.text = "به سمت چاه بکش و رها کن"
        update()

func _release_throw(point):
    if not held:
        return
    held = false
    var impulse = (point - hold_start) * 3.2
    if impulse.length() < 90.0:
        impulse = Vector2(-330.0, -80.0)
    if impulse.length() > 1150.0:
        impulse = impulse.normalized() * 1150.0
    var rock = {
        "pos": hold_start,
        "vel": impulse,
        "radius": ROCK_RADIUS + rand_range(-1.5, 1.5),
        "settled": false,
        "age": 0.0,
        "accepted": false
    }
    rocks.append(rock)
    thrown_count += 1
    score_label.text = "سنگ‌های انداخته‌شده: " + str(thrown_count)
    hint_label.text = "سنگ بعدی را از سطح زمین بردار"
    update()

func _process(delta):
    var step = min(delta, 0.033)
    for i in range(rocks.size()):
        var rock = rocks[i]
        if rock["settled"]:
            continue
        rock["age"] += step
        var previous_pos = rock["pos"]
        rock["vel"].y += GRAVITY * step
        rock["pos"] += rock["vel"] * step

        # The thin cave-mouth line is the scoring gate. Only rocks crossing it count.
        if not rock["accepted"] and _crossed_cave_gate(previous_pos, rock["pos"]):
            rock["accepted"] = true
            accepted_count += 1
            money += ROCK_REWARD
            score_label.text = "سنگ‌های واردشده به غار: " + str(accepted_count)
            money_label.text = "پول: بعداً تعیین می‌شود"
            hint_label.text = "سنگ وارد غار شد!"
        
        # The unbroken surface blocks stones; the opening at the far left remains passable.
        if rock["pos"].y + rock["radius"] > SURFACE_Y and rock["pos"].x > HOLE_X_MAX:
            rock["pos"].y = SURFACE_Y - rock["radius"]
            rock["vel"].y = -abs(rock["vel"].y) * 0.22
            rock["vel"].x *= 0.72
            if abs(rock["vel"].y) < 55.0:
                rock["settled"] = true

        # Rocks entering the shaft emerge into the cavern and build a visible pile.
        if rock["pos"].y > 405.0:
            var pile_top = _pile_height_at(rock["pos"].x, i)
            if rock["pos"].y + rock["radius"] >= pile_top:
                rock["pos"].y = pile_top - rock["radius"]
                rock["vel"] *= 0.18
                if rock["vel"].length() < 48.0:
                    rock["settled"] = true
        if rock["pos"].y > CAVE_FLOOR - rock["radius"]:
            rock["pos"].y = CAVE_FLOOR - rock["radius"]
            rock["vel"].y = -abs(rock["vel"].y) * 0.16
            rock["vel"].x *= 0.7
            if rock["vel"].length() < 48.0:
                rock["settled"] = true
        if rock["pos"].x < 18.0 or rock["pos"].x > WORLD_W - 18.0:
            rock["vel"].x *= -0.45
            rock["pos"].x = clamp(rock["pos"].x, 18.0, WORLD_W - 18.0)
        rocks[i] = rock

    # A small amount of separation keeps the pile from visually merging into one blob.
    for i in range(rocks.size()):
        for j in range(i + 1, rocks.size()):
            var a = rocks[i]
            var b = rocks[j]
            var delta_pos = b["pos"] - a["pos"]
            var min_dist = a["radius"] + b["radius"] - 1.0
            if delta_pos.length() < min_dist and delta_pos.length() > 0.01:
                var normal = delta_pos.normalized()
                var overlap = min_dist - delta_pos.length()
                if not a["settled"]:
                    a["pos"] -= normal * overlap * 0.5
                if not b["settled"]:
                    b["pos"] += normal * overlap * 0.5
                if not a["settled"] and not b["settled"]:
                    a["vel"] *= 0.72
                    b["vel"] *= 0.72
                rocks[i] = a
                rocks[j] = b

    update()

func _crossed_cave_gate(previous_pos, current_pos):
    if previous_pos.y > CAVE_GATE_Y or current_pos.y < CAVE_GATE_Y:
        return false
    var dy = current_pos.y - previous_pos.y
    if abs(dy) < 0.001:
        return false
    var t = clamp((CAVE_GATE_Y - previous_pos.y) / dy, 0.0, 1.0)
    var crossing_x = lerp(previous_pos.x, current_pos.x, t)
    return crossing_x >= CAVE_GATE_FROM_X and crossing_x <= CAVE_GATE_TO_X

func _pile_height_at(x, ignore_index):
    var height = CAVE_FLOOR
    for j in range(rocks.size()):
        if j == ignore_index:
            continue
        var other = rocks[j]
        if other["pos"].y > 405.0 and abs(other["pos"].x - x) < other["radius"] + 7.0:
            height = min(height, other["pos"].y - other["radius"] * 0.65)
    return height

func _draw():
    # Night sky and distant horizon.
    draw_rect(Rect2(0, 0, WORLD_W, WORLD_H), Color(0.035, 0.045, 0.055), true)
    draw_rect(Rect2(0, 0, WORLD_W, SURFACE_Y), Color(0.10, 0.13, 0.12), true)
    draw_rect(Rect2(0, SURFACE_Y - 9, WORLD_W, 12), Color(0.24, 0.29, 0.20), true)
    for x in range(0, WORLD_W, 46):
        draw_line(Vector2(x, SURFACE_Y - 8), Vector2(x + 5, SURFACE_Y - 15), Color(0.30, 0.35, 0.24), 2.0)

    # Soil mass around the descending mine shaft.
    var soil = PoolVector2Array([
        Vector2(0, SURFACE_Y), Vector2(HOLE_X_MIN, SURFACE_Y),
        Vector2(126, 260), Vector2(174, 338), Vector2(238, 405),
        Vector2(0, 405)
    ])
    draw_colored_polygon(soil, Color(0.22, 0.16, 0.12))
    draw_line(Vector2(0, SURFACE_Y), Vector2(HOLE_X_MIN, SURFACE_Y), Color(0.40, 0.32, 0.22), 4.0)
    draw_line(Vector2(HOLE_X_MIN, SURFACE_Y), Vector2(126, 260), Color(0.12, 0.10, 0.09), 16.0)
    draw_line(Vector2(126, 260), Vector2(174, 338), Color(0.12, 0.10, 0.09), 16.0)
    draw_line(Vector2(174, 338), Vector2(238, 405), Color(0.12, 0.10, 0.09), 16.0)

    # Large natural cavern, intentionally dark but readable.
    var cave = PoolVector2Array([
        Vector2(218, 405), Vector2(310, 438), Vector2(390, 422),
        Vector2(490, 455), Vector2(610, 430), Vector2(735, 448),
        Vector2(860, 418), Vector2(1000, 445), Vector2(1130, 420),
        Vector2(1280, 450), Vector2(1280, 720), Vector2(218, 720)
    ])
    draw_colored_polygon(cave, Color(0.045, 0.052, 0.063))
    draw_polyline(PoolVector2Array([
        Vector2(218, 405), Vector2(310, 438), Vector2(390, 422),
        Vector2(490, 455), Vector2(610, 430), Vector2(735, 448),
        Vector2(860, 418), Vector2(1000, 445), Vector2(1130, 420),
        Vector2(1280, 450)
    ]), Color(0.25, 0.23, 0.21), 5.0)

    # Thin, visible scoring line at the cave mouth.
    draw_line(Vector2(CAVE_GATE_FROM_X, CAVE_GATE_Y), Vector2(CAVE_GATE_TO_X, CAVE_GATE_Y + 5), Color(0.88, 0.66, 0.30, 0.95), 4.0)
    draw_line(Vector2(CAVE_GATE_FROM_X, CAVE_GATE_Y - 4), Vector2(CAVE_GATE_TO_X, CAVE_GATE_Y + 1), Color(0.95, 0.78, 0.45, 0.25), 10.0)

    # Stalactites and rock strata.
    for k in range(10):
        var x = 300 + k * 96
        var length = 22 + (k * 17 % 48)
        draw_colored_polygon(PoolVector2Array([
            Vector2(x, 430), Vector2(x + 18, 434), Vector2(x + 9, 430 + length)
        ]), Color(0.12, 0.13, 0.14))
    for k in range(8):
        var y = 485 + k * 21
        draw_line(Vector2(250, y), Vector2(390 + k * 25, y + 9), Color(0.10, 0.11, 0.12), 2.0)

    # Subtle warm work light around the shaft mouth and first part of the cave.
    draw_circle(Vector2(270, 475), 118.0, Color(0.22, 0.16, 0.09, 0.10))
    draw_circle(Vector2(270, 475), 64.0, Color(0.30, 0.21, 0.10, 0.07))
    draw_line(Vector2(0, CAVE_FLOOR), Vector2(WORLD_W, CAVE_FLOOR), Color(0.17, 0.16, 0.15), 3.0)

    # Pick-up stones on the surface.
    for i in range(13):
        var px = 300 + (i % 5) * 27
        var py = 178 - int(i / 5) * 7
        draw_circle(Vector2(px, py), 7.0 + (i % 3), Color(0.39, 0.38, 0.34))
        draw_circle(Vector2(px - 2, py - 2), 2.4, Color(0.55, 0.53, 0.47))

    # Falling and accumulated stones.
    for rock in rocks:
        var p = rock["pos"]
        var r = rock["radius"]
        draw_circle(p + Vector2(2, 3), r + 1.0, Color(0.01, 0.01, 0.01, 0.55))
        draw_circle(p, r, Color(0.43, 0.42, 0.38))
        draw_circle(p + Vector2(-2, -2), r * 0.38, Color(0.62, 0.59, 0.52))

    # Held stone and aiming guide.
    if held:
        draw_line(hold_start, hold_now, Color(0.82, 0.68, 0.42, 0.75), 2.0)
        draw_circle(hold_now, ROCK_RADIUS + 1.0, Color(0.68, 0.63, 0.53))
        draw_circle(hold_now + Vector2(-2, -2), 3.0, Color(0.84, 0.78, 0.66))
