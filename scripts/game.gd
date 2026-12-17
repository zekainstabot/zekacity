extends Node2D

# ZekaCity - first playable automation prototype (Godot 3.6)
const WORLD_W = 1280
const WORLD_H = 720
const SURFACE_Y = 190.0
const CAVE_FLOOR = 660.0
const GRAVITY = 820.0
const ROCK_RADIUS = 9.0
const CAVE_GATE_FROM_X = 218.0
const CAVE_GATE_TO_X = 318.0
const CAVE_GATE_Y = 423.0
const STARTING_CURRENCY = 20
const STARTING_GROUND_ROCKS = 15
const SPAWNER_BUILD_COST = 10
const STARTING_ROBOT_CAPACITY = 5
const FIRST_ROBOT_COST = 5
# Temporary prototype interval; replace when the player specifies the final timing.
const SPAWNER_INTERVAL_SECONDS = 8.0

var currency_stone = STARTING_CURRENCY
var zeka_coins = 0
var ground_rocks = []
var flying_rocks = []
var robots = []
var spawner_built = false
var spawner_timer = 0.0
var total_delivered = 0
var capacity = STARTING_ROBOT_CAPACITY
var held_button = ""
var ui_layer
var hud_label
var hint_label
var robot_button
var build_button
var shop_panel
var build_panel
var upgrade_panel
var rebirth_panel
var robot_cost_label
var spawner_button
var last_delta = 0.0

func _ready():
    randomize()
    _make_starting_rocks()
    _make_ui()
    set_process(true)
    set_process_input(true)

func _make_starting_rocks():
    for i in range(STARTING_GROUND_ROCKS):
        var col = i % 5
        var row = int(i / 5)
        ground_rocks.append({
            "pos": Vector2(310 + col * 30 + rand_range(-4, 4), 176 - row * 10 + rand_range(-2, 2)),
            "radius": rand_range(7.0, 10.0)
        })

func _make_ui():
    ui_layer = CanvasLayer.new()
    add_child(ui_layer)
    var root = Control.new()
    root.rect_min_size = Vector2(WORLD_W, WORLD_H)
    root.set_anchors_and_margins_preset(Control.PRESET_WIDE)
    ui_layer.add_child(root)

    hud_label = Label.new()
    hud_label.rect_position = Vector2(24, 16)
    hud_label.rect_size = Vector2(900, 32)
    hud_label.add_color_override("font_color", Color(1.0, 0.91, 0.72))
    hud_label.add_color_override("font_size", 22)
    root.add_child(hud_label)

    hint_label = Label.new()
    hint_label.rect_position = Vector2(24, 50)
    hint_label.rect_size = Vector2(900, 28)
    hint_label.add_color_override("font_color", Color(0.82, 0.84, 0.81))
    root.add_child(hint_label)

    _make_button(root, "🤖 ربات‌خانه", Rect2(430, 105, 150, 68), "_open_robot_shop")
    _make_button(root, "⛏ اسپاون سنگ", Rect2(650, 105, 170, 68), "_open_build_menu")

    var bottom = Control.new()
    bottom.rect_position = Vector2(0, 620)
    bottom.rect_size = Vector2(WORLD_W, 100)
    root.add_child(bottom)
    _make_button(bottom, "ارتقای ربات‌ها", Rect2(18, 12, 225, 70), "_open_upgrade")
    _make_button(bottom, "فروشگاه", Rect2(258, 12, 225, 70), "_open_robot_shop")
    build_button = _make_button(bottom, "ساخت‌وساز", Rect2(498, 5, 245, 82), "_open_build_menu")
    _make_button(bottom, "ریبرث", Rect2(758, 12, 225, 70), "_open_rebirth")
    var locked = _make_button(bottom, "🔒 قفل", Rect2(998, 12, 225, 70), "_locked_button")
    locked.disabled = true

    shop_panel = _make_panel(root, "خرید ربات", "ربات‌ها سنگ‌های روی زمین را جمع می‌کنند و به داخل غار می‌برند.")
    robot_cost_label = Label.new()
    robot_cost_label.rect_position = Vector2(28, 94)
    robot_cost_label.rect_size = Vector2(430, 30)
    robot_cost_label.add_color_override("font_color", Color(1, 0.88, 0.58))
    shop_panel.add_child(robot_cost_label)
    robot_button = _make_button(shop_panel, "خرید ربات", Rect2(28, 142, 210, 54), "_buy_robot")
    _make_button(shop_panel, "بستن", Rect2(270, 142, 150, 54), "_close_panels")

    build_panel = _make_panel(root, "ساخت‌وساز", "ساختمان اسپاون سنگ، با گذشت زمان سنگ تولید می‌کند.")
    spawner_button = _make_button(build_panel, "ساخت اسپاون سنگ - ۱۰ سنگ", Rect2(28, 105, 390, 58), "_build_spawner")
    _make_button(build_panel, "بستن", Rect2(270, 174, 150, 48), "_close_panels")

    upgrade_panel = _make_panel(root, "ارتقای ربات‌ها", "ظرفیت اولیه: ۵ ربات | ارتقای ظرفیت با زکا کوین انجام می‌شود.")
    var upgrade_note = Label.new()
    upgrade_note.text = "هزینه و مقدار ارتقا هنوز تعیین نشده است."
    upgrade_note.rect_position = Vector2(28, 105)
    upgrade_note.add_color_override("font_color", Color(0.9, 0.85, 0.7))
    upgrade_panel.add_child(upgrade_note)
    _make_button(upgrade_panel, "بستن", Rect2(270, 174, 150, 48), "_close_panels")

    rebirth_panel = _make_panel(root, "Rebirth", "سیستم ریبرث در بازی وجود خواهد داشت؛ شرایط و پاداش آن هنوز مشخص نشده است.")
    _make_button(rebirth_panel, "بستن", Rect2(270, 130, 150, 48), "_close_panels")

    _close_panels()
    _refresh_ui()

func _make_panel(root, title_text, description):
    var panel = Panel.new()
    panel.rect_position = Vector2(390, 220)
    panel.rect_size = Vector2(500, 260)
    panel.visible = false
    root.add_child(panel)
    var title = Label.new()
    title.text = title_text
    title.rect_position = Vector2(26, 18)
    title.add_color_override("font_color", Color(1.0, 0.88, 0.58))
    title.add_color_override("font_size", 24)
    panel.add_child(title)
    var desc = Label.new()
    desc.text = description
    desc.rect_position = Vector2(28, 58)
    desc.rect_size = Vector2(440, 54)
    desc.autowrap = true
    desc.add_color_override("font_color", Color(0.9, 0.9, 0.86))
    panel.add_child(desc)
    return panel

func _make_button(parent, text_value, rect, method_name):
    var button = Button.new()
    button.text = text_value
    button.rect_position = rect.position
    button.rect_size = rect.size
    button.connect("pressed", self, method_name)
    parent.add_child(button)
    return button

func _close_panels():
    shop_panel.visible = false
    build_panel.visible = false
    upgrade_panel.visible = false
    rebirth_panel.visible = false

func _open_robot_shop():
    _close_panels()
    shop_panel.visible = true
    _refresh_ui()

func _open_build_menu():
    _close_panels()
    build_panel.visible = true
    _refresh_ui()

func _open_upgrade():
    _close_panels()
    upgrade_panel.visible = true

func _open_rebirth():
    _close_panels()
    rebirth_panel.visible = true

func _locked_button():
    hint_label.text = "این بخش در حال حاضر قفل است."

func _buy_robot():
    var cost = _next_robot_cost()
    if robots.size() >= capacity:
        hint_label.text = "ظرفیت ربات‌ها پر است؛ برای افزایش ظرفیت به زکا کوین نیاز داری."
        return
    if currency_stone < cost:
        hint_label.text = "سنگ کافی برای خرید ربات نداری."
        return
    currency_stone -= cost
    robots.append({
        "pos": Vector2(540 + (robots.size() % 3) * 28, 178),
        "state": "search",
        "target": -1,
        "carried": false,
        "wait": 0.0,
        "facing": -1.0
    })
    hint_label.text = "ربات خریداری شد و جمع‌آوری سنگ را شروع می‌کند."
    _refresh_ui()

func _next_robot_cost():
    var owned = robots.size()
    return FIRST_ROBOT_COST + int(owned * (owned + 5) / 2)

func _build_spawner():
    if spawner_built:
        hint_label.text = "اسپاون سنگ قبلاً ساخته شده است."
        return
    if currency_stone < SPAWNER_BUILD_COST:
        hint_label.text = "برای ساخت اسپاون سنگ ۱۰ سنگ لازم داری."
        return
    currency_stone -= SPAWNER_BUILD_COST
    spawner_built = true
    spawner_timer = SPAWNER_INTERVAL_SECONDS
    hint_label.text = "اسپاون سنگ ساخته شد؛ تولید خودکار شروع شد."
    _refresh_ui()

func _refresh_ui():
    if not is_instance_valid(hud_label):
        return
    hud_label.text = "سنگ: %d     زکا کوین: %d     ربات: %d/%d     سنگ‌های زمین: %d     وارد غار: %d" % [currency_stone, zeka_coins, robots.size(), capacity, ground_rocks.size(), total_delivered]
    if is_instance_valid(robot_cost_label):
        robot_cost_label.text = "قیمت ربات بعدی: %d سنگ     ظرفیت: %d/%d" % [_next_robot_cost(), robots.size(), capacity]
    if is_instance_valid(robot_button):
        robot_button.disabled = robots.size() >= capacity or currency_stone < _next_robot_cost()
    if is_instance_valid(spawner_button):
        spawner_button.disabled = spawner_built or currency_stone < SPAWNER_BUILD_COST
        if spawner_built:
            spawner_button.text = "اسپاون سنگ ساخته شده"

func _process(delta):
    var step = min(delta, 0.04)
    _process_spawner(step)
    _process_robots(step)
    _process_flying_rocks(step)
    _refresh_ui()
    update()

func _process_spawner(delta):
    if not spawner_built:
        return
    spawner_timer -= delta
    if spawner_timer <= 0.0:
        ground_rocks.append({
            "pos": Vector2(740 + rand_range(-28, 28), 178 - rand_range(0, 12)),
            "radius": rand_range(7.0, 10.0)
        })
        spawner_timer = SPAWNER_INTERVAL_SECONDS

func _process_robots(delta):
    for i in range(robots.size()):
        var bot = robots[i]
        bot["wait"] = max(0.0, bot["wait"] - delta)
        if bot["wait"] > 0.0:
            robots[i] = bot
            continue
        if bot["state"] == "search":
            if ground_rocks.empty():
                bot["state"] = "idle"
            else:
                var nearest = _nearest_ground_rock(bot["pos"])
                if nearest >= 0:
                    bot["target"] = nearest
                    bot["state"] = "to_rock"
        elif bot["state"] == "idle":
            if not ground_rocks.empty():
                bot["state"] = "search"
        elif bot["state"] == "to_rock":
            var target_index = int(bot["target"])
            if target_index < 0 or target_index >= ground_rocks.size():
                bot["state"] = "search"
            else:
                var target_pos = ground_rocks[target_index]["pos"]
                bot["pos"] = _move_toward(bot["pos"], target_pos + Vector2(0, 4), 105.0 * delta)
                bot["facing"] = sign(target_pos.x - bot["pos"].x)
                if bot["pos"].distance_to(target_pos) < 14.0:
                    ground_rocks.remove(target_index)
                    bot["carried"] = true
                    bot["state"] = "to_shaft"
                    bot["target"] = -1
                    bot["wait"] = 0.2
                    _repair_robot_targets()
        elif bot["state"] == "to_shaft":
            var shaft_target = Vector2(170, 178)
            bot["pos"] = _move_toward(bot["pos"], shaft_target, 115.0 * delta)
            bot["facing"] = -1.0
            if bot["pos"].distance_to(shaft_target) < 18.0:
                bot["state"] = "throw"
                bot["wait"] = 0.45
        elif bot["state"] == "throw":
            flying_rocks.append({
                "pos": Vector2(224, 385),
                "vel": Vector2(105, 300),
                "radius": ROCK_RADIUS,
                "accepted": false,
                "settled": false
            })
            bot["carried"] = false
            bot["state"] = "search"
            bot["wait"] = 0.35
        robots[i] = bot

func _nearest_ground_rock(from_pos):
    var best_index = -1
    var best_distance = 1.0e20
    for i in range(ground_rocks.size()):
        var distance = from_pos.distance_squared_to(ground_rocks[i]["pos"])
        if distance < best_distance:
            best_distance = distance
            best_index = i
    return best_index

func _repair_robot_targets():
    for i in range(robots.size()):
        var bot = robots[i]
        if bot["state"] == "to_rock":
            bot["state"] = "search"
            bot["target"] = -1
            robots[i] = bot

func _move_toward(from_pos, to_pos, distance):
    var offset = to_pos - from_pos
    if offset.length() <= distance:
        return to_pos
    return from_pos + offset.normalized() * distance

func _process_flying_rocks(delta):
    for i in range(flying_rocks.size()):
        var rock = flying_rocks[i]
        if rock["settled"]:
            continue
        var previous = rock["pos"]
        rock["vel"].y += GRAVITY * delta
        rock["pos"] += rock["vel"] * delta
        if not rock["accepted"] and _crossed_cave_gate(previous, rock["pos"]):
            rock["accepted"] = true
            total_delivered += 1
            currency_stone += 1
            hint_label.text = "سنگ با موفقیت وارد غار شد؛ ۱ سنگ دریافت کردی."
        if rock["pos"].y + rock["radius"] >= CAVE_FLOOR:
            rock["pos"].y = CAVE_FLOOR - rock["radius"]
            rock["vel"] = Vector2.ZERO
            rock["settled"] = true
        flying_rocks[i] = rock

func _crossed_cave_gate(previous_pos, current_pos):
    if previous_pos.y > CAVE_GATE_Y or current_pos.y < CAVE_GATE_Y:
        return false
    var dy = current_pos.y - previous_pos.y
    if abs(dy) < 0.001:
        return false
    var t = clamp((CAVE_GATE_Y - previous_pos.y) / dy, 0.0, 1.0)
    var crossing_x = lerp(previous_pos.x, current_pos.x, t)
    return crossing_x >= CAVE_GATE_FROM_X and crossing_x <= CAVE_GATE_TO_X

func _draw():
    draw_rect(Rect2(0, 0, WORLD_W, WORLD_H), Color(0.035, 0.045, 0.055), true)
    draw_rect(Rect2(0, 0, WORLD_W, SURFACE_Y), Color(0.10, 0.13, 0.12), true)
    draw_rect(Rect2(0, SURFACE_Y - 9, WORLD_W, 12), Color(0.24, 0.29, 0.20), true)
    for x in range(0, WORLD_W, 46):
        draw_line(Vector2(x, SURFACE_Y - 8), Vector2(x + 5, SURFACE_Y - 15), Color(0.30, 0.35, 0.24), 2.0)

    draw_colored_polygon(PoolVector2Array([
        Vector2(0, SURFACE_Y), Vector2(72, SURFACE_Y), Vector2(126, 260),
        Vector2(174, 338), Vector2(238, 405), Vector2(0, 405)
    ]), Color(0.22, 0.16, 0.12))
    draw_line(Vector2(72, SURFACE_Y), Vector2(126, 260), Color(0.12, 0.10, 0.09), 16.0)
    draw_line(Vector2(126, 260), Vector2(174, 338), Color(0.12, 0.10, 0.09), 16.0)
    draw_line(Vector2(174, 338), Vector2(238, 405), Color(0.12, 0.10, 0.09), 16.0)

    var cave_outline = PoolVector2Array([
        Vector2(218, 405), Vector2(310, 438), Vector2(390, 422), Vector2(490, 455),
        Vector2(610, 430), Vector2(735, 448), Vector2(860, 418), Vector2(1000, 445),
        Vector2(1130, 420), Vector2(1280, 450), Vector2(1280, 720), Vector2(218, 720)
    ])
    draw_colored_polygon(cave_outline, Color(0.045, 0.052, 0.063))
    draw_polyline(PoolVector2Array([
        Vector2(218, 405), Vector2(310, 438), Vector2(390, 422), Vector2(490, 455),
        Vector2(610, 430), Vector2(735, 448), Vector2(860, 418), Vector2(1000, 445),
        Vector2(1130, 420), Vector2(1280, 450)
    ]), Color(0.25, 0.23, 0.21), 5.0)
    draw_line(Vector2(CAVE_GATE_FROM_X, CAVE_GATE_Y), Vector2(CAVE_GATE_TO_X, CAVE_GATE_Y + 5), Color(0.88, 0.66, 0.30, 0.95), 4.0)
    draw_circle(Vector2(270, 475), 118.0, Color(0.22, 0.16, 0.09, 0.10))
    draw_line(Vector2(0, CAVE_FLOOR), Vector2(WORLD_W, CAVE_FLOOR), Color(0.17, 0.16, 0.15), 3.0)

    # Robot workshop and the buildable stone spawner.
    _draw_building(Vector2(505, 145), "ربات‌خانه", Color(0.28, 0.38, 0.43))
    if spawner_built:
        _draw_building(Vector2(735, 145), "اسپاون سنگ", Color(0.42, 0.34, 0.22))
    else:
        draw_rect(Rect2(650, 112, 170, 65), Color(0.12, 0.14, 0.14, 0.55), true)
        draw_rect(Rect2(650, 112, 170, 65), Color(0.43, 0.39, 0.29), false, 2.0)
        draw_string(get_font("font", "Label"), Vector2(662, 150), "جای ساختمان", Color(0.78, 0.72, 0.58))

    for rock in ground_rocks:
        _draw_rock(rock["pos"], rock["radius"])
    for rock in flying_rocks:
        _draw_rock(rock["pos"], rock["radius"])
    for bot in robots:
        _draw_robot(bot)

func _draw_building(center, label_text, tint):
    draw_rect(Rect2(center.x - 64, center.y - 36, 128, 72), tint, true)
    draw_rect(Rect2(center.x - 64, center.y - 36, 128, 72), Color(0.08, 0.09, 0.09), false, 3.0)
    draw_rect(Rect2(center.x - 18, center.y - 4, 36, 40), Color(0.12, 0.15, 0.16), true)
    draw_rect(Rect2(center.x - 48, center.y - 24, 22, 20), Color(0.76, 0.67, 0.43), true)
    draw_string(get_font("font", "Label"), Vector2(center.x - 55, center.y + 57), label_text, Color(0.93, 0.88, 0.74))

func _draw_rock(pos, radius):
    draw_circle(pos + Vector2(2, 3), radius + 1.0, Color(0.01, 0.01, 0.01, 0.5))
    draw_circle(pos, radius, Color(0.43, 0.42, 0.38))
    draw_circle(pos + Vector2(-2, -2), radius * 0.38, Color(0.62, 0.59, 0.52))

func _draw_robot(bot):
    var p = bot["pos"]
    draw_circle(p + Vector2(0, -8), 9.0, Color(0.78, 0.72, 0.57))
    draw_rect(Rect2(p.x - 9, p.y, 18, 19), Color(0.25, 0.55, 0.62), true)
    draw_circle(p + Vector2(-3, -9), 1.8, Color(0.05, 0.08, 0.09))
    draw_circle(p + Vector2(3, -9), 1.8, Color(0.05, 0.08, 0.09))
    if bot["carried"]:
        draw_circle(p + Vector2(13, -17), 6.0, Color(0.55, 0.53, 0.47))
