extends Node2D

# ZekaCity - first playable automation prototype (Godot 3.6)
const WORLD_W = 1440
const WORLD_H = 1600
# Minimum layout clearances for current and future buildings (edge-to-edge).
const BUILDING_MIN_GAP_NORMAL = 29.0
const BUILDING_MIN_GAP_LARGE = 37.0
const BUILDING_MAP_EDGE_MARGIN = 35.0
const SCREEN_W = 720
const SCREEN_H = 1280
const HUD_SAFE_TOP = 52.0
const WORLD_Y_SCALE = 1.0
const SURFACE_Y = 480.0
const SKY_TOP_COLOR = Color(0.20, 0.52, 0.84)
const SKY_HORIZON_COLOR = Color(0.57, 0.78, 0.91)
const SKY_CLOUD_COLOR = Color(0.96, 0.97, 0.94)
const GROUND_GRASS_COLOR = Color(0.20, 0.43, 0.19)
const GROUND_GRASS_EDGE_COLOR = Color(0.27, 0.51, 0.22)
const GROUND_SOIL_COLOR = Color(0.55, 0.39, 0.27)
const CAVE_INTERIOR_COLOR = Color(0.34, 0.25, 0.18)
const CAVE_LIGHT_COLOR = Color(0.77, 0.59, 0.39, 0.20)
const CAVE_ROOF_LINE_COLOR = Color(0.78, 0.80, 0.82, 0.98)
const CAVE_START_X = 48.0
const CAVE_END_X = 478.0
const CAVE_ROOF_Y = 660.0
const CAVE_FLOOR = 820.0
const CAVE_MOUTH_TOP_Y = 478.0
const CAVE_MOUTH_BOTTOM_Y = 674.0
const CAVE_MOUTH_WIDTH = 80.0
const CAVE_MOUTH_END_X = CAVE_START_X + CAVE_MOUTH_WIDTH
const GRAVITY = 820.0
const ROCK_RADIUS = 9.0
const ROBOT_CAVE_DROP_TARGET = Vector2(180.0, SURFACE_Y - 25.0)
const ROBOT_THROW_VELOCITY = Vector2(-240.0, -40.0)
const STARTING_CURRENCY = 20
const SAVE_FILE_PATH = "user://zekacity_save.json"
const SAVE_VERSION = 1
const AUTOSAVE_INTERVAL = 3.0
const STARTING_GROUND_ROCKS = 15
const SPAWNER_BUILD_COST = 10
const SPAWNER_ROBOT_CAPACITY = 5
const STARTING_ROBOT_CAPACITY = 5
const FIRST_prestige_STONE_REQUIREMENT = 1000
const prestige_STONE_REQUIREMENT_STEP = 1500
const FIRST_prestige_ZEKA_REWARD = 20
const prestige_ZEKA_REWARD_GROWTH = 1.2
const SPAWNER_prestige_REQUIREMENT = 0
const FIRST_ROBOT_COST = 5
const ROBOT_COST_GROWTH = 1.6
const ROBOT_CAPACITY_UPGRADE_BASE_COST = 25
const ROBOT_CAPACITY_UPGRADE_COST_GROWTH = 1.6
const ROBOT_CAPACITY_UPGRADE_STEP = 2
const ROBOT_BASE_TRAVEL_SECONDS = 6.0
const ROBOT_MIN_TRAVEL_SECONDS = 2.0
const ROBOT_BASE_REST_SECONDS = 6.0
const ROBOT_MIN_REST_SECONDS = 2.0
const ROBOT_TIME_REDUCTION_PER_LEVEL = 0.02
const ROBOT_BASE_ROCK_VALUE = 1.0
const ROBOT_ROCK_VALUE_INCREASE_PER_LEVEL = 0.02
const ROBOT_MAX_ROCK_VALUE = 10.0
const ROBOT_REFERENCE_TRIP_DISTANCE = 465.0
const ROBOT_MAX_UPGRADE_PRICE = 2147483647
const ROBOT_THROW_PAUSE_SECONDS = ROBOT_BASE_REST_SECONDS
const ROBOT_UPGRADE_COST_GROWTH = 1.35 # Each next level costs 35% more.
const ROBOT_SPEED_UPGRADE_BASE_COST = 7
const ROBOT_ROCK_VALUE_UPGRADE_BASE_COST = 8
const ROBOT_REST_UPGRADE_BASE_COST = 9
const SPAWNER_BASE_INTERVAL = 7.0
const SPAWNER_INTERVAL_REDUCTION_PER_UPGRADE = 0.02
const SPAWNER_MIN_INTERVAL = 1.0
const MAX_GROUND_ROCKS = 50
const SPAWNER_UPGRADE_BASE_COST = 7
const SPAWNER_UPGRADE_COST_GROWTH = 1.35
const CAVE_ROCK_FRICTION = 0.86
const CAVE_ROCK_RESTITUTION = 0.18
const SURFACE_ROCK_FRICTION = 0.84
const SURFACE_ROCK_RESTITUTION = 0.28
const BULLDOZER_INTERVAL_SECONDS = 120.0
const BULLDOZER_EMERGENCY_ROCK_THRESHOLD = 100
const BULLDOZER_SPEED = 85.0
const BULLDOZER_LENGTH = ROCK_RADIUS * 12.0
const BULLDOZER_BODY_HEIGHT = ROCK_RADIUS * 2.0
const BULLDOZER_BLADE_HEIGHT = ROCK_RADIUS * 6.0

var currency_stone = float(STARTING_CURRENCY)
var zeka_coins = 0
var ground_rocks = []
var flying_rocks = []
var spawner_falling_rocks = []
var cave_rocks = []
var reward_popups = []
var robots = []
var bulldozer_active = false
var bulldozer_x = 86.0
var bulldozer_timer = BULLDOZER_INTERVAL_SECONDS
var bulldozer_animation_time = 0.0
var bulldozer_audio_player
var bulldozer_audio_playback
var bulldozer_audio_phase = 0.0
var spawner_built = false
var build_mode = false
var spawner_position = Vector2(570.0, 420.0)
var spawner_timer = 0.0
var spawner_upgrade_level = 0
var spawner_assigned_robots = 0
var total_delivered = 0
var capacity = STARTING_ROBOT_CAPACITY
var held_button = ""
var ui_layer
var stone_counter_label
var zeka_counter_label
var prestige_counter_label
var prestige_hud_icon
var level_label
var level_bar_fill
var level_bar_background
var hint_label
var robot_button
var build_button
var shop_panel
var premium_shop_panel
var build_panel
var build_prestige_value_label
var build_stone_value_label
var build_status_label
var upgrade_panel
var prestige_panel
var prestige_progress_fill
var prestige_status_label
var prestige_requirement_label
var prestige_reward_label
var prestige_reset_label
var prestige_confirm_button
var prestige_confirmation_dialog
var robot_upgrade_panel
var robot_upgrade_info_label
var robot_speed_upgrade_level = 0
var robot_rock_value_upgrade_level = 0
var robot_rest_upgrade_level = 0
var robot_speed_upgrade_button
var robot_rock_value_upgrade_button
var robot_rest_upgrade_button
var robot_speed_upgrade_detail
var robot_rock_value_upgrade_detail
var robot_rest_upgrade_detail
var robot_cost_label
var robot_capacity_label
var robot_capacity_upgrade_button
var robot_capacity_upgrade_level = 0
var prestige_count = 0
var prestige_button
var spawner_upgrade_info_label
var spawner_rate_label
var spawner_worker_label
var spawner_upgrade_button
var spawner_robot_button
var spawner_remove_robot_button
var spawner_entry_button
var spawner_button
var spawner_site_button
var spawner_build_confirmation
var last_delta = 0.0
var cave_roof_points = []
var cave_floor_points = []
var camera_x = 0.0
var camera_dragging = false
var touch_start_position = Vector2.ZERO
var camera_last_x = 0.0
var bottom_navigation_buttons = []
var autosave_elapsed = 0.0
var save_loaded = false

func _ready():
    randomize()
    # Native portrait world: no non-uniform scaling; gravity remains downward.
    scale = Vector2.ONE
    position.x = -camera_x
    # Physical ceiling follows the same uneven rock contour as the visible cave.
    # This prevents cave stones from passing through the soil above the tunnel.
    cave_roof_points = [
        Vector2(48, 478), Vector2(52, 481), Vector2(58, 491),
        Vector2(60, 512), Vector2(66, 530), Vector2(77, 544), Vector2(91, 548),
        Vector2(110, 568), Vector2(CAVE_MOUTH_END_X, 583), Vector2(157, 600),
        Vector2(185, 610), Vector2(215, 616), Vector2(245, 619),
        Vector2(275, 615), Vector2(305, 610), Vector2(335, 613),
        Vector2(365, 609), Vector2(395, 614), Vector2(425, 610),
        Vector2(450, 614), Vector2(CAVE_END_X, 612)
    ]
    cave_floor_points = [
        Vector2(48, 674), Vector2(55, 690), Vector2(66, 710),
        Vector2(82, 730), Vector2(102, 744), Vector2(CAVE_MOUTH_END_X, 750),
        Vector2(154, 752), Vector2(184, 752), Vector2(214, 750),
        Vector2(244, 748), Vector2(274, 752), Vector2(304, 748),
        Vector2(334, 754), Vector2(364, 750), Vector2(394, 756),
        Vector2(424, 750), Vector2(450, 754), Vector2(CAVE_END_X, 752)
    ]
    save_loaded = _load_game()
    if not save_loaded:
        _make_starting_rocks()
    _make_ui()
    _setup_spawner_site_button()
    _setup_bulldozer_audio()
    set_process(true)
    set_process_input(true)
    _refresh_ui()

func _setup_spawner_site_button():
    spawner_site_button = Button.new()
    spawner_site_button.text = "🔨\n%d 🪨" % SPAWNER_BUILD_COST
    spawner_site_button.rect_position = spawner_position + Vector2(-66.0, -26.0)
    spawner_site_button.rect_size = Vector2(132.0, 52.0)
    spawner_site_button.align = Button.ALIGN_CENTER
    spawner_site_button.add_color_override("font_color", Color(1.0, 0.94, 0.78))
    spawner_site_button.add_color_override("font_color_hover", Color(1.0, 1.0, 1.0))
    spawner_site_button.add_color_override("font_color_pressed", Color(1.0, 0.88, 0.62))
    spawner_site_button.add_color_override("font_color_disabled", Color(0.65, 0.65, 0.62))
    spawner_site_button.add_color_override("font_color", Color(1.0, 0.94, 0.78))
    var normal_style = StyleBoxFlat.new()
    normal_style.bg_color = Color(0.13, 0.19, 0.16, 0.96)
    normal_style.border_color = Color(0.82, 0.72, 0.48)
    normal_style.set_border_width_all(3)
    normal_style.set_corner_radius_all(12)
    normal_style.content_margin_left = 5
    normal_style.content_margin_right = 5
    normal_style.content_margin_top = 4
    normal_style.content_margin_bottom = 4
    var hover_style = normal_style.duplicate()
    hover_style.bg_color = Color(0.20, 0.29, 0.22, 1.0)
    var pressed_style = normal_style.duplicate()
    pressed_style.bg_color = Color(0.09, 0.13, 0.11, 1.0)
    spawner_site_button.add_stylebox_override("normal", normal_style)
    spawner_site_button.add_stylebox_override("hover", hover_style)
    spawner_site_button.add_stylebox_override("pressed", pressed_style)
    spawner_site_button.add_stylebox_override("focus", normal_style)
    add_child(spawner_site_button)
    spawner_site_button.connect("pressed", self, "_request_build_spawner")
    spawner_site_button.visible = true
    spawner_site_button.disabled = false
    spawner_build_confirmation = ConfirmationDialog.new()
    spawner_build_confirmation.window_title = "Confirm Construction"
    spawner_build_confirmation.dialog_text = "Build the Stone Spawner here for %d stones?" % SPAWNER_BUILD_COST
    spawner_build_confirmation.get_ok().text = "Build"
    spawner_build_confirmation.get_cancel().text = "Cancel"
    add_child(spawner_build_confirmation)
    spawner_build_confirmation.connect("confirmed", self, "_build_spawner")


func _make_starting_rocks():
    for i in range(STARTING_GROUND_ROCKS):
        var col = i % 5
        var row = int(i / 5)
        # Five columns and three vertically separated layers create a visible
        # two-dimensional pile, not a single flat row of stones.
        ground_rocks.append({
            "pos": Vector2(410 + col * 28 + rand_range(-3, 3), 466 - row * 25 + rand_range(-2, 2)),
            "radius": ROCK_RADIUS,
            "vel": Vector2.ZERO,
            "rotation": rand_range(-0.2, 0.2),
            "reserved_by": -1
        })

func _make_ui():
    ui_layer = CanvasLayer.new()
    add_child(ui_layer)
    var root = Control.new()
    root.rect_min_size = Vector2(SCREEN_W, SCREEN_H)
    root.set_anchors_and_margins_preset(Control.PRESET_WIDE)
    ui_layer.add_child(root)

    # Three compact resource rows with font-safe, readable icon initials.
    stone_counter_label = Label.new()
    stone_counter_label.text = "S  STONE: 0"
    stone_counter_label.rect_position = Vector2(18, 10 + HUD_SAFE_TOP)
    stone_counter_label.rect_size = Vector2(155, 25)
    stone_counter_label.add_color_override("font_color", Color(1.0, 0.88, 0.68))
    stone_counter_label.add_constant_override("outline_size", 2)
    root.add_child(stone_counter_label)

    zeka_counter_label = Label.new()
    zeka_counter_label.text = "Z  ZEKA: 0"
    zeka_counter_label.rect_position = Vector2(18, 39 + HUD_SAFE_TOP)
    zeka_counter_label.rect_size = Vector2(155, 25)
    zeka_counter_label.add_color_override("font_color", Color(1.0, 0.82, 0.35))
    zeka_counter_label.add_constant_override("outline_size", 2)
    root.add_child(zeka_counter_label)

    prestige_counter_label = Label.new()
    prestige_counter_label.text = "P  PRESTIGE: 0"
    prestige_counter_label.rect_position = Vector2(18, 68 + HUD_SAFE_TOP)
    prestige_counter_label.rect_size = Vector2(155, 25)
    prestige_counter_label.add_color_override("font_color", Color(0.78, 0.83, 1.0))
    prestige_counter_label.add_constant_override("outline_size", 2)
    root.add_child(prestige_counter_label)

    # Centered level progress bar at the top of the portrait HUD.
    level_bar_background = Panel.new()
    level_bar_background.rect_position = Vector2(180, 62 + HUD_SAFE_TOP)
    level_bar_background.rect_size = Vector2(360, 24)
    var level_bar_style = StyleBoxFlat.new()
    level_bar_style.bg_color = Color(0.055, 0.07, 0.085, 0.96)
    level_bar_style.border_color = Color(0.42, 0.48, 0.52)
    level_bar_style.set_border_width_all(2)
    level_bar_style.set_corner_radius_all(10)
    level_bar_background.add_stylebox_override("panel", level_bar_style)
    root.add_child(level_bar_background)
    level_bar_fill = ColorRect.new()
    level_bar_fill.rect_position = Vector2(3, 3)
    level_bar_fill.rect_size = Vector2(0, 18)
    level_bar_fill.color = Color(0.83, 0.58, 0.22)
    level_bar_background.add_child(level_bar_fill)
    level_label = Label.new()
    level_label.rect_position = Vector2(0, 0)
    level_label.rect_size = Vector2(360, 24)
    level_label.align = Label.ALIGN_CENTER
    level_label.valign = Label.VALIGN_CENTER
    level_label.add_color_override("font_color", Color(1.0, 0.96, 0.85))
    level_label.add_constant_override("outline_size", 2)
    level_bar_background.add_child(level_label)

    hint_label = Label.new()
    hint_label.rect_position = Vector2(20, 96 + HUD_SAFE_TOP)
    hint_label.rect_size = Vector2(680, 25)
    hint_label.add_color_override("font_color", Color(1.0, 0.96, 0.86))
    root.add_child(hint_label)

    spawner_entry_button = _make_button(root, "⛏ Stone Spawner", Rect2(360, 126, 340, 62), "_open_build_menu")
    spawner_entry_button.visible = false

    var bottom = Control.new()
    bottom.rect_position = Vector2(0, 1158)
    bottom.rect_size = Vector2(SCREEN_W, 122)
    root.add_child(bottom)
    bottom_navigation_buttons.clear()
    bottom_navigation_buttons.append(_make_button(bottom, "Shop", Rect2(6, 12, 132, 94), "_open_premium_shop"))
    bottom_navigation_buttons.append(_make_button(bottom, "Robots", Rect2(148, 12, 132, 94), "_open_upgrade"))
    build_button = _make_button(bottom, "Build", Rect2(290, 12, 132, 94), "_open_build_menu")
    bottom_navigation_buttons.append(build_button)
    prestige_button = _make_button(bottom, "Prestige", Rect2(432, 12, 132, 94), "_open_prestige")
    bottom_navigation_buttons.append(prestige_button)
    var locked = _make_button(bottom, "Locked", Rect2(574, 12, 140, 94), "_locked_button")
    bottom_navigation_buttons.append(locked)
    locked.disabled = true

    # Robot Workshop panel: warm, two-card layout inspired by the supplied reference.
    shop_panel = _make_panel(root, "Robot Workshop", "This workshop creates robots. Robots collect stones and deliver them into the cave.")
    shop_panel.rect_size = Vector2(500, 370)

    var capacity_card = Panel.new()
    capacity_card.rect_position = Vector2(18, 132)
    capacity_card.rect_size = Vector2(222, 205)
    var capacity_card_style = StyleBoxFlat.new()
    capacity_card_style.bg_color = Color(0.39, 0.29, 0.24, 1.0)
    capacity_card_style.border_color = Color(0.55, 0.42, 0.34, 1.0)
    capacity_card_style.set_border_width_all(2)
    capacity_card_style.set_corner_radius_all(18)
    capacity_card.add_stylebox_override("panel", capacity_card_style)
    shop_panel.add_child(capacity_card)

    var buy_card = Panel.new()
    buy_card.rect_position = Vector2(260, 132)
    buy_card.rect_size = Vector2(222, 205)
    var buy_card_style = StyleBoxFlat.new()
    buy_card_style.bg_color = Color(0.39, 0.29, 0.24, 1.0)
    buy_card_style.border_color = Color(0.55, 0.42, 0.34, 1.0)
    buy_card_style.set_border_width_all(2)
    buy_card_style.set_corner_radius_all(18)
    buy_card.add_stylebox_override("panel", buy_card_style)
    shop_panel.add_child(buy_card)

    var capacity_heading = Label.new()
    capacity_heading.text = "CAPACITY"
    capacity_heading.rect_position = Vector2(12, 12)
    capacity_heading.rect_size = Vector2(198, 30)
    capacity_heading.align = Label.ALIGN_CENTER
    capacity_heading.add_color_override("font_color", Color(1.0, 0.85, 0.72))
    capacity_heading.add_constant_override("outline_size", 2)
    capacity_card.add_child(capacity_heading)

    robot_capacity_label = Label.new()
    robot_capacity_label.rect_position = Vector2(10, 55)
    robot_capacity_label.rect_size = Vector2(202, 48)
    robot_capacity_label.align = Label.ALIGN_CENTER
    robot_capacity_label.valign = Label.VALIGN_CENTER
    robot_capacity_label.add_color_override("font_color", Color(0.96, 0.91, 0.82))
    capacity_card.add_child(robot_capacity_label)
    robot_capacity_upgrade_button = _make_button(capacity_card, "UPGRADE", Rect2(18, 125, 186, 58), "_upgrade_robot_capacity")

    var buy_heading = Label.new()
    buy_heading.text = "CREATE ROBOTS"
    buy_heading.rect_position = Vector2(12, 12)
    buy_heading.rect_size = Vector2(198, 30)
    buy_heading.align = Label.ALIGN_CENTER
    buy_heading.add_color_override("font_color", Color(1.0, 0.85, 0.72))
    buy_heading.add_constant_override("outline_size", 2)
    buy_card.add_child(buy_heading)

    robot_cost_label = Label.new()
    robot_cost_label.rect_position = Vector2(10, 55)
    robot_cost_label.rect_size = Vector2(202, 48)
    robot_cost_label.align = Label.ALIGN_CENTER
    robot_cost_label.valign = Label.VALIGN_CENTER
    robot_cost_label.add_color_override("font_color", Color(0.96, 0.91, 0.82))
    buy_card.add_child(robot_cost_label)
    robot_button = _make_button(buy_card, "BUY ROBOT", Rect2(18, 125, 186, 58), "_buy_robot")

    premium_shop_panel = _make_panel(root, "Premium Shop", "Choose a pack. Bigger bundles include automatic savings. Checkout will be connected later.")
    premium_shop_panel.rect_size = Vector2(500, 500)
    # Six compact offer cards in two balanced columns.
    _make_shop_offer_card(premium_shop_panel, "ZEKA COINS\n100 COINS\n15,000 TOMAN", Rect2(28, 118, 212, 102), Color(0.55, 0.39, 0.16))
    _make_shop_offer_card(premium_shop_panel, "ZEKA COINS\n500 COINS  •  10% OFF\n67,500 TOMAN", Rect2(260, 118, 212, 102), Color(0.55, 0.39, 0.16))
    _make_shop_offer_card(premium_shop_panel, "ZEKA COINS\n1,000 COINS  •  15% OFF\n127,500 TOMAN", Rect2(28, 230, 212, 102), Color(0.55, 0.39, 0.16))
    _make_shop_offer_card(premium_shop_panel, "STONE PACK\n2,000 STONES\n15,000 TOMAN", Rect2(260, 230, 212, 102), Color(0.34, 0.43, 0.48))
    _make_shop_offer_card(premium_shop_panel, "STONE PACK\n10,000 STONES  •  10% OFF\n67,500 TOMAN", Rect2(28, 342, 212, 102), Color(0.34, 0.43, 0.48))
    _make_shop_offer_card(premium_shop_panel, "STONE PACK\n20,000 STONES  •  15% OFF\n127,500 TOMAN", Rect2(260, 342, 212, 102), Color(0.34, 0.43, 0.48))

    build_panel = _make_panel(root, "Build", "Choose a building and check its requirements before construction.")
    build_panel.rect_position = Vector2(110, 425)
    build_panel.rect_size = Vector2(500, 330)

    var spawner_card = Panel.new()
    spawner_card.rect_position = Vector2(20, 118)
    spawner_card.rect_size = Vector2(460, 190)
    var spawner_card_style = StyleBoxFlat.new()
    spawner_card_style.bg_color = Color(0.13, 0.16, 0.17, 1.0)
    spawner_card_style.border_color = Color(0.48, 0.39, 0.27, 1.0)
    spawner_card_style.set_border_width_all(2)
    spawner_card_style.set_corner_radius_all(14)
    spawner_card.add_stylebox_override("panel", spawner_card_style)
    build_panel.add_child(spawner_card)

    var spawner_title = Label.new()
    spawner_title.text = "⛏  STONE SPAWNER"
    spawner_title.rect_position = Vector2(14, 10)
    spawner_title.rect_size = Vector2(430, 30)
    spawner_title.align = Label.ALIGN_CENTER
    spawner_title.add_constant_override("font_size", 20)
    spawner_title.add_color_override("font_color", Color(1.0, 0.82, 0.54))
    spawner_card.add_child(spawner_title)

    var prestige_box = _make_build_requirement_box(spawner_card, "PRESTIGE REQUIRED", "0", Rect2(14, 52, 205, 76), Color(0.34, 0.25, 0.42))
    build_prestige_value_label = prestige_box
    var stone_box = _make_build_requirement_box(spawner_card, "STONES REQUIRED", str(SPAWNER_BUILD_COST), Rect2(238, 52, 205, 76), Color(0.36, 0.29, 0.20))
    build_stone_value_label = stone_box

    build_status_label = Label.new()
    build_status_label.rect_position = Vector2(12, 140)
    build_status_label.rect_size = Vector2(436, 34)
    build_status_label.align = Label.ALIGN_CENTER
    build_status_label.valign = Label.VALIGN_CENTER
    build_status_label.add_color_override("font_color", Color(0.91, 0.91, 0.86))
    build_status_label.add_constant_override("font_size", 14)
    spawner_card.add_child(build_status_label)
    spawner_button = null

    # Stone Spawner panel follows the same warm factory-card language as the reference.
    upgrade_panel = _make_panel(root, "Factory", "Assign workers to the Stone Spawner to increase stone production.")
    upgrade_panel.rect_size = Vector2(500, 600)

    var output_card = Panel.new()
    output_card.rect_position = Vector2(18, 126)
    output_card.rect_size = Vector2(222, 90)
    var output_style = StyleBoxFlat.new()
    output_style.bg_color = Color(0.39, 0.29, 0.24, 1.0)
    output_style.set_corner_radius_all(18)
    output_card.add_stylebox_override("panel", output_style)
    upgrade_panel.add_child(output_card)

    var assign_card = Panel.new()
    assign_card.rect_position = Vector2(260, 126)
    assign_card.rect_size = Vector2(222, 90)
    var assign_style = StyleBoxFlat.new()
    assign_style.bg_color = Color(0.39, 0.29, 0.24, 1.0)
    assign_style.set_corner_radius_all(18)
    assign_card.add_stylebox_override("panel", assign_style)
    upgrade_panel.add_child(assign_card)

    var output_heading = Label.new()
    output_heading.text = "OUTPUT SPEED"
    output_heading.rect_position = Vector2(10, 5)
    output_heading.rect_size = Vector2(202, 28)
    output_heading.align = Label.ALIGN_CENTER
    output_heading.add_color_override("font_color", Color(1.0, 0.82, 0.70))
    output_card.add_child(output_heading)
    spawner_rate_label = Label.new()
    spawner_rate_label.rect_position = Vector2(10, 34)
    spawner_rate_label.rect_size = Vector2(202, 45)
    spawner_rate_label.align = Label.ALIGN_CENTER
    spawner_rate_label.valign = Label.VALIGN_CENTER
    spawner_rate_label.add_color_override("font_color", Color(0.98, 0.94, 0.86))
    output_card.add_child(spawner_rate_label)

    var assign_heading = Label.new()
    assign_heading.text = "ASSIGN WORKERS"
    assign_heading.rect_position = Vector2(8, 5)
    assign_heading.rect_size = Vector2(206, 28)
    assign_heading.align = Label.ALIGN_CENTER
    assign_heading.add_color_override("font_color", Color(1.0, 0.82, 0.70))
    assign_card.add_child(assign_heading)
    spawner_worker_label = Label.new()
    spawner_worker_label.rect_position = Vector2(60, 38)
    spawner_worker_label.rect_size = Vector2(102, 38)
    spawner_worker_label.align = Label.ALIGN_CENTER
    spawner_worker_label.valign = Label.VALIGN_CENTER
    spawner_worker_label.add_color_override("font_color", Color(0.98, 0.94, 0.86))
    assign_card.add_child(spawner_worker_label)
    spawner_remove_robot_button = _make_button(assign_card, "−", Rect2(8, 35, 48, 48), "_remove_spawner_robot")
    spawner_robot_button = _make_button(assign_card, "+", Rect2(166, 35, 48, 48), "_assign_spawner_robot")

    var worker_capacity_card = Panel.new()
    worker_capacity_card.rect_position = Vector2(18, 236)
    worker_capacity_card.rect_size = Vector2(222, 230)
    var capacity_style = StyleBoxFlat.new()
    capacity_style.bg_color = Color(0.39, 0.29, 0.24, 1.0)
    capacity_style.set_corner_radius_all(18)
    worker_capacity_card.add_stylebox_override("panel", capacity_style)
    upgrade_panel.add_child(worker_capacity_card)

    var worker_capacity_heading = Label.new()
    worker_capacity_heading.text = "WORKERS"
    worker_capacity_heading.rect_position = Vector2(10, 8)
    worker_capacity_heading.rect_size = Vector2(202, 32)
    worker_capacity_heading.align = Label.ALIGN_CENTER
    worker_capacity_heading.add_color_override("font_color", Color(1.0, 0.82, 0.70))
    worker_capacity_card.add_child(worker_capacity_heading)
    var capacity_detail = Label.new()
    capacity_detail.text = "Assign idle robots here\nto boost production."
    capacity_detail.rect_position = Vector2(12, 56)
    capacity_detail.rect_size = Vector2(198, 70)
    capacity_detail.align = Label.ALIGN_CENTER
    capacity_detail.valign = Label.VALIGN_CENTER
    capacity_detail.add_color_override("font_color", Color(0.96, 0.90, 0.81))
    worker_capacity_card.add_child(capacity_detail)
    var worker_limit = Label.new()
    worker_limit.text = "MAX %d WORKERS" % SPAWNER_ROBOT_CAPACITY
    worker_limit.rect_position = Vector2(10, 132)
    worker_limit.rect_size = Vector2(202, 26)
    worker_limit.align = Label.ALIGN_CENTER
    worker_limit.add_color_override("font_color", Color(1.0, 0.82, 0.70))
    worker_capacity_card.add_child(worker_limit)

    var speed_card = Panel.new()
    speed_card.rect_position = Vector2(260, 236)
    speed_card.rect_size = Vector2(222, 230)
    var speed_style = StyleBoxFlat.new()
    speed_style.bg_color = Color(0.39, 0.29, 0.24, 1.0)
    speed_style.set_corner_radius_all(18)
    speed_card.add_stylebox_override("panel", speed_style)
    upgrade_panel.add_child(speed_card)

    var speed_heading = Label.new()
    speed_heading.text = "SPEED / LEVEL"
    speed_heading.rect_position = Vector2(10, 8)
    speed_heading.rect_size = Vector2(202, 32)
    speed_heading.align = Label.ALIGN_CENTER
    speed_heading.add_color_override("font_color", Color(1.0, 0.82, 0.70))
    speed_card.add_child(speed_heading)
    spawner_upgrade_info_label = Label.new()
    spawner_upgrade_info_label.rect_position = Vector2(10, 54)
    spawner_upgrade_info_label.rect_size = Vector2(202, 70)
    spawner_upgrade_info_label.align = Label.ALIGN_CENTER
    spawner_upgrade_info_label.valign = Label.VALIGN_CENTER
    spawner_upgrade_info_label.add_color_override("font_color", Color(0.96, 0.90, 0.81))
    speed_card.add_child(spawner_upgrade_info_label)
    spawner_upgrade_button = _make_button(speed_card, "UPGRADE", Rect2(18, 150, 186, 62), "_upgrade_spawner")

    robot_upgrade_panel = _make_panel(root, "Robot Upgrades", "Upgrades are shared by all robots and are paid for with stones. Base costs and effects are configurable.")
    robot_upgrade_panel.rect_size = Vector2(500, 370)
    robot_upgrade_info_label = Label.new()
    robot_upgrade_info_label.rect_position = Vector2(28, 88)
    robot_upgrade_info_label.rect_size = Vector2(440, 52)
    robot_upgrade_info_label.autowrap = true
    robot_upgrade_info_label.add_color_override("font_color", Color(0.9, 0.85, 0.7))
    robot_upgrade_panel.add_child(robot_upgrade_info_label)
    # Each upgrade row is split into an effect/details area and a dedicated price/action button.
    robot_speed_upgrade_detail = _make_robot_upgrade_detail_label(robot_upgrade_panel, Rect2(28, 148, 286, 48))
    robot_speed_upgrade_button = _make_button(robot_upgrade_panel, "7 Stones", Rect2(326, 148, 146, 48), "_upgrade_robot_speed")
    robot_rock_value_upgrade_detail = _make_robot_upgrade_detail_label(robot_upgrade_panel, Rect2(28, 204, 286, 48))
    robot_rock_value_upgrade_button = _make_button(robot_upgrade_panel, "8 Stones", Rect2(326, 204, 146, 48), "_upgrade_robot_rock_value")
    robot_rest_upgrade_detail = _make_robot_upgrade_detail_label(robot_upgrade_panel, Rect2(28, 260, 286, 48))
    robot_rest_upgrade_button = _make_button(robot_upgrade_panel, "9 Stones", Rect2(326, 260, 146, 48), "_upgrade_robot_rest")

    prestige_panel = _make_panel(root, "PRESTIGE CHAMBER", "Reset your run, claim a permanent Zeka Coin reward, and begin the next era.")
    prestige_panel.rect_position = Vector2(90, 330)
    prestige_panel.rect_size = Vector2(540, 620)
    var prestige_hero = Panel.new()
    prestige_hero.rect_position = Vector2(24, 118)
    prestige_hero.rect_size = Vector2(492, 112)
    var prestige_hero_style = _button_style(Color(0.13, 0.12, 0.19), Color(0.67, 0.55, 0.88), 16, false, true)
    prestige_hero_style.set_border_width_all(2)
    prestige_hero.add_stylebox_override("panel", prestige_hero_style)
    prestige_panel.add_child(prestige_hero)
    var prestige_emblem = TextureRect.new()
    prestige_emblem.texture = load("res://assets/icons/prestige.svg")
    prestige_emblem.rect_position = Vector2(18, 18)
    prestige_emblem.rect_size = Vector2(36, 36)
    prestige_emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    prestige_hero.add_child(prestige_emblem)
    prestige_status_label = _make_prestige_label(prestige_hero, Rect2(108, 16, 360, 32), 22, Color(1.0, 0.91, 0.68), true)
    prestige_requirement_label = _make_prestige_label(prestige_hero, Rect2(108, 52, 360, 42), 15, Color(0.86, 0.87, 0.92), false)

    var progress_title = _make_prestige_label(prestige_panel, Rect2(28, 248, 300, 26), 16, Color(0.91, 0.92, 0.94), true)
    progress_title.text = "CURRENT ERA PROGRESS"
    var progress_track = Panel.new()
    progress_track.rect_position = Vector2(28, 280)
    progress_track.rect_size = Vector2(484, 20)
    var progress_style = _button_style(Color(0.045, 0.055, 0.075), Color(0.34, 0.36, 0.43), 9)
    progress_style.set_border_width_all(1)
    progress_track.add_stylebox_override("panel", progress_style)
    prestige_panel.add_child(progress_track)
    prestige_progress_fill = ColorRect.new()
    prestige_progress_fill.rect_position = Vector2(3, 3)
    prestige_progress_fill.rect_size = Vector2(0, 14)
    prestige_progress_fill.color = Color(0.72, 0.56, 0.95)
    progress_track.add_child(prestige_progress_fill)

    var reward_card = Panel.new()
    reward_card.rect_position = Vector2(28, 320)
    reward_card.rect_size = Vector2(484, 92)
    var reward_style = _button_style(Color(0.16, 0.14, 0.09), Color(0.84, 0.66, 0.30), 14, false, true)
    reward_style.set_border_width_all(2)
    reward_card.add_stylebox_override("panel", reward_style)
    prestige_panel.add_child(reward_card)
    var reward_heading = _make_prestige_label(reward_card, Rect2(18, 12, 440, 24), 14, Color(1.0, 0.85, 0.48), true)
    reward_heading.text = "PERMANENT REWARD"
    prestige_reward_label = _make_prestige_label(reward_card, Rect2(18, 38, 440, 42), 25, Color(1.0, 0.96, 0.82), true)

    var reset_heading = _make_prestige_label(prestige_panel, Rect2(28, 426, 460, 26), 16, Color(0.91, 0.92, 0.94), true)
    reset_heading.text = "WHAT RESETS IN THE NEXT ERA"
    prestige_reset_label = _make_prestige_label(prestige_panel, Rect2(30, 456, 478, 78), 14, Color(0.73, 0.77, 0.82), false)
    prestige_confirm_button = _make_button(prestige_panel, "CONFIRM PRESTIGE", Rect2(28, 548, 484, 54), "_request_prestige_confirmation")
    prestige_confirmation_dialog = ConfirmationDialog.new()
    prestige_confirmation_dialog.window_title = "Begin a New Era?"
    prestige_confirmation_dialog.dialog_text = "Prestige will reset your current run and grant the displayed Zeka Coin reward. Continue?"
    prestige_confirmation_dialog.get_ok().text = "Begin New Era"
    prestige_confirmation_dialog.get_cancel().text = "Keep Playing"
    root.add_child(prestige_confirmation_dialog)
    prestige_confirmation_dialog.connect("confirmed", self, "_perform_prestige")

    _close_panels()
    _refresh_ui()

func _make_shop_offer_card(parent, card_text, rect, accent_color):
    var button = _make_button(parent, card_text, rect, "_premium_purchase_unavailable")
    var normal = _button_style(Color(0.085, 0.105, 0.125, 1.0), accent_color.darkened(0.25), 14, false, true)
    normal.set_border_width_all(2)
    normal.border_color = accent_color
    var hover = _button_style(Color(0.15, 0.17, 0.18, 1.0), accent_color.lightened(0.22), 14, false, true)
    hover.set_border_width_all(2)
    var pressed = _button_style(Color(0.055, 0.07, 0.085, 1.0), accent_color, 14, true, true)
    button.add_stylebox_override("normal", normal)
    button.add_stylebox_override("hover", hover)
    button.add_stylebox_override("pressed", pressed)
    button.add_stylebox_override("focus", hover)
    button.add_color_override("font_color", Color(0.97, 0.94, 0.86))
    button.add_color_override("font_color_hover", Color(1.0, 1.0, 1.0))
    button.add_color_override("font_color_pressed", Color(1.0, 0.88, 0.62))
    button.add_constant_override("outline_size", 1)
    return button


func _make_prestige_label(parent, rect, font_size, font_color, centered):
    var label = Label.new()
    label.rect_position = rect.position
    label.rect_size = rect.size
    label.align = Label.ALIGN_CENTER if centered else Label.ALIGN_LEFT
    label.valign = Label.VALIGN_CENTER
    label.autowrap = true
    label.add_color_override("font_color", font_color)
    label.add_constant_override("font_size", font_size)
    label.add_constant_override("outline_size", 1)
    parent.add_child(label)
    return label


func _make_robot_upgrade_detail_label(parent, rect):
    var label = Label.new()
    label.rect_position = rect.position
    label.rect_size = rect.size
    label.valign = Label.VALIGN_CENTER
    label.autowrap = true
    label.add_color_override("font_color", Color(0.90, 0.92, 0.91))
    label.add_constant_override("line_spacing", 3)
    parent.add_child(label)
    return label


func _make_build_requirement_box(parent, caption, value, rect, tint):
    var box = Panel.new()
    box.rect_position = rect.position
    box.rect_size = rect.size
    var style = StyleBoxFlat.new()
    style.bg_color = tint
    style.border_color = Color(0.78, 0.68, 0.51, 1.0)
    style.set_border_width_all(1)
    style.set_corner_radius_all(10)
    box.add_stylebox_override("panel", style)
    parent.add_child(box)

    var title = Label.new()
    title.text = caption
    title.rect_position = Vector2(4, 7)
    title.rect_size = Vector2(rect.size.x - 8, 24)
    title.align = Label.ALIGN_CENTER
    title.add_constant_override("font_size", 12)
    title.add_color_override("font_color", Color(0.91, 0.87, 0.77))
    box.add_child(title)

    var amount = Label.new()
    amount.text = value
    amount.rect_position = Vector2(4, 31)
    amount.rect_size = Vector2(rect.size.x - 8, 35)
    amount.align = Label.ALIGN_CENTER
    amount.valign = Label.VALIGN_CENTER
    amount.add_constant_override("font_size", 22)
    amount.add_color_override("font_color", Color(1.0, 0.95, 0.84))
    box.add_child(amount)
    return amount


func _make_panel(root, title_text, description):
    var panel = Panel.new()
    panel.rect_position = Vector2(110, 450)
    panel.rect_size = Vector2(500, 260)
    var panel_style = StyleBoxFlat.new()
    panel_style.bg_color = Color(0.075, 0.095, 0.115, 0.985)
    panel_style.border_color = Color(0.42, 0.49, 0.52, 1.0)
    panel_style.set_border_width_all(2)
    panel_style.set_corner_radius_all(18)
    panel_style.content_margin_left = 12
    panel_style.content_margin_right = 12
    panel_style.content_margin_top = 12
    panel_style.content_margin_bottom = 12
    panel.add_stylebox_override("panel", panel_style)
    panel.visible = false
    root.add_child(panel)
    var title = Label.new()
    title.text = title_text
    title.rect_position = Vector2(26, 18)
    title.rect_size = Vector2(390, 32)
    title.add_color_override("font_color", Color(1.0, 0.78, 0.42))
    title.add_constant_override("line_spacing", 3)
    panel.add_child(title)

    # A consistent top-right close control on every building and menu panel.
    var close_button = _make_button(panel, "×", Rect2(438, 8, 48, 42), "_close_panels")
    close_button.hint_tooltip = "Close window"
    close_button.add_stylebox_override("normal", _button_style(Color(0.38, 0.14, 0.13), Color(0.95, 0.48, 0.37), 9))
    close_button.add_stylebox_override("hover", _button_style(Color(0.58, 0.19, 0.16), Color(1.0, 0.68, 0.48), 9))
    close_button.add_stylebox_override("pressed", _button_style(Color(0.25, 0.09, 0.09), Color(0.95, 0.48, 0.37), 9))
    close_button.add_color_override("font_color", Color(1.0, 0.96, 0.91))
    close_button.add_color_override("font_color_hover", Color(1.0, 1.0, 1.0))
    close_button.add_constant_override("outline_size", 1)
    var desc = Label.new()
    desc.text = description
    desc.rect_position = Vector2(28, 58)
    desc.rect_size = Vector2(440, 54)
    desc.autowrap = true
    desc.add_color_override("font_color", Color(0.94, 0.95, 0.92))
    desc.add_constant_override("line_spacing", 4)
    panel.add_child(desc)
    return panel

func _button_style(bg, border, radius, pressed_state = false, accent = false):
    var style = StyleBoxFlat.new()
    style.bg_color = bg
    style.border_color = border
    style.set_border_width_all(1)
    style.set_border_width(MARGIN_BOTTOM, 3 if not pressed_state else 1)
    style.set_corner_radius_all(radius)
    style.shadow_color = Color(0.20, 0.13, 0.07, 0.30)
    style.shadow_size = 3 if not pressed_state else 1
    style.content_margin_left = 12
    style.content_margin_right = 12
    style.content_margin_top = 9 if not pressed_state else 11
    style.content_margin_bottom = 12 if not pressed_state else 10
    if accent:
        style.border_width_left = 2
        style.border_width_right = 2
        style.border_width_top = 2
    return style

func _load_button_icon(path, target_size = 24):
    var source = load(path)
    if source == null:
        return null
    var image = source.get_data()
    if image == null or image.get_width() <= 0 or image.get_height() <= 0:
        return null
    image.resize(target_size, target_size, Image.INTERPOLATE_LANCZOS)
    var texture = ImageTexture.new()
    texture.create_from_image(image)
    return texture

func _make_button(parent, text_value, rect, method_name):
    var button = Button.new()
    button.text = text_value
    button.rect_position = rect.position
    button.rect_size = rect.size
    button.align = Button.ALIGN_CENTER
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    # Navigation labels are kept on one line and paired with small, dedicated icons.
    button.clip_text = true
    var is_bottom_nav = method_name in ["_open_premium_shop", "_open_upgrade", "_open_build_menu", "_open_prestige", "_locked_button"]
    var nav_icon_texture = null
    var nav_caption_label = null
    # Keep lookup dictionaries at function scope for Godot 3.6 GDScript.
    var nav_icon_paths = {
        "_open_premium_shop": "res://assets/icons/shop.svg",
        "_open_upgrade": "res://assets/icons/robots.svg",
        "_open_build_menu": "res://assets/icons/build.svg",
        "_open_prestige": "res://assets/icons/prestige.svg",
        "_locked_button": "res://assets/icons/locked.svg"
    }
    var nav_captions = {
        "_open_premium_shop": "Shop",
        "_open_upgrade": "Robots",
        "_open_build_menu": "Build",
        "_open_prestige": "Prestige",
        "_locked_button": "Locked"
    }
    if is_bottom_nav:
        # Give every navigation action its own recognizable pictogram.
        button.text = ""

    # Shared visual language, with clear roles for navigation, actions and closing.
    var normal_bg = Color(0.105, 0.135, 0.16)
    var normal_border = Color(0.30, 0.40, 0.46)
    var hover_bg = Color(0.16, 0.22, 0.25)
    var hover_border = Color(0.83, 0.62, 0.35)
    var pressed_bg = Color(0.075, 0.095, 0.115)
    var pressed_border = Color(0.72, 0.52, 0.30)
    var is_primary = method_name in ["_build_spawner", "_upgrade_spawner", "_upgrade_robot_speed", "_upgrade_robot_rock_value", "_upgrade_robot_rest", "_upgrade_robot_capacity", "_buy_robot", "_open_prestige"]
    # Keep all HUD and navigation artwork deliberately small and proportional
    # to nearby labels; SVG source dimensions must never dictate UI icon size.
    if method_name in ["_build_spawner", "_upgrade_robot_speed", "_upgrade_robot_rock_value", "_upgrade_robot_rest", "_buy_robot"]:
        button.text = "🪨 " + text_value
    elif method_name in ["_upgrade_spawner", "_upgrade_robot_capacity"]:
        button.text = "🪙 " + text_value
    var is_close = method_name == "_close_panels"
    var is_stepper = method_name in ["_assign_spawner_robot", "_remove_spawner_robot"]
    if is_bottom_nav:
        normal_bg = Color(0.94, 0.87, 0.73)
        normal_border = Color(0.55, 0.40, 0.24)
        hover_bg = Color(1.0, 0.94, 0.81)
        hover_border = Color(0.76, 0.56, 0.30)
        pressed_bg = Color(0.82, 0.71, 0.53)
        pressed_border = Color(0.45, 0.31, 0.17)
    elif is_primary:
        normal_bg = Color(0.25, 0.19, 0.105)
        normal_border = Color(0.73, 0.53, 0.25)
        hover_bg = Color(0.34, 0.25, 0.12)
        hover_border = Color(1.0, 0.77, 0.38)
        pressed_bg = Color(0.16, 0.12, 0.07)
        pressed_border = Color(0.88, 0.65, 0.30)
    elif is_close:
        normal_bg = Color(0.22, 0.12, 0.13)
        normal_border = Color(0.58, 0.30, 0.30)
        hover_bg = Color(0.34, 0.15, 0.16)
        hover_border = Color(0.90, 0.48, 0.43)
        pressed_bg = Color(0.13, 0.075, 0.08)
        pressed_border = Color(0.72, 0.34, 0.32)
    elif is_stepper:
        normal_bg = Color(0.10, 0.19, 0.17)
        normal_border = Color(0.29, 0.55, 0.43)
        hover_bg = Color(0.13, 0.27, 0.22)
        hover_border = Color(0.48, 0.78, 0.58)
        pressed_bg = Color(0.06, 0.12, 0.10)
        pressed_border = Color(0.32, 0.62, 0.45)

    button.add_stylebox_override("normal", _button_style(normal_bg, normal_border, 12, false, is_primary))
    button.add_stylebox_override("hover", _button_style(hover_bg, hover_border, 12, false, is_primary))
    button.add_stylebox_override("pressed", _button_style(pressed_bg, pressed_border, 12, true, is_primary))
    button.add_stylebox_override("disabled", _button_style(
        Color(0.83, 0.78, 0.68) if is_bottom_nav else Color(0.12, 0.14, 0.16),
        Color(0.61, 0.55, 0.44) if is_bottom_nav else Color(0.25, 0.28, 0.30), 12))
    button.add_stylebox_override("focus", _button_style(hover_bg, hover_border, 12, false, true))
    button.add_color_override("font_color", Color(0.25, 0.19, 0.12) if is_bottom_nav else Color(0.95, 0.97, 0.98))
    button.add_color_override("font_color_hover", Color(1.0, 0.99, 0.94))
    button.add_color_override("font_color_pressed", Color(1.0, 0.86, 0.62))
    button.add_color_override("font_color_disabled", Color(0.49, 0.44, 0.35) if is_bottom_nav else Color(0.48, 0.52, 0.55))
    button.add_color_override("font_color_focus", Color(1.0, 0.99, 0.94))
    button.add_constant_override("line_spacing", 5)
    button.add_constant_override("hseparation", 7)
    button.connect("pressed", self, method_name)
    parent.add_child(button)
    if is_bottom_nav:
        var nav_icon_badge = Panel.new()
        nav_icon_badge.rect_position = Vector2((rect.size.x - 42.0) / 2.0, 3.0)
        nav_icon_badge.rect_size = Vector2(42.0, 42.0)
        var badge_style = StyleBoxFlat.new()
        badge_style.bg_color = Color(0.34, 0.25, 0.16, 1.0)
        badge_style.border_color = Color(0.84, 0.68, 0.42, 1.0)
        badge_style.set_border_width_all(2)
        badge_style.set_corner_radius_all(15)
        badge_style.shadow_color = Color(0.12, 0.08, 0.04, 0.35)
        badge_style.shadow_size = 2
        nav_icon_badge.add_stylebox_override("panel", badge_style)
        button.add_child(nav_icon_badge)

        # Dedicated SVG icons render consistently on Android without emoji fonts.
        nav_icon_texture = TextureRect.new()
        nav_icon_texture.texture = load(nav_icon_paths[method_name])
        nav_icon_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        nav_icon_texture.expand = true
        nav_icon_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
        button.add_child(nav_icon_texture)
        # Apply geometry after parenting so Button/theme layout cannot override it.
        nav_icon_texture.set_anchors_and_margins_preset(Control.PRESET_TOP_LEFT)
        nav_icon_texture.rect_position = Vector2((rect.size.x - 28.0) / 2.0, 10.0)
        nav_icon_texture.rect_size = Vector2(28.0, 28.0)
        nav_icon_texture.rect_min_size = Vector2(28.0, 28.0)

        nav_caption_label = Label.new()
        nav_caption_label.text = nav_captions[method_name]
        nav_caption_label.align = Label.ALIGN_CENTER
        nav_caption_label.valign = Label.VALIGN_CENTER
        # Keep a generous, fixed gap between the icon badge and caption.
        nav_caption_label.add_constant_override("font_size", 15)
        nav_caption_label.clip_text = true
        nav_caption_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
        nav_caption_label.add_color_override("font_color", Color(0.25, 0.19, 0.12))
        button.add_child(nav_caption_label)
        nav_caption_label.set_anchors_and_margins_preset(Control.PRESET_TOP_LEFT)
        nav_caption_label.rect_position = Vector2(4, 57)
        nav_caption_label.rect_size = Vector2(rect.size.x - 8, 31)
        nav_caption_label.rect_min_size = Vector2(rect.size.x - 8, 31)
    return button
func _close_panels():
    if is_instance_valid(premium_shop_panel):
        premium_shop_panel.visible = false
    if is_instance_valid(shop_panel):
        shop_panel.visible = false
    if is_instance_valid(build_panel):
        build_panel.visible = false
    if is_instance_valid(upgrade_panel):
        upgrade_panel.visible = false
    if is_instance_valid(prestige_panel):
        prestige_panel.visible = false
    if is_instance_valid(robot_upgrade_panel):
        robot_upgrade_panel.visible = false

func _open_premium_shop():
    _close_panels()
    premium_shop_panel.visible = true

func _premium_purchase_unavailable():
    hint_label.text = "Real-money purchases are not active yet. Store billing integration is required."

func _open_robot_shop():
    _close_panels()
    shop_panel.visible = true
    _refresh_ui()

func _open_build_menu():
    _close_panels()
    build_mode = false
    build_panel.visible = true
    hint_label.text = "Building requirements are shown separately. Tap the hammer at the site to construct."
    _refresh_ui()

func _request_build_spawner():
    # The fixed construction site is a direct one-tap action; Build mode is not required.
    if spawner_built:
        hint_label.text = "The Stone Spawner has already been built at its designated location."
        return
    if prestige_count < SPAWNER_prestige_REQUIREMENT:
        hint_label.text = "More buildings will unlock as you progress."
        return
    if currency_stone < SPAWNER_BUILD_COST:
        hint_label.text = "You need %d more stones to build the Stone Spawner." % (SPAWNER_BUILD_COST - currency_stone)
        return
    # The site button constructs immediately after affordability is checked.
    _build_spawner()

func _open_upgrade():
    _close_panels()
    robot_upgrade_panel.visible = true
    _refresh_ui()

func _open_prestige():
    _close_panels()
    prestige_panel.visible = true
    _refresh_prestige_panel()

func _request_prestige_confirmation():
    var level_cap = _level_cap_for_prestige(prestige_count)
    if total_delivered < level_cap:
        hint_label.text = "Complete the current era before you can Prestige."
        return
    prestige_confirmation_dialog.dialog_text = "You will receive %d Zeka Coins. Your current stones, robots, upgrades and spawner progress will reset. This cannot be undone. Continue?" % _next_prestige_zeka_reward()
    prestige_confirmation_dialog.popup_centered(Vector2(480, 220))

func _refresh_prestige_panel():
    if not is_instance_valid(prestige_panel):
        return
    var level_cap = _level_cap_for_prestige(prestige_count)
    var ready_to_prestige = total_delivered >= level_cap
    var progress = clamp(float(total_delivered) / float(level_cap), 0.0, 1.0)
    prestige_status_label.text = "ERA %d  •  %s" % [prestige_count + 1, "READY TO ASCEND" if ready_to_prestige else "ASCENSION IN PROGRESS"]
    var remaining = max(level_cap - total_delivered, 0)
    prestige_requirement_label.text = "%d / %d stones delivered  |  %d remaining" % [total_delivered, level_cap, remaining]
    prestige_progress_fill.rect_size = Vector2(478.0 * progress, 14.0)
    prestige_reward_label.text = "+%d ZEKA COINS" % _next_prestige_zeka_reward()
    prestige_reset_label.text = "• Stone balance and delivered progress\n• Robots, capacity and all robot upgrades\n• Stone Spawner, its upgrades and assigned robots\nYour permanent Prestige count and Zeka Coins are kept."
    _set_button_enabled(prestige_confirm_button, ready_to_prestige)
    prestige_confirm_button.text = "CONFIRM PRESTIGE" if ready_to_prestige else "REACH %d STONES TO UNLOCK" % level_cap

func _level_cap_for_prestige(current_prestige):
    # Keep the explicitly agreed milestones exact; continue the progression
    # with the 2.4x rule after the published milestones.
    var known_caps = [500, 1200, 2900, 7000, 16800, 40400, 97000, 233000]
    var index = max(int(current_prestige), 0)
    if index < known_caps.size():
        return known_caps[index]
    var level_cap = float(known_caps[known_caps.size() - 1])
    for level_index in range(index - known_caps.size() + 1):
        level_cap = ceil((level_cap * 2.4) / 100.0) * 100.0
    return int(level_cap)

func _next_prestige_zeka_reward():
    return int(ceil(FIRST_prestige_ZEKA_REWARD * pow(prestige_ZEKA_REWARD_GROWTH, prestige_count)))

func _perform_prestige():
    if total_delivered < _level_cap_for_prestige(prestige_count):
        return
    var reward = _next_prestige_zeka_reward()
    prestige_count += 1
    zeka_coins += reward
    currency_stone = float(STARTING_CURRENCY)
    robot_speed_upgrade_level = 0
    robot_rock_value_upgrade_level = 0
    robot_rest_upgrade_level = 0
    robots.clear()
    ground_rocks.clear()
    flying_rocks.clear()
    spawner_falling_rocks.clear()
    cave_rocks.clear()
    _make_starting_rocks()
    spawner_built = false
    spawner_position = Vector2(570.0, 420.0)
    spawner_timer = 0.0
    spawner_upgrade_level = 0
    spawner_assigned_robots = 0
    capacity = STARTING_ROBOT_CAPACITY
    robot_capacity_upgrade_level = 0
    total_delivered = 0
    bulldozer_active = false
    bulldozer_x = 38.0
    bulldozer_timer = BULLDOZER_INTERVAL_SECONDS
    bulldozer_animation_time = 0.0
    _update_bulldozer_audio()
    _close_panels()
    hint_label.text = "Prestige %d completed; you received %d Zeka Coins." % [prestige_count, reward]
    _refresh_ui()

func _locked_button():
    hint_label.text = "This feature is currently locked."

func _buy_robot():
    var cost = _next_robot_cost()
    if robots.size() >= capacity:
        hint_label.text = "Robot capacity is full. You need Zeka Coins to increase it."
        return
    if currency_stone < cost:
        hint_label.text = "Not enough stones to buy a robot."
        return
    currency_stone -= cost
    robots.append({
        "pos": Vector2(105, 455),
        "state": "idle",
        "target": -1,
        "carried": false,
        "wait": 0.0,
        "resting": false,
        "idle_since": OS.get_ticks_msec() / 1000.0,
        "facing": -1.0
    })
    hint_label.text = "Robot purchased. It started working at the cave entrance."
    _assign_idle_robots()
    _refresh_ui()

func _next_robot_cost():
    return int(ceil(FIRST_ROBOT_COST * pow(ROBOT_COST_GROWTH, robots.size())))

func _robot_upgrade_price(base_cost, level):
    return int(min(ceil(float(base_cost) * pow(ROBOT_UPGRADE_COST_GROWTH, level)), float(ROBOT_MAX_UPGRADE_PRICE)))

func _robot_travel_seconds():
    return max(ROBOT_MIN_TRAVEL_SECONDS, ROBOT_BASE_TRAVEL_SECONDS - ROBOT_TIME_REDUCTION_PER_LEVEL * robot_speed_upgrade_level)

func _robot_rest_seconds():
    return max(ROBOT_MIN_REST_SECONDS, ROBOT_BASE_REST_SECONDS - ROBOT_TIME_REDUCTION_PER_LEVEL * robot_rest_upgrade_level)

func _robot_move_speed():
    return ROBOT_REFERENCE_TRIP_DISTANCE / _robot_travel_seconds()

func _robot_rock_value():
    return min(ROBOT_MAX_ROCK_VALUE, ROBOT_BASE_ROCK_VALUE + ROBOT_ROCK_VALUE_INCREASE_PER_LEVEL * robot_rock_value_upgrade_level)

func _max_robot_speed_or_rest_level():
    return int(floor((ROBOT_BASE_TRAVEL_SECONDS - ROBOT_MIN_TRAVEL_SECONDS) / ROBOT_TIME_REDUCTION_PER_LEVEL + 0.0001))

func _max_robot_rock_value_level():
    return int(floor((ROBOT_MAX_ROCK_VALUE - ROBOT_BASE_ROCK_VALUE) / ROBOT_ROCK_VALUE_INCREASE_PER_LEVEL + 0.0001))

func _upgrade_robot_speed():
    if robot_speed_upgrade_level >= _max_robot_speed_or_rest_level():
        return
    var cost = _robot_upgrade_price(ROBOT_SPEED_UPGRADE_BASE_COST, robot_speed_upgrade_level)
    if currency_stone < cost:
        hint_label.text = "Not enough stones for the Speed upgrade."
        return
    currency_stone -= cost
    robot_speed_upgrade_level += 1
    hint_label.text = "All robots' movement speed has been upgraded."
    _refresh_ui()

func _upgrade_robot_rock_value():
    if robot_rock_value_upgrade_level >= _max_robot_rock_value_level():
        return
    var cost = _robot_upgrade_price(ROBOT_ROCK_VALUE_UPGRADE_BASE_COST, robot_rock_value_upgrade_level)
    if currency_stone < cost:
        hint_label.text = "Not enough stones for the Stone Value upgrade."
        return
    currency_stone -= cost
    robot_rock_value_upgrade_level += 1
    hint_label.text = "All robots now deliver more valuable stones."
    _refresh_ui()

func _upgrade_robot_rest():
    if robot_rest_upgrade_level >= _max_robot_speed_or_rest_level():
        return
    var cost = _robot_upgrade_price(ROBOT_REST_UPGRADE_BASE_COST, robot_rest_upgrade_level)
    if currency_stone < cost:
        hint_label.text = "Not enough stones for the Rest upgrade."
        return
    currency_stone -= cost
    robot_rest_upgrade_level += 1
    for i in range(robots.size()):
        var bot = robots[i]
        if bot.get("resting", false):
            bot["wait"] = max(0.0, float(bot.get("wait", 0.0)) - ROBOT_TIME_REDUCTION_PER_LEVEL)
            if bot["wait"] <= 0.0:
                bot["resting"] = false
            robots[i] = bot
    hint_label.text = "All robots now have shorter rest times."
    _refresh_ui()

func _next_robot_capacity_upgrade_cost():
    return int(ceil(ROBOT_CAPACITY_UPGRADE_BASE_COST * pow(ROBOT_CAPACITY_UPGRADE_COST_GROWTH, robot_capacity_upgrade_level)))

func _upgrade_robot_capacity():
    var cost = _next_robot_capacity_upgrade_cost()
    if zeka_coins < cost:
        hint_label.text = "Not enough Zeka Coins to increase Robot Workshop capacity."
        return
    zeka_coins -= cost
    capacity += ROBOT_CAPACITY_UPGRADE_STEP
    robot_capacity_upgrade_level += 1
    hint_label.text = "Robot Workshop capacity increased to %d." % capacity
    _refresh_ui()

func _build_spawner():
    # Allow construction directly from the site button without entering Build mode.
    if spawner_built:
        hint_label.text = "The Stone Spawner has already been built."
        return
    if currency_stone < SPAWNER_BUILD_COST:
        hint_label.text = "You need 10 stones to build the Stone Spawner."
        return
    currency_stone -= SPAWNER_BUILD_COST
    spawner_built = true
    build_mode = false
    if is_instance_valid(spawner_entry_button):
        spawner_entry_button.visible = false
    if is_instance_valid(spawner_site_button):
        spawner_site_button.visible = false
    spawner_timer = _spawner_interval()
    hint_label.text = "Stone Spawner built. Automatic production has started."
    _refresh_ui()

func _round_up_two_decimals(value):
    # Display and timing values never show or use more than two decimals.
    return ceil(value * 100.0) / 100.0


func _spawner_interval():
    var interval = SPAWNER_BASE_INTERVAL - SPAWNER_INTERVAL_REDUCTION_PER_UPGRADE * spawner_upgrade_level
    interval = max(SPAWNER_MIN_INTERVAL, interval)
    # Each assigned robot compounds production speed by 20%; the interval
    # is rounded upward to hundredths and can never pass the one-second floor.
    interval /= pow(1.2, spawner_assigned_robots)
    interval = max(SPAWNER_MIN_INTERVAL, _round_up_two_decimals(interval))
    return interval


func _spawner_rate():
    # Preserve the rate-based UI while keeping its displayed precision consistent.
    return _round_up_two_decimals(1.0 / _spawner_interval())


func _next_spawner_upgrade_cost():
    return int(ceil(SPAWNER_UPGRADE_BASE_COST * pow(SPAWNER_UPGRADE_COST_GROWTH, spawner_upgrade_level)))

func _upgrade_spawner():
    if not spawner_built:
        hint_label.text = "Build the Stone Spawner first."
        return
    var cost = _next_spawner_upgrade_cost()
    if zeka_coins < cost:
        hint_label.text = "Not enough Zeka Coins to upgrade the Spawner."
        return
    zeka_coins -= cost
    spawner_upgrade_level += 1
    hint_label.text = "Spawner upgraded. The next production cycle will use the new rate."
    _refresh_ui()

func _assign_spawner_robot():
    if not spawner_built:
        hint_label.text = "Build the Stone Spawner first."
        return
    if spawner_assigned_robots >= SPAWNER_ROBOT_CAPACITY:
        hint_label.text = "Spawner is full. Maximum: 5 robots."
        return
    var available_robot_index = -1
    for i in range(robots.size()):
        if robots[i].get("state", "") == "idle" and not robots[i].get("carried", false):
            available_robot_index = i
            break
    if available_robot_index < 0:
        hint_label.text = "No available robot to assign."
        return
    var bot = robots[available_robot_index]
    bot["state"] = "spawner"
    bot["target"] = -1
    bot["carried"] = false
    bot["pos"] = Vector2(570 + (spawner_assigned_robots % 3 - 1) * 22, 425 + int(spawner_assigned_robots / 3) * 8)
    robots[available_robot_index] = bot
    spawner_assigned_robots += 1
    hint_label.text = "One robot assigned to the Spawner. Production speed increased by 20%."
    _refresh_ui()

func _remove_spawner_robot():
    if spawner_assigned_robots <= 0:
        hint_label.text = "There are no robots assigned to the Spawner."
        return
    for i in range(robots.size() - 1, -1, -1):
        var bot = robots[i]
        if bot.get("state", "") == "spawner":
            bot["state"] = "idle"
            bot["target"] = -1
            bot["carried"] = false
            bot["wait"] = 0.0
            bot["pos"] = Vector2(105, 455)
            bot["idle_since"] = OS.get_ticks_msec() / 1000.0
            robots[i] = bot
            spawner_assigned_robots -= 1
            _assign_idle_robots()
            hint_label.text = "One robot removed from the Spawner. Production speed updated."
            _refresh_ui()
            return
    spawner_assigned_robots = 0
    _refresh_ui()


func _set_button_enabled(button, enabled):
    if not is_instance_valid(button):
        return
    button.disabled = not enabled
    # Disabled and enabled states must never retain stale tint from a previous
    # balance/level refresh. The disabled StyleBox supplies the muted surface;
    # modulate is reset explicitly whenever affordability changes.
    button.modulate = Color(1.0, 1.0, 1.0, 1.0) if enabled else Color(0.58, 0.60, 0.62, 1.0)

func _refresh_robot_upgrade_buttons():
    var levels = [robot_speed_upgrade_level, robot_rock_value_upgrade_level, robot_rest_upgrade_level]
    var bases = [ROBOT_SPEED_UPGRADE_BASE_COST, ROBOT_ROCK_VALUE_UPGRADE_BASE_COST, ROBOT_REST_UPGRADE_BASE_COST]
    var buttons = [robot_speed_upgrade_button, robot_rock_value_upgrade_button, robot_rest_upgrade_button]
    var detail_labels = [robot_speed_upgrade_detail, robot_rock_value_upgrade_detail, robot_rest_upgrade_detail]
    var limits = [_max_robot_speed_or_rest_level(), _max_robot_rock_value_level(), _max_robot_speed_or_rest_level()]
    var names = ["Speed", "Stone Value", "Rest"]
    var details = [
        "%.2f  ->  %.2f" % [1.0 + ROBOT_TIME_REDUCTION_PER_LEVEL * robot_speed_upgrade_level, 1.0 + ROBOT_TIME_REDUCTION_PER_LEVEL * (robot_speed_upgrade_level + 1)],
        "%.2f  ->  %.2f" % [_robot_rock_value(), min(ROBOT_MAX_ROCK_VALUE, ROBOT_BASE_ROCK_VALUE + ROBOT_ROCK_VALUE_INCREASE_PER_LEVEL * (robot_rock_value_upgrade_level + 1))],
        "%.2fs  ->  %.2fs" % [_robot_rest_seconds(), max(ROBOT_MIN_REST_SECONDS, ROBOT_BASE_REST_SECONDS - ROBOT_TIME_REDUCTION_PER_LEVEL * (robot_rest_upgrade_level + 1))]
    ]
    for i in range(buttons.size()):
        var button = buttons[i]
        var detail_label = detail_labels[i]
        if not is_instance_valid(button) or not is_instance_valid(detail_label):
            continue
        if levels[i] >= limits[i]:
            detail_label.text = names[i] + "\nMAX LEVEL"
            button.text = "MAX"
            _set_button_enabled(button, false)
        else:
            var cost = _robot_upgrade_price(bases[i], levels[i])
            detail_label.text = names[i] + "\n" + details[i]
            button.text = "%d Stones" % cost
            _set_button_enabled(button, currency_stone >= cost)



func _refresh_ui():
    if not is_instance_valid(stone_counter_label) or not is_instance_valid(zeka_counter_label):
        return
    stone_counter_label.text = "S  STONE: %d" % int(floor(currency_stone))
    zeka_counter_label.text = "Z  ZEKA: %d" % zeka_coins
    if is_instance_valid(prestige_counter_label):
        prestige_counter_label.text = "P  PRESTIGE: %d" % prestige_count
    var current_level = prestige_count + 1
    var level_cap = _level_cap_for_prestige(prestige_count)
    var level_progress = clamp(float(total_delivered) / float(level_cap), 0.0, 1.0)
    if is_instance_valid(level_bar_fill):
        level_bar_fill.rect_size = Vector2(354.0 * level_progress, 18.0)
    if is_instance_valid(level_label):
        level_label.text = "Level %d  |  %d%%  |  %d / %d" % [current_level, int(floor(level_progress * 100.0)), total_delivered, level_cap]
    var level_completed = total_delivered >= level_cap
    if is_instance_valid(prestige_hud_icon):
        prestige_hud_icon.modulate = Color(1.0, 0.88, 0.48, 1.0) if level_completed else Color(0.38, 0.40, 0.43, 1.0)
    if is_instance_valid(prestige_button):
        _set_button_enabled(prestige_button, level_completed)
    if is_instance_valid(robot_upgrade_info_label):
        robot_upgrade_info_label.text = "Active Robots: %d\nTravel Time: %.2f sec | Level %d\nStone Value Upgrade — Level %d\nRest at Cave Entrance: %.2f sec | Level %d" % [robots.size(), _robot_travel_seconds(), robot_speed_upgrade_level, robot_rock_value_upgrade_level, _robot_rest_seconds(), robot_rest_upgrade_level]
    _refresh_robot_upgrade_buttons()
    if is_instance_valid(robot_cost_label):
        robot_cost_label.text = "%d / %d robots\nNext: %d stones" % [robots.size(), capacity, _next_robot_cost()]
    if is_instance_valid(robot_button):
        robot_button.text = "BUY ROBOT\n%d STONES" % _next_robot_cost()
        _set_button_enabled(robot_button, robots.size() < capacity and currency_stone >= _next_robot_cost())
    if is_instance_valid(robot_capacity_label):
        robot_capacity_label.text = "%d / %d robots\nNext upgrade: +%d" % [robots.size(), capacity, ROBOT_CAPACITY_UPGRADE_STEP]
    if is_instance_valid(robot_capacity_upgrade_button):
        robot_capacity_upgrade_button.text = "UPGRADE\n%d ZEKA COINS" % _next_robot_capacity_upgrade_cost()
        _set_button_enabled(robot_capacity_upgrade_button, zeka_coins >= _next_robot_capacity_upgrade_cost())
    if is_instance_valid(spawner_rate_label):
        spawner_rate_label.text = "%.2f /s" % _spawner_rate()
    if is_instance_valid(spawner_worker_label):
        spawner_worker_label.text = "%d / %d" % [spawner_assigned_robots, SPAWNER_ROBOT_CAPACITY]
    if is_instance_valid(spawner_upgrade_info_label):
        spawner_upgrade_info_label.text = "Production interval\n%.2f sec  •  Level %d" % [_spawner_interval(), spawner_upgrade_level]
    if is_instance_valid(spawner_upgrade_button):
        _set_button_enabled(spawner_upgrade_button, spawner_built and zeka_coins >= _next_spawner_upgrade_cost())
        spawner_upgrade_button.text = "UPGRADE\n%d ZEKA COINS" % _next_spawner_upgrade_cost()
    if is_instance_valid(spawner_robot_button):
        var available_robots = 0
        for bot in robots:
            if bot.get("state", "") == "idle" and not bot.get("carried", false):
                available_robots += 1
        _set_button_enabled(spawner_robot_button, spawner_built and available_robots > 0 and spawner_assigned_robots < SPAWNER_ROBOT_CAPACITY)
        spawner_robot_button.text = "+"
    if is_instance_valid(spawner_remove_robot_button):
        _set_button_enabled(spawner_remove_robot_button, spawner_built and spawner_assigned_robots > 0)
        spawner_remove_robot_button.text = "−"
    if is_instance_valid(build_prestige_value_label):
        build_prestige_value_label.text = "%d" % SPAWNER_prestige_REQUIREMENT
    if is_instance_valid(build_stone_value_label):
        build_stone_value_label.text = "%d" % SPAWNER_BUILD_COST
    if is_instance_valid(build_status_label):
        if spawner_built:
            build_status_label.text = "BUILT  •  Stone Spawner is already constructed"
            build_status_label.add_color_override("font_color", Color(0.58, 0.88, 0.61))
        elif prestige_count < SPAWNER_prestige_REQUIREMENT:
            build_status_label.text = "LOCKED  •  Reach Prestige %d to unlock" % SPAWNER_prestige_REQUIREMENT
            build_status_label.add_color_override("font_color", Color(0.96, 0.63, 0.48))
        elif currency_stone < SPAWNER_BUILD_COST:
            build_status_label.text = "Need %d more stones  •  Tap the hammer at the site" % (SPAWNER_BUILD_COST - currency_stone)
            build_status_label.add_color_override("font_color", Color(0.96, 0.72, 0.48))
        else:
            build_status_label.text = "AVAILABLE  •  Tap the hammer at the site to build"
            build_status_label.add_color_override("font_color", Color(0.67, 0.91, 0.68))
    if is_instance_valid(prestige_button):
        prestige_button.text = ""
    if is_instance_valid(prestige_panel) and prestige_panel.visible:
        _refresh_prestige_panel()
    if is_instance_valid(spawner_site_button):
        # Keep the site tappable so an insufficient balance can show a clear hint.
        # It is visually active whenever the player can afford direct construction.
        var can_construct_spawner = not spawner_built and prestige_count >= SPAWNER_prestige_REQUIREMENT and currency_stone >= SPAWNER_BUILD_COST
        spawner_site_button.disabled = false
        spawner_site_button.modulate = Color(1.0, 1.0, 1.0, 1.0) if can_construct_spawner else Color(0.52, 0.54, 0.56, 1.0)
        spawner_site_button.text = "🔨\\n%d 🪨" % SPAWNER_BUILD_COST
        spawner_site_button.visible = not spawner_built
    if is_instance_valid(build_button):
        build_button.modulate = Color(1.0, 0.86, 0.56, 1.0) if build_mode else Color(1.0, 1.0, 1.0, 1.0)
    if is_instance_valid(spawner_entry_button):
        # The building is represented only by its fixed map location, not a duplicate top button.
        spawner_entry_button.visible = false

func _set_camera_x(next_x):
    camera_x = clamp(float(next_x), 0.0, float(WORLD_W - SCREEN_W))
    position.x = -camera_x

func _begin_camera_drag(screen_x, screen_y):
    if screen_y <= 190.0 or screen_y >= 1145.0 or _any_panel_open():
        camera_dragging = false
        return false
    camera_dragging = true
    camera_last_x = float(screen_x)
    return true

func _move_camera_drag(delta_x):
    if not camera_dragging:
        return
    _set_camera_x(camera_x - float(delta_x))

func _end_camera_drag():
    camera_dragging = false

func _input(event):
    if event is InputEventScreenTouch:
        if event.pressed:
            touch_start_position = event.position
            _begin_camera_drag(event.position.x, event.position.y)
        else:
            if not camera_dragging or event.position.distance_to(touch_start_position) < 12.0:
                _handle_world_tap(event.position)
            _end_camera_drag()
        return
    if event is InputEventScreenDrag and camera_dragging:
        _move_camera_drag(event.relative.x)
        get_tree().set_input_as_handled()
        return
    if event is InputEventMouseButton and event.button_index == BUTTON_LEFT and event.pressed:
        _handle_world_tap(event.position)

func _handle_world_tap(screen_position):
    var world_point = Vector2(screen_position.x + camera_x, screen_position.y)
    # World-space construction controls are handled explicitly for touch devices.
    # This avoids relying on Control GUI hit-testing for a Button parented to Node2D.
    var spawner_site_rect = Rect2(spawner_position + Vector2(-66.0, -26.0), Vector2(132.0, 52.0))
    if not spawner_built and spawner_site_rect.has_point(world_point):
        _request_build_spawner()
        get_tree().set_input_as_handled()
        return
    var robot_house_rect = Rect2(275.0, 365.0, 150.0, 110.0)
    if robot_house_rect.has_point(world_point):
        _open_robot_shop()
        get_tree().set_input_as_handled()
        return
    if spawner_built:
        var spawner_rect = Rect2(spawner_position - Vector2(85.0, 37.5), Vector2(170.0, 75.0))
        if spawner_rect.has_point(world_point):
            _close_panels()
            upgrade_panel.visible = true
            _refresh_ui()
            get_tree().set_input_as_handled()

func _any_panel_open():
    return shop_panel.visible or premium_shop_panel.visible or build_panel.visible or upgrade_panel.visible or prestige_panel.visible or robot_upgrade_panel.visible

func _process(delta):
    autosave_elapsed += delta
    if autosave_elapsed >= AUTOSAVE_INTERVAL:
        autosave_elapsed = 0.0
        _save_game()
    var step = min(delta, 0.04)
    _process_spawner(step)
    _process_spawner_rocks(step)
    _process_ground_rocks(step)
    _assign_idle_robots()
    _process_robots(step)
    _process_flying_rocks(step)
    _process_reward_popups(step)
    _process_cave_rocks(step)
    _process_bulldozer(step)
    _update_bulldozer_audio()
    _refresh_ui()
    update()

func _notification(what):
    if what == NOTIFICATION_WM_FOCUS_OUT or what == NOTIFICATION_PREDELETE or what == NOTIFICATION_WM_GO_BACK_REQUEST or what == NOTIFICATION_WM_QUIT_REQUEST:
        _save_game()

func _exit_tree():
    _save_game()

func _encode_save_value(value):
    if typeof(value) == TYPE_VECTOR2:
        return {"__zekacity_type": "Vector2", "x": value.x, "y": value.y}
    if typeof(value) == TYPE_ARRAY:
        var encoded_array = []
        for item in value:
            encoded_array.append(_encode_save_value(item))
        return encoded_array
    if typeof(value) == TYPE_DICTIONARY:
        var encoded_dictionary = {}
        for key in value.keys():
            encoded_dictionary[str(key)] = _encode_save_value(value[key])
        return encoded_dictionary
    return value

func _decode_save_value(value):
    if typeof(value) == TYPE_ARRAY:
        var decoded_array = []
        for item in value:
            decoded_array.append(_decode_save_value(item))
        return decoded_array
    if typeof(value) == TYPE_DICTIONARY:
        if value.get("__zekacity_type", "") == "Vector2":
            return Vector2(float(value.get("x", 0.0)), float(value.get("y", 0.0)))
        var decoded_dictionary = {}
        for key in value.keys():
            decoded_dictionary[key] = _decode_save_value(value[key])
        return decoded_dictionary
    return value

func _save_game():
    var data = {
        "version": SAVE_VERSION,
        "currency_stone": currency_stone,
        "zeka_coins": zeka_coins,
        "ground_rocks": ground_rocks,
        "flying_rocks": flying_rocks,
        "spawner_falling_rocks": spawner_falling_rocks,
        "cave_rocks": cave_rocks,
        "robots": robots,
        "bulldozer_active": bulldozer_active,
        "bulldozer_x": bulldozer_x,
        "bulldozer_timer": bulldozer_timer,
        "bulldozer_animation_time": bulldozer_animation_time,
        "camera_x": camera_x,
        "spawner_built": spawner_built,
        "spawner_position": spawner_position,
        "spawner_timer": spawner_timer,
        "spawner_upgrade_level": spawner_upgrade_level,
        "spawner_assigned_robots": spawner_assigned_robots,
        "total_delivered": total_delivered,
        "capacity": capacity,
        "robot_speed_upgrade_level": robot_speed_upgrade_level,
        "robot_rock_value_upgrade_level": robot_rock_value_upgrade_level,
        "robot_rest_upgrade_level": robot_rest_upgrade_level,
        "robot_capacity_upgrade_level": robot_capacity_upgrade_level,
        "prestige_count": prestige_count
    }
    var file = File.new()
    var error = file.open(SAVE_FILE_PATH, File.WRITE)
    if error != OK:
        push_warning("ZekaCity autosave could not open save file: %s" % error)
        return false
    file.store_string(JSON.print(_encode_save_value(data)))
    file.close()
    return true

func _load_game():
    var file = File.new()
    if not file.file_exists(SAVE_FILE_PATH):
        return false
    if file.open(SAVE_FILE_PATH, File.READ) != OK:
        return false
    var parsed = JSON.parse(file.get_as_text())
    file.close()
    if parsed.error != OK or typeof(parsed.result) != TYPE_DICTIONARY:
        push_warning("ZekaCity save is invalid; starting a new game.")
        return false
    var data = parsed.result
    if int(data.get("version", 0)) != SAVE_VERSION:
        push_warning("ZekaCity save version is unsupported; starting a new game.")
        return false
    data = _decode_save_value(data)
    currency_stone = float(data.get("currency_stone", STARTING_CURRENCY))
    zeka_coins = int(data.get("zeka_coins", 0))
    ground_rocks = data.get("ground_rocks", [])
    flying_rocks = data.get("flying_rocks", [])
    spawner_falling_rocks = data.get("spawner_falling_rocks", [])
    cave_rocks = data.get("cave_rocks", [])
    robots = data.get("robots", [])
    bulldozer_active = bool(data.get("bulldozer_active", false))
    bulldozer_x = float(data.get("bulldozer_x", 38.0))
    bulldozer_timer = float(data.get("bulldozer_timer", BULLDOZER_INTERVAL_SECONDS))
    bulldozer_animation_time = float(data.get("bulldozer_animation_time", 0.0))
    camera_x = float(data.get("camera_x", 0.0))
    position.x = -camera_x
    build_mode = false
    held_button = ""
    camera_dragging = false
    spawner_built = bool(data.get("spawner_built", false))
    spawner_position = data.get("spawner_position", Vector2(570.0, 420.0))
    spawner_timer = float(data.get("spawner_timer", 0.0))
    spawner_upgrade_level = int(data.get("spawner_upgrade_level", 0))
    spawner_assigned_robots = int(data.get("spawner_assigned_robots", 0))
    total_delivered = int(data.get("total_delivered", 0))
    capacity = int(data.get("capacity", STARTING_ROBOT_CAPACITY))
    robot_speed_upgrade_level = int(data.get("robot_speed_upgrade_level", 0))
    robot_rock_value_upgrade_level = int(data.get("robot_rock_value_upgrade_level", 0))
    robot_rest_upgrade_level = int(data.get("robot_rest_upgrade_level", 0))
    robot_capacity_upgrade_level = int(data.get("robot_capacity_upgrade_level", 0))
    prestige_count = int(data.get("prestige_count", 0))
    for i in range(ground_rocks.size()):
        ground_rocks[i]["reserved_by"] = -1
    for i in range(robots.size()):
        var bot = robots[i]
        if bot.get("state", "") == "to_rock":
            var target_index = int(bot.get("target", -1))
            if target_index >= 0 and target_index < ground_rocks.size():
                ground_rocks[target_index]["reserved_by"] = i
        robots[i] = bot
    return true

func _setup_bulldozer_audio():
    var generator = AudioStreamGenerator.new()
    generator.mix_rate = 22050
    generator.buffer_length = 0.12
    bulldozer_audio_player = AudioStreamPlayer.new()
    bulldozer_audio_player.stream = generator
    bulldozer_audio_player.volume_db = -18.0
    add_child(bulldozer_audio_player)
    bulldozer_audio_player.play()
    bulldozer_audio_playback = bulldozer_audio_player.get_stream_playback()
    _update_bulldozer_audio()

func _update_bulldozer_audio():
    if bulldozer_audio_player == null:
        return
    if bulldozer_active:
        if not bulldozer_audio_player.playing:
            bulldozer_audio_player.play()
            bulldozer_audio_playback = bulldozer_audio_player.get_stream_playback()
    else:
        if bulldozer_audio_player.playing:
            bulldozer_audio_player.stop()
            bulldozer_audio_playback = null
        return
    if bulldozer_audio_playback == null:
        return
    var frames = bulldozer_audio_playback.get_frames_available()
    if frames <= 0:
        return
    var samples = PoolVector2Array()
    for i in range(frames):
        bulldozer_audio_phase += 1.0
        var t = bulldozer_audio_phase / 22050.0
        var motor = sin(t * TAU * 72.0) * 0.48 + sin(t * TAU * 144.0) * 0.16
        var vibration = sin(t * TAU * 9.0) * 0.06
        var sample = clamp(motor + vibration, -0.7, 0.7)
        samples.append(Vector2(sample, sample))
    bulldozer_audio_playback.push_buffer(samples)

func _process_bulldozer(delta):
    if bulldozer_active:
        bulldozer_animation_time += delta
        bulldozer_x += BULLDOZER_SPEED * delta
        if bulldozer_x > CAVE_END_X - BULLDOZER_LENGTH:
            bulldozer_active = false
            bulldozer_x = 38.0
            _update_bulldozer_audio()
        return

    bulldozer_timer -= delta
    var scheduled_dispatch = bulldozer_timer <= 0.0
    var emergency_dispatch = cave_rocks.size() >= BULLDOZER_EMERGENCY_ROCK_THRESHOLD
    if scheduled_dispatch or emergency_dispatch:
        bulldozer_active = true
        bulldozer_x = 38.0
        bulldozer_timer = BULLDOZER_INTERVAL_SECONDS
        if emergency_dispatch and not scheduled_dispatch:
            hint_label.text = "Cave stone limit reached (100). Emergency bulldozer dispatched."
        else:
            hint_label.text = "Scheduled bulldozer run started."

func _spawner_rock_count():
    # Count both landed stones and stones currently falling from the spawner.
    return ground_rocks.size() + spawner_falling_rocks.size()

func _process_spawner(delta):
    if not spawner_built:
        return
    # Pause production at the world-rock cap; resume automatically when robots clear space.
    if _spawner_rock_count() >= MAX_GROUND_ROCKS:
        spawner_timer = min(spawner_timer, _spawner_interval())
        return
    spawner_timer -= delta
    if spawner_timer <= 0.0:
        # Release a fresh stone from the spawner's visible outlet.
        spawner_falling_rocks.append({
            "pos": _spawner_outlet_position(),
            "vel": Vector2(rand_range(5.0, 18.0), 12.0),
            "rotation": 0.0,
            "spin": rand_range(-3.0, 3.0)
        })
        spawner_timer = _spawner_interval()

func _process_spawner_rocks(delta):
    for i in range(spawner_falling_rocks.size() - 1, -1, -1):
        var rock = spawner_falling_rocks[i]
        rock["vel"].y += GRAVITY * delta
        rock["pos"] += rock["vel"] * delta
        rock["rotation"] += rock["spin"] * delta
        if rock["pos"].y + ROCK_RADIUS >= SURFACE_Y - 9.0:
            var landing_pos = Vector2(rock["pos"].x, SURFACE_Y - 9.0 - ROCK_RADIUS)
            ground_rocks.append({
                "pos": landing_pos,
                "radius": ROCK_RADIUS,
                "vel": Vector2(rock["vel"].x * 0.55, -abs(rock["vel"].y) * 0.12),
                "rotation": rock["rotation"],
                "reserved_by": -1
            })
            spawner_falling_rocks.remove(i)
            _assign_idle_robots()
        else:
            spawner_falling_rocks[i] = rock

func _process_ground_rocks(delta):
    # Small fixed substeps keep falling stones from tunnelling through the ground or each other.
    var substeps = 3
    var step = delta / float(substeps)
    var floor_y = SURFACE_Y - 9.0
    for substep in range(substeps):
        for i in range(ground_rocks.size()):
            var rock = ground_rocks[i]
            var velocity = rock.get("vel", Vector2.ZERO)
            velocity.y += GRAVITY * step
            rock["pos"] += velocity * step
            rock["rotation"] = float(rock.get("rotation", 0.0)) + velocity.x / max(ROCK_RADIUS, 1.0) * step
            var radius = float(rock.get("radius", ROCK_RADIUS))
            if rock["pos"].y + radius > floor_y:
                rock["pos"].y = floor_y - radius
                if velocity.y > 0.0:
                    velocity.y = -velocity.y * SURFACE_ROCK_RESTITUTION
                velocity.x *= pow(SURFACE_ROCK_FRICTION, step * 60.0)
                if abs(velocity.y) < 10.0:
                    velocity.y = 0.0
            if rock["pos"].x < radius:
                rock["pos"].x = radius
                velocity.x = abs(velocity.x) * SURFACE_ROCK_RESTITUTION
            elif rock["pos"].x > WORLD_W - radius:
                rock["pos"].x = WORLD_W - radius
                velocity.x = -abs(velocity.x) * SURFACE_ROCK_RESTITUTION
            rock["vel"] = velocity
            ground_rocks[i] = rock

        # Resolve stone-to-stone contact so new stones roll against and pile on older ones.
        for i in range(ground_rocks.size()):
            var a = ground_rocks[i]
            for j in range(i + 1, ground_rocks.size()):
                var b = ground_rocks[j]
                var offset = b["pos"] - a["pos"]
                var distance = offset.length()
                var min_distance = float(a.get("radius", ROCK_RADIUS)) + float(b.get("radius", ROCK_RADIUS))
                if distance >= min_distance:
                    continue
                var normal = offset / distance if distance > 0.001 else Vector2(1.0, 0.0)
                var overlap = min_distance - distance
                a["pos"] -= normal * overlap * 0.5
                b["pos"] += normal * overlap * 0.5
                var relative_velocity = b.get("vel", Vector2.ZERO) - a.get("vel", Vector2.ZERO)
                var normal_speed = relative_velocity.dot(normal)
                if normal_speed < 0.0:
                    var impulse = -(1.0 + SURFACE_ROCK_RESTITUTION) * normal_speed * 0.5
                    a["vel"] -= normal * impulse
                    b["vel"] += normal * impulse
                    var tangent = Vector2(-normal.y, normal.x)
                    var tangent_speed = relative_velocity.dot(tangent)
                    var friction_impulse = tangent_speed * (1.0 - SURFACE_ROCK_FRICTION) * 0.5
                    a["vel"] += tangent * friction_impulse
                    b["vel"] -= tangent * friction_impulse
                ground_rocks[i] = a
                ground_rocks[j] = b

        # Pair separation can push a stone through the floor after the first clamp.
        # Re-apply world boundaries after collision resolution on every substep.
        for i in range(ground_rocks.size()):
            var rock = ground_rocks[i]
            var radius = float(rock.get("radius", ROCK_RADIUS))
            var velocity = rock.get("vel", Vector2.ZERO)
            if rock["pos"].y + radius > floor_y:
                rock["pos"].y = floor_y - radius
                if velocity.y > 0.0:
                    velocity.y = -velocity.y * SURFACE_ROCK_RESTITUTION
            if rock["pos"].x < radius:
                rock["pos"].x = radius
                velocity.x = abs(velocity.x) * SURFACE_ROCK_RESTITUTION
            elif rock["pos"].x > WORLD_W - radius:
                rock["pos"].x = WORLD_W - radius
                velocity.x = -abs(velocity.x) * SURFACE_ROCK_RESTITUTION
            rock["vel"] = velocity
            ground_rocks[i] = rock

    for i in range(ground_rocks.size()):
        var rock = ground_rocks[i]
        var velocity = rock.get("vel", Vector2.ZERO)
        if abs(velocity.x) < 0.08:
            velocity.x = 0.0
        if abs(velocity.y) < 0.08:
            velocity.y = 0.0
        rock["vel"] = velocity
        ground_rocks[i] = rock

func _process_robots(delta):
    for i in range(robots.size()):
        var bot = robots[i]
        bot["throw_anim"] = max(0.0, float(bot.get("throw_anim", 0.0)) - delta)
        if bot.get("state", "") == "spawner":
            robots[i] = bot
            continue
        bot["wait"] = max(0.0, bot["wait"] - delta)
        if bot["wait"] <= 0.0 and bot.get("resting", false):
            bot["resting"] = false
        if bot["wait"] > 0.0:
            robots[i] = bot
            continue
        if bot["state"] == "search" or bot["state"] == "idle":
            bot["state"] = "idle"
        elif bot["state"] == "to_rock":
            var target_index = int(bot["target"])
            if target_index < 0 or target_index >= ground_rocks.size():
                bot["state"] = "idle"
                bot["target"] = -1
                bot["idle_since"] = OS.get_ticks_msec() / 1000.0
            else:
                var target_pos = ground_rocks[target_index]["pos"]
                var previous_bot_pos = bot["pos"]
                bot["pos"] = _move_toward(bot["pos"], Vector2(target_pos.x, bot["pos"].y), _robot_move_speed() * delta)
                var walked_distance = bot["pos"].distance_to(previous_bot_pos)
                bot["walk_phase"] = float(bot.get("walk_phase", 0.0)) + walked_distance * 0.22
                if abs(target_pos.x - bot["pos"].x) > 1.0:
                    bot["facing"] = sign(target_pos.x - bot["pos"].x)
                _push_surface_rocks_from_robot(bot, delta, target_index, previous_bot_pos)
                if abs(bot["pos"].x - target_pos.x) < 14.0 and abs(bot["pos"].y - target_pos.y) <= ROCK_RADIUS + 14.0:
                    ground_rocks.remove(target_index)
                    _adjust_targets_after_removal(target_index)
                    bot["carried"] = true
                    bot["state"] = "to_shaft"
                    bot["target"] = -1
                    bot["wait"] = 0.2
                    bot["resting"] = false
        elif bot["state"] == "to_shaft":
            var shaft_target = ROBOT_CAVE_DROP_TARGET
            var previous_bot_pos = bot["pos"]
            bot["pos"] = _move_toward(bot["pos"], Vector2(shaft_target.x, bot["pos"].y), _robot_move_speed() * delta)
            bot["walk_phase"] = float(bot.get("walk_phase", 0.0)) + bot["pos"].distance_to(previous_bot_pos) * 0.22
            if abs(shaft_target.x - bot["pos"].x) > 1.0:
                bot["facing"] = sign(shaft_target.x - bot["pos"].x)
            if abs(bot["pos"].x - shaft_target.x) < 18.0:
                bot["state"] = "throw"
                bot["wait"] = 0.35
        elif bot["state"] == "throw":
            bot["facing"] = -1.0
            bot["throw_anim"] = 0.06
            flying_rocks.append({
                "pos": bot["pos"] + Vector2(-24, -12),
                "vel": ROBOT_THROW_VELOCITY,
                "radius": ROCK_RADIUS,
                "accepted": false,
                "settled": false
            })
            bot["carried"] = false
            bot["state"] = "idle"
            bot["idle_since"] = OS.get_ticks_msec() / 1000.0
            bot["wait"] = _robot_rest_seconds()
            bot["resting"] = true
        robots[i] = bot

func _push_surface_rocks_from_robot(bot, delta, target_index, previous_bot_pos):
    # A robot pushes nearby loose stones as it walks, but never pushes its reserved pickup target.
    var movement = bot["pos"] - previous_bot_pos
    if movement.length_squared() < 0.0001:
        return
    var move_direction = movement.normalized()
    var robot_radius = 10.0
    var contact_distance = robot_radius + ROCK_RADIUS + 2.0
    for rock_index in range(ground_rocks.size()):
        if rock_index == target_index:
            continue
        var rock = ground_rocks[rock_index]
        var offset = rock["pos"] - bot["pos"]
        var distance = offset.length()
        if distance >= contact_distance:
            continue
        var push_direction = offset.normalized() if distance > 0.001 else move_direction
        var push_strength = clamp((contact_distance - distance) / contact_distance, 0.0, 1.0)
        var velocity = rock.get("vel", Vector2.ZERO)
        velocity += (push_direction * 52.0 + move_direction * 28.0) * push_strength * delta * 60.0
        velocity.y -= 8.0 * push_strength
        rock["vel"] = velocity
        ground_rocks[rock_index] = rock

func _assign_idle_robots():
    var free_robots = []
    var free_rocks = []
    for i in range(robots.size()):
        if robots[i]["state"] == "idle" or robots[i]["state"] == "search":
            free_robots.append(i)
    for i in range(ground_rocks.size()):
        if int(ground_rocks[i].get("reserved_by", -1)) < 0:
            free_rocks.append(i)

    # Assign the nearest available robot/rock pair; an occupied rock cannot be claimed twice.
    while not free_robots.empty() and not free_rocks.empty():
        var best_robot = -1
        var best_rock = -1
        var best_distance = 1.0e20
        var best_idle_time = 1.0e20
        for ri in free_robots:
            var bot = robots[ri]
            for rock_index in free_rocks:
                var distance = bot["pos"].distance_squared_to(ground_rocks[rock_index]["pos"])
                var idle_time = float(bot.get("idle_since", 0.0))
                if distance < best_distance or (abs(distance - best_distance) < 0.001 and idle_time < best_idle_time):
                    best_distance = distance
                    best_idle_time = idle_time
                    best_robot = ri
                    best_rock = rock_index
        if best_robot < 0 or best_rock < 0:
            break
        var assigned_bot = robots[best_robot]
        assigned_bot["target"] = best_rock
        assigned_bot["state"] = "to_rock"
        assigned_bot["idle_since"] = 0.0
        robots[best_robot] = assigned_bot
        ground_rocks[best_rock]["reserved_by"] = best_robot
        free_robots.erase(best_robot)
        free_rocks.erase(best_rock)

func _adjust_targets_after_removal(removed_index):
    for i in range(robots.size()):
        var bot = robots[i]
        if bot["state"] == "to_rock":
            if int(bot["target"]) > removed_index:
                bot["target"] = int(bot["target"]) - 1
            elif int(bot["target"]) == removed_index:
                bot["target"] = -1
                bot["state"] = "idle"
                bot["idle_since"] = OS.get_ticks_msec() / 1000.0
        robots[i] = bot

func _move_toward(from_pos, to_pos, distance):
    var offset = to_pos - from_pos
    if offset.length() <= distance:
        return to_pos
    return from_pos + offset.normalized() * distance

func _process_flying_rocks(delta):
    # Iterate backwards so a rock can leave this temporary list as soon as it enters the cave.
    for i in range(flying_rocks.size() - 1, -1, -1):
        var rock = flying_rocks[i]
        var previous = rock["pos"]
        rock["vel"].y += GRAVITY * delta
        rock["pos"] += rock["vel"] * delta
        if not rock["accepted"] and _crossed_cave_gate(previous, rock["pos"]):
            total_delivered += 1
            var earned_value = _robot_rock_value()
            currency_stone += earned_value
            hint_label.text = ""
            _spawn_reward_popup(rock["pos"], earned_value)
            # After crossing the gate, this rock joins the shared cave physics simulation.
            var cave_entry_position = rock["pos"]
            cave_entry_position.x = CAVE_START_X + ROCK_RADIUS + 0.1
            cave_rocks.append({
                "pos": cave_entry_position,
                "vel": rock["vel"],
                "radius": ROCK_RADIUS
            })
            flying_rocks.remove(i)
            continue
        flying_rocks[i] = rock


func _spawn_reward_popup(world_position, amount):
    var popup = Label.new()
    popup.text = "+%.2f" % amount
    popup.rect_position = world_position + Vector2(-34.0, -30.0)
    popup.rect_size = Vector2(88.0, 24.0)
    popup.align = Label.ALIGN_CENTER
    popup.add_color_override("font_color", Color(1.0, 0.91, 0.48, 1.0))
    popup.add_constant_override("outline_size", 2)
    popup.add_color_override("font_color_outline", Color(0.12, 0.09, 0.05, 1.0))
    add_child(popup)
    reward_popups.append({"node": popup, "remaining": 0.65, "duration": 0.65})


func _process_reward_popups(delta):
    for i in range(reward_popups.size() - 1, -1, -1):
        var popup_data = reward_popups[i]
        var popup = popup_data["node"]
        if not is_instance_valid(popup):
            reward_popups.remove(i)
            continue
        popup_data["remaining"] -= delta
        popup.rect_position.y -= 24.0 * delta
        popup.modulate.a = clamp(popup_data["remaining"] / popup_data["duration"], 0.0, 1.0)
        if popup_data["remaining"] <= 0.0:
            popup.queue_free()
            reward_popups.remove(i)
        else:
            reward_popups[i] = popup_data


func _process_cave_rocks(delta):
    # Fixed substeps reduce tunnelling and keep the rock pile stable at ordinary play speeds.
    var substeps = 4
    var step = delta / float(substeps)
    for substep in range(substeps):
        for i in range(cave_rocks.size()):
            var rock = cave_rocks[i]
            rock["vel"].y += GRAVITY * step
            rock["pos"] += rock["vel"] * step
            # Resolve the sloped ceiling using its surface normal, not a vertical snap.
            var roof_x = clamp(rock["pos"].x, CAVE_START_X, CAVE_END_X)
            var roof_y = _cave_roof_y(roof_x)
            var roof_slope = (_cave_roof_y(min(roof_x + 1.0, CAVE_END_X)) - _cave_roof_y(max(roof_x - 1.0, CAVE_START_X))) * 0.5
            var roof_inward = Vector2(-roof_slope, 1.0).normalized()
            var roof_distance = (rock["pos"].y - roof_y) / sqrt(1.0 + roof_slope * roof_slope)
            if roof_distance < ROCK_RADIUS:
                rock["pos"] += roof_inward * (ROCK_RADIUS - roof_distance + 0.02)
                var roof_normal_speed = rock["vel"].dot(roof_inward)
                if roof_normal_speed < 0.0:
                    rock["vel"] -= roof_inward * ((1.0 + CAVE_ROCK_RESTITUTION) * roof_normal_speed)
                    var roof_tangent = Vector2(roof_inward.y, -roof_inward.x)
                    rock["vel"] -= roof_tangent * rock["vel"].dot(roof_tangent) * (1.0 - CAVE_ROCK_FRICTION) * 0.35

            # Follow the visible lower rock wall from the mouth into the chamber.
            var floor_x = clamp(rock["pos"].x, CAVE_START_X, CAVE_END_X)
            var floor_y = _cave_floor_y(floor_x)
            if rock["pos"].y + ROCK_RADIUS > floor_y:
                rock["pos"].y = floor_y - ROCK_RADIUS
                if abs(rock["vel"].y) > 22.0:
                    rock["vel"].y = -rock["vel"].y * CAVE_ROCK_RESTITUTION
                else:
                    rock["vel"].y = 0.0
                rock["vel"].x *= CAVE_ROCK_FRICTION

            # Solid walls keep rocks inside the shortened underground tunnel.
            if rock["pos"].x - ROCK_RADIUS < CAVE_START_X:
                rock["pos"].x = CAVE_START_X + ROCK_RADIUS
                if rock["vel"].x < 0.0:
                    rock["vel"].x = -rock["vel"].x * CAVE_ROCK_RESTITUTION
                rock["vel"].y *= CAVE_ROCK_FRICTION
            elif rock["pos"].x + ROCK_RADIUS > CAVE_END_X:
                rock["pos"].x = CAVE_END_X - ROCK_RADIUS
                if rock["vel"].x > 0.0:
                    rock["vel"].x = -rock["vel"].x * CAVE_ROCK_RESTITUTION
                rock["vel"].y *= CAVE_ROCK_FRICTION
            cave_rocks[i] = rock

        # Two solver passes per substep reduce residual overlap in dense rock piles.
        for collision_pass in range(2):
            # Spatial buckets avoid testing every rock against every other rock.
            var buckets = {}
            var cell_size = ROCK_RADIUS * 2.2
            for rock_index in range(cave_rocks.size()):
                var cell_x = int(floor(cave_rocks[rock_index]["pos"].x / cell_size))
                var cell_y = int(floor(cave_rocks[rock_index]["pos"].y / cell_size))
                var cell_key = cell_x * 1000 + cell_y
                if not buckets.has(cell_key):
                    buckets[cell_key] = []
                var cell_items = buckets[cell_key]
                cell_items.append(rock_index)
                buckets[cell_key] = cell_items
    
            for i in range(cave_rocks.size()):
                var a = cave_rocks[i]
                var cell_x = int(floor(a["pos"].x / cell_size))
                var cell_y = int(floor(a["pos"].y / cell_size))
                for offset_x in range(-1, 2):
                    for offset_y in range(-1, 2):
                        var cell_key = (cell_x + offset_x) * 1000 + cell_y + offset_y
                        if not buckets.has(cell_key):
                            continue
                        for j in buckets[cell_key]:
                            if j <= i:
                                continue
                            var b = cave_rocks[j]
                            var offset = b["pos"] - a["pos"]
                            var distance_squared = offset.length_squared()
                            var min_distance = ROCK_RADIUS * 2.0
                            if distance_squared < min_distance * min_distance:
                                var distance = sqrt(distance_squared)
                                var normal = Vector2(1, 0)
                                if distance > 0.001:
                                    normal = offset / distance
                                var overlap = min_distance - distance
                                a["pos"] -= normal * overlap * 0.5
                                b["pos"] += normal * overlap * 0.5
                                var relative_speed = (b["vel"] - a["vel"]).dot(normal)
                                if relative_speed < 0.0:
                                    var impulse = -(1.0 + CAVE_ROCK_RESTITUTION) * relative_speed * 0.5
                                    a["vel"] -= normal * impulse
                                    b["vel"] += normal * impulse
                                cave_rocks[j] = b
                cave_rocks[i] = a
    
        if bulldozer_active:
            _push_cave_rocks_with_bulldozer(step)

        # Pair separation and bulldozer contacts can move rocks beyond the
        # cave bounds after the initial integration pass. Re-apply the solid
        # cave constraints at the end of every substep.
        for rock_index in range(cave_rocks.size()):
            var bounded_rock = cave_rocks[rock_index]
            if bounded_rock["pos"].x - ROCK_RADIUS < CAVE_START_X:
                bounded_rock["pos"].x = CAVE_START_X + ROCK_RADIUS
                if bounded_rock["vel"].x < 0.0:
                    bounded_rock["vel"].x = -bounded_rock["vel"].x * CAVE_ROCK_RESTITUTION
            elif bounded_rock["pos"].x + ROCK_RADIUS > CAVE_END_X:
                bounded_rock["pos"].x = CAVE_END_X - ROCK_RADIUS
                if bounded_rock["vel"].x > 0.0:
                    bounded_rock["vel"].x = -bounded_rock["vel"].x * CAVE_ROCK_RESTITUTION
            var bounded_floor_y = _cave_floor_y(clamp(bounded_rock["pos"].x, CAVE_START_X, CAVE_END_X))
            if bounded_rock["pos"].y + ROCK_RADIUS > bounded_floor_y:
                bounded_rock["pos"].y = bounded_floor_y - ROCK_RADIUS
                if bounded_rock["vel"].y > 0.0:
                    bounded_rock["vel"].y = -bounded_rock["vel"].y * CAVE_ROCK_RESTITUTION
            cave_rocks[rock_index] = bounded_rock

    for i in range(cave_rocks.size()):
        var rock = cave_rocks[i]
        rock["vel"].x *= pow(CAVE_ROCK_FRICTION, delta * 8.0)
        cave_rocks[i] = rock

func _cave_floor_y(x):
    for i in range(cave_floor_points.size() - 1):
        var a = cave_floor_points[i]
        var b = cave_floor_points[i + 1]
        if x >= a.x and x <= b.x:
            var t = (x - a.x) / max(b.x - a.x, 0.001)
            return lerp(a.y, b.y, t)
    return CAVE_FLOOR

func _cave_roof_y(x):
    # Match the visible cave ceiling polyline and interpolate between its control points.
    var roof_points = cave_roof_points
    for i in range(roof_points.size() - 1):
        var a = roof_points[i]
        var b = roof_points[i + 1]
        if x >= a.x and x <= b.x:
            var t = (x - a.x) / max(b.x - a.x, 0.001)
            return lerp(a.y, b.y, t)
    return 700.0

func _push_cave_rocks_with_bulldozer(delta):
    var floor_y = CAVE_FLOOR
    var blade_start = Vector2(bulldozer_x + BULLDOZER_LENGTH - 30.0, floor_y - 2.0)
    var blade_end = Vector2(bulldozer_x + BULLDOZER_LENGTH, floor_y - BULLDOZER_BLADE_HEIGHT)
    var blade_segment = blade_end - blade_start
    # Bias the contact normal upward so the sloped blade can lift rocks onto the chassis.
    var blade_normal_default = Vector2(0.65, -0.76).normalized()

    # Chassis collision bounds follow the visible lower body, not the track outline.
    var body_rect = Rect2(
        bulldozer_x + 8.0,
        floor_y - 50.0,
        BULLDOZER_LENGTH - 36.0,
        48.0
    )
    var machine_velocity = Vector2(BULLDOZER_SPEED, 0.0)

    for i in range(cave_rocks.size()):
        var rock = cave_rocks[i]
        var rock_pos = rock["pos"]
        var rock_vel = rock["vel"]

        # Resolve contact with the sloped front blade as a moving surface.
        var projection = clamp(
            (rock_pos - blade_start).dot(blade_segment) / max(blade_segment.length_squared(), 0.001),
            0.0,
            1.0
        )
        var blade_point = blade_start + blade_segment * projection
        var blade_offset = rock_pos - blade_point
        var blade_distance = blade_offset.length()
        if blade_distance < ROCK_RADIUS and rock_pos.x >= blade_start.x - ROCK_RADIUS:
            var blade_normal = blade_normal_default
            if blade_distance > 0.001:
                blade_normal = blade_offset / blade_distance
                if blade_normal.x < 0.0:
                    blade_normal = blade_normal_default
            var blade_overlap = ROCK_RADIUS - blade_distance
            rock_pos += blade_normal * (blade_overlap + 0.05)

            var blade_relative_velocity = rock_vel - machine_velocity
            var blade_normal_speed = blade_relative_velocity.dot(blade_normal)
            if blade_normal_speed < 0.0:
                # A small restitution gives a natural bump; the blade's motion supplies the push.
                blade_relative_velocity -= blade_normal * ((1.0 + CAVE_ROCK_RESTITUTION) * blade_normal_speed)
                var blade_tangent = Vector2(-blade_normal.y, blade_normal.x)
                var tangent_speed = blade_relative_velocity.dot(blade_tangent)
                blade_relative_velocity -= blade_tangent * tangent_speed * 0.10
                rock_vel = blade_relative_velocity + machine_velocity

        # Resolve the chassis as a solid moving rectangle. Rocks may contact its side
        # or land on its top, then continue moving and can roll off the rear.
        var nearest = Vector2(
            clamp(rock_pos.x, body_rect.position.x, body_rect.position.x + body_rect.size.x),
            clamp(rock_pos.y, body_rect.position.y, body_rect.position.y + body_rect.size.y)
        )
        var body_offset = rock_pos - nearest
        var body_distance = body_offset.length()
        if body_distance < ROCK_RADIUS:
            var body_normal = Vector2(0.0, -1.0)
            var body_overlap = ROCK_RADIUS - body_distance
            if body_distance > 0.001:
                body_normal = body_offset / body_distance
            else:
                # If the center is inside the rectangle, push it out through the nearest face.
                var distances = [
                    rock_pos.x - body_rect.position.x,
                    body_rect.position.x + body_rect.size.x - rock_pos.x,
                    rock_pos.y - body_rect.position.y,
                    body_rect.position.y + body_rect.size.y - rock_pos.y
                ]
                var face = 0
                for face_index in range(1, distances.size()):
                    if distances[face_index] < distances[face]:
                        face = face_index
                if face == 0:
                    body_normal = Vector2(-1.0, 0.0)
                elif face == 1:
                    body_normal = Vector2(1.0, 0.0)
                elif face == 2:
                    body_normal = Vector2(0.0, -1.0)
                else:
                    body_normal = Vector2(0.0, 1.0)
                body_overlap = ROCK_RADIUS + distances[face]
            rock_pos += body_normal * (body_overlap + 0.05)

            var body_relative_velocity = rock_vel - machine_velocity
            var body_normal_speed = body_relative_velocity.dot(body_normal)
            if body_normal_speed < 0.0:
                body_relative_velocity -= body_normal * ((1.0 + CAVE_ROCK_RESTITUTION) * body_normal_speed)
                var body_tangent = Vector2(-body_normal.y, body_normal.x)
                var body_tangent_speed = body_relative_velocity.dot(body_tangent)
                body_relative_velocity -= body_tangent * body_tangent_speed * 0.08
                rock_vel = body_relative_velocity + machine_velocity

        rock["pos"] = rock_pos
        rock["vel"] = rock_vel
        cave_rocks[i] = rock

func _draw_bulldozer():
    var x = bulldozer_x
    # Visual-only vibration; collision geometry remains fixed and stable.
    var bob = sin(bulldozer_animation_time * 13.0) * 0.7
    var floor_y = CAVE_FLOOR + bob
    var track_phase = fmod(bulldozer_animation_time * BULLDOZER_SPEED, 13.0)
    # Subtle dust puffs trail behind the moving tracks.
    for dust_index in range(3):
        var dust_phase = bulldozer_animation_time * 5.0 + float(dust_index) * 2.1
        var dust_x = x + 5.0 - fmod(dust_phase * 5.0, 24.0)
        var dust_y = floor_y - 4.0 - abs(sin(dust_phase)) * 5.0
        var dust_alpha = 0.12 + (1.0 - abs(sin(dust_phase))) * 0.08
        draw_circle(Vector2(dust_x, dust_y), 3.0 + abs(sin(dust_phase)) * 2.0, Color(0.55, 0.51, 0.43, dust_alpha))
    # Cartoon bulldozer, six rock diameters long, with a cream/brown/grey palette.
    draw_rect(Rect2(x, floor_y - 19.0, BULLDOZER_LENGTH, 18.0), Color(0.34, 0.32, 0.29), true)
    draw_rect(Rect2(x + 8.0, floor_y - 34.0, 70.0, 17.0), Color(0.76, 0.68, 0.52), true)
    draw_rect(Rect2(x + 8.0, floor_y - 34.0, 70.0, 17.0), Color(0.39, 0.29, 0.20), false, 2.0)
    draw_rect(Rect2(x + 24.0, floor_y - 50.0, 38.0, 17.0), Color(0.82, 0.74, 0.59), true)
    draw_rect(Rect2(x + 24.0, floor_y - 50.0, 38.0, 17.0), Color(0.39, 0.29, 0.20), false, 2.0)
    draw_circle(Vector2(x + 44.0, floor_y - 42.0), 5.0, Color(0.22, 0.24, 0.24))
    # Three-rock-heights blade, angled so rocks can roll up and over it.
    draw_colored_polygon(PoolVector2Array([
        Vector2(x + BULLDOZER_LENGTH - 30.0, floor_y),
        Vector2(x + BULLDOZER_LENGTH, floor_y - BULLDOZER_BLADE_HEIGHT),
        Vector2(x + BULLDOZER_LENGTH, floor_y - 2.0),
        Vector2(x + BULLDOZER_LENGTH - 30.0, floor_y)
    ]), Color(0.49, 0.48, 0.44))
    draw_polyline(PoolVector2Array([
        Vector2(x + BULLDOZER_LENGTH - 30.0, floor_y),
        Vector2(x + BULLDOZER_LENGTH, floor_y - BULLDOZER_BLADE_HEIGHT),
        Vector2(x + BULLDOZER_LENGTH, floor_y - 2.0)
    ]), Color(0.25, 0.25, 0.24), 3.0)
    # Animated track links scroll continuously while the bulldozer moves.
    draw_rect(Rect2(x + 4.0, floor_y - 20.0, BULLDOZER_LENGTH - 4.0, 18.0), Color(0.25, 0.26, 0.26), false, 3.0)
    var link_x = x + 8.0 - track_phase
    while link_x < x + BULLDOZER_LENGTH - 4.0:
        if link_x >= x + 5.0:
            draw_line(Vector2(link_x, floor_y - 19.0), Vector2(link_x + 6.0, floor_y - 3.0), Color(0.58, 0.57, 0.52), 2.0)
        link_x += 13.0
    # No headlamp: the cave itself is naturally bright.

func _crossed_cave_gate(previous_pos, current_pos):
    # The cave mouth is inset from the world edge; the same offset is used by collision and entry logic.
    if previous_pos.x <= CAVE_START_X or current_pos.x > CAVE_START_X:
        return false
    var dx = current_pos.x - previous_pos.x
    if abs(dx) < 0.001:
        return false
    var t = clamp((CAVE_START_X - previous_pos.x) / dx, 0.0, 1.0)
    var crossing_y = lerp(previous_pos.y, current_pos.y, t)
    # The accepted gate is the actual dark aperture visible at the left edge.
    return crossing_y >= CAVE_MOUTH_TOP_Y and crossing_y <= _cave_floor_y(CAVE_START_X)

func _draw():
    # Storybook-style outdoor world: layered blue sky, distant hills and soft clouds.
    draw_rect(Rect2(0, 0, WORLD_W, 430), SKY_HORIZON_COLOR, true)
    draw_rect(Rect2(0, 0, WORLD_W, 235), SKY_TOP_COLOR, true)
    draw_rect(Rect2(0, 190, WORLD_W, 245), Color(0.61, 0.81, 0.91), true)
    draw_colored_polygon(PoolVector2Array([
        Vector2(0, 365), Vector2(120, 330), Vector2(255, 360),
        Vector2(405, 304), Vector2(570, 354), Vector2(735, 315),
        Vector2(900, 355), Vector2(1080, 305), Vector2(1240, 350),
        Vector2(WORLD_W, 315), Vector2(WORLD_W, 438), Vector2(0, 438)
    ]), Color(0.39, 0.57, 0.68, 0.76))
    draw_colored_polygon(PoolVector2Array([
        Vector2(0, 392), Vector2(190, 358), Vector2(370, 390),
        Vector2(560, 345), Vector2(760, 389), Vector2(970, 350),
        Vector2(1170, 390), Vector2(WORLD_W, 354),
        Vector2(WORLD_W, 445), Vector2(0, 445)
    ]), Color(0.49, 0.66, 0.69, 0.72))

    # Sun glow and cloud layers; no green tint in the sky.
    draw_circle(Vector2(1110, 105), 48.0, Color(1.0, 0.88, 0.57, 0.12))
    draw_circle(Vector2(1110, 105), 34.0, Color(1.0, 0.88, 0.57, 0.98))
    for cloud_x in [150.0, 520.0, 900.0, 1290.0]:
        var cloud_y = 92.0 + float(int(cloud_x) % 3) * 17.0
        draw_circle(Vector2(cloud_x + 2, cloud_y + 5), 20.0, Color(0.35, 0.55, 0.68, 0.16))
        draw_circle(Vector2(cloud_x + 19, cloud_y - 3), 25.0, Color(0.35, 0.55, 0.68, 0.16))
        draw_circle(Vector2(cloud_x + 43, cloud_y + 6), 18.0, Color(0.35, 0.55, 0.68, 0.16))
        draw_circle(Vector2(cloud_x, cloud_y), 19.0, Color(0.99, 0.99, 0.96))
        draw_circle(Vector2(cloud_x + 19, cloud_y - 8), 24.0, Color(1.0, 1.0, 0.98))
        draw_circle(Vector2(cloud_x + 43, cloud_y + 1), 17.0, Color(0.97, 0.98, 0.96))
        draw_rect(Rect2(cloud_x - 2, cloud_y, 48, 15), Color(0.99, 0.99, 0.96), true)

    # Uneven grassy topsoil with a warm, layered earth cutaway.
    draw_rect(Rect2(0, 410, WORLD_W, SURFACE_Y - 410.0), Color(0.34, 0.55, 0.25), true)
    draw_colored_polygon(PoolVector2Array([
        Vector2(0, 466), Vector2(90, 462), Vector2(180, 465),
        Vector2(280, 459), Vector2(390, 464), Vector2(510, 460),
        Vector2(640, 465), Vector2(770, 461), Vector2(900, 465),
        Vector2(1030, 459), Vector2(1160, 464), Vector2(1300, 460),
        Vector2(WORLD_W, 464), Vector2(WORLD_W, SURFACE_Y), Vector2(0, SURFACE_Y)
    ]), Color(0.29, 0.49, 0.20))
    draw_rect(Rect2(0, SURFACE_Y - 10.0, WORLD_W, 10.0), Color(0.48, 0.64, 0.29), true)
    draw_line(Vector2(0, SURFACE_Y), Vector2(WORLD_W, SURFACE_Y), Color(0.16, 0.31, 0.13), 3.0)
    for grass_x in range(8, WORLD_W, 23):
        var grass_height = 4.0 + float((grass_x * 7) % 9)
        draw_line(Vector2(grass_x, SURFACE_Y - 3.0), Vector2(grass_x + 2.0, SURFACE_Y - grass_height), Color(0.68, 0.78, 0.38, 0.86), 1.5)
        if grass_x % 4 == 0:
            draw_line(Vector2(grass_x + 4.0, SURFACE_Y - 2.0), Vector2(grass_x + 7.0, SURFACE_Y - 7.0), Color(0.19, 0.38, 0.15, 0.8), 1.2)

    # Earth cross-section: layered clay, darker seams, pebbles and tiny roots.
    draw_rect(Rect2(0, SURFACE_Y, WORLD_W, WORLD_H - SURFACE_Y), Color(0.55, 0.37, 0.24), true)
    draw_colored_polygon(PoolVector2Array([
        Vector2(0, 480), Vector2(250, 487), Vector2(500, 481),
        Vector2(760, 490), Vector2(1010, 482), Vector2(WORLD_W, 488),
        Vector2(WORLD_W, 610), Vector2(0, 610)
    ]), Color(0.62, 0.42, 0.27, 0.62))
    draw_polyline(PoolVector2Array([
        Vector2(0, 535), Vector2(260, 541), Vector2(520, 534),
        Vector2(790, 544), Vector2(1080, 536), Vector2(WORLD_W, 542)
    ]), Color(0.79, 0.59, 0.39, 0.52), 5.0)
    draw_polyline(PoolVector2Array([
        Vector2(0, 625), Vector2(300, 619), Vector2(590, 630),
        Vector2(900, 621), Vector2(1190, 629), Vector2(WORLD_W, 622)
    ]), Color(0.34, 0.22, 0.15, 0.30), 4.0)
    draw_polyline(PoolVector2Array([
        Vector2(0, 790), Vector2(280, 798), Vector2(570, 788),
        Vector2(860, 800), Vector2(1160, 790), Vector2(WORLD_W, 797)
    ]), Color(0.78, 0.57, 0.37, 0.34), 5.0)
    for soil_x in range(35, WORLD_W, 83):
        var fleck_y = 510 + int((soil_x * 13) % 275)
        draw_circle(Vector2(soil_x, fleck_y), 2.4, Color(0.31, 0.20, 0.14, 0.35))
        draw_circle(Vector2(soil_x + 13, fleck_y + 17), 1.7, Color(0.85, 0.66, 0.43, 0.42))
        if soil_x % 3 == 0:
            draw_line(Vector2(soil_x + 24, 480), Vector2(soil_x + 31, 496), Color(0.35, 0.25, 0.16, 0.42), 1.5)

    # Keep the entire cave artwork inset from the phone's left edge by CAVE_START_X.
    draw_set_transform(Vector2(CAVE_START_X, 0.0), 0.0, Vector2.ONE)
    # Natural cave opening carved from the surface into one continuous chamber.
    # The silhouette is deliberately asymmetrical: a broken grass lip, a sloping
    # passage, then a wider irregular cavern. Visual only; collision bounds stay fixed.
    var cave_outline = PoolVector2Array([
        # The first 80 world pixels form the actual entrance passage.
        # These points mirror the physical roof/floor contours above.
        Vector2(0, 478), Vector2(4, 481), Vector2(10, 491),
        Vector2(12, 512), Vector2(18, 530), Vector2(29, 544),
        Vector2(43, 548), Vector2(62, 568), Vector2(80, 583),
        # Beyond the 80px mouth, the passage opens into the main cavern.
        Vector2(108, 598), Vector2(138, 610), Vector2(170, 619),
        Vector2(205, 622), Vector2(240, 620), Vector2(270, 614),
        Vector2(300, 610), Vector2(330, 613), Vector2(360, 609),
        Vector2(395, 614), Vector2(430, 610), Vector2(430, 794),
        Vector2(395, 798), Vector2(365, 792), Vector2(335, 797),
        Vector2(305, 791), Vector2(275, 796), Vector2(245, 790),
        Vector2(215, 794), Vector2(184, 791), Vector2(154, 785),
        Vector2(126, 774), Vector2(102, 758), Vector2(80, 750),
        Vector2(54, 744), Vector2(34, 730), Vector2(18, 710),
        Vector2(7, 690), Vector2(0, 674)
    ])
    draw_colored_polygon(cave_outline, Color(0.29, 0.19, 0.13, 1.0))

    # A warm, softly lit cavern floor and walls; the interior remains readable
    # without a lamp or global light source.
    draw_colored_polygon(PoolVector2Array([
        Vector2(0, 482), Vector2(4, 484), Vector2(10, 494),
        Vector2(12, 514), Vector2(18, 532), Vector2(29, 546),
        Vector2(43, 550), Vector2(62, 570), Vector2(80, 585),
        Vector2(108, 600), Vector2(138, 612), Vector2(172, 618),
        Vector2(210, 621), Vector2(250, 618), Vector2(290, 612),
        Vector2(330, 614), Vector2(370, 611), Vector2(430, 608),
        Vector2(430, 786), Vector2(390, 789), Vector2(350, 785),
        Vector2(310, 789), Vector2(270, 784), Vector2(230, 787),
        Vector2(190, 783), Vector2(154, 777), Vector2(124, 766),
        Vector2(102, 758), Vector2(80, 750), Vector2(54, 744),
        Vector2(34, 730), Vector2(18, 710), Vector2(7, 690),
        Vector2(0, 674)
    ]), Color(0.16, 0.105, 0.075, 1.0))
    draw_colored_polygon(PoolVector2Array([
        Vector2(88, 628), Vector2(130, 645), Vector2(178, 653),
        Vector2(228, 654), Vector2(280, 648), Vector2(335, 646),
        Vector2(390, 649), Vector2(430, 646), Vector2(430, 770),
        Vector2(380, 766), Vector2(330, 770), Vector2(280, 765),
        Vector2(230, 770), Vector2(180, 762), Vector2(140, 750),
        Vector2(108, 730), Vector2(88, 700)
    ]), Color(0.22, 0.145, 0.10, 0.72))

    # A rough, exposed rock face frames the entrance. These overlapping
    # strata create a chipped, eroded lip instead of a clean polygon cutout.
    draw_colored_polygon(PoolVector2Array([
        Vector2(-5, 452), Vector2(9, 456), Vector2(18, 468),
        Vector2(14, 481), Vector2(8, 491), Vector2(3, 510),
        Vector2(-4, 516)
    ]), Color(0.35, 0.23, 0.16, 1.0))
    draw_colored_polygon(PoolVector2Array([
        Vector2(-4, 516), Vector2(8, 520), Vector2(17, 536),
        Vector2(21, 553), Vector2(15, 569), Vector2(5, 576),
        Vector2(-5, 568)
    ]), Color(0.43, 0.29, 0.19, 1.0))
    draw_colored_polygon(PoolVector2Array([
        Vector2(-4, 568), Vector2(7, 575), Vector2(17, 591),
        Vector2(27, 603), Vector2(24, 619), Vector2(12, 625),
        Vector2(-5, 610)
    ]), Color(0.31, 0.20, 0.14, 1.0))
    draw_colored_polygon(PoolVector2Array([
        Vector2(-5, 610), Vector2(9, 617), Vector2(18, 633),
        Vector2(20, 650), Vector2(11, 666), Vector2(-5, 674)
    ]), Color(0.40, 0.27, 0.18, 1.0))

    # Broken upper and lower ledges overlap the soil, with visible rock planes.
    draw_colored_polygon(PoolVector2Array([
        Vector2(-4, 454), Vector2(10, 458), Vector2(24, 470),
        Vector2(39, 474), Vector2(52, 486), Vector2(48, 497),
        Vector2(34, 491), Vector2(22, 483), Vector2(9, 479),
        Vector2(1, 488)
    ]), Color(0.58, 0.40, 0.27, 1.0))
    draw_colored_polygon(PoolVector2Array([
        Vector2(-3, 666), Vector2(11, 658), Vector2(23, 665),
        Vector2(35, 680), Vector2(51, 691), Vector2(60, 704),
        Vector2(49, 711), Vector2(32, 699), Vector2(16, 686),
        Vector2(3, 681)
    ]), Color(0.47, 0.31, 0.21, 1.0))
    draw_colored_polygon(PoolVector2Array([
        Vector2(7, 478), Vector2(17, 474), Vector2(27, 480),
        Vector2(33, 490), Vector2(29, 503), Vector2(19, 500),
        Vector2(12, 492)
    ]), Color(0.73, 0.54, 0.36, 1.0))
    draw_colored_polygon(PoolVector2Array([
        Vector2(5, 641), Vector2(17, 635), Vector2(29, 642),
        Vector2(37, 655), Vector2(31, 668), Vector2(17, 663),
        Vector2(9, 654)
    ]), Color(0.66, 0.45, 0.29, 1.0))

    # The inner rim is darker and undercut; the mouth stays open and readable.
    draw_polyline(PoolVector2Array([
        Vector2(1, 478), Vector2(5, 492), Vector2(7, 512),
        Vector2(13, 532), Vector2(23, 548), Vector2(39, 562),
        Vector2(57, 574), Vector2(78, 585)
    ]), Color(0.13, 0.085, 0.06, 1.0), 5.0, true)
    draw_polyline(PoolVector2Array([
        Vector2(1, 674), Vector2(7, 689), Vector2(18, 709),
        Vector2(34, 729), Vector2(54, 744), Vector2(79, 751)
    ]), Color(0.13, 0.085, 0.06, 1.0), 5.0, true)

    # Exposed mineral bands and fractures follow the irregular rock face.
    draw_polyline(PoolVector2Array([
        Vector2(-2, 460), Vector2(11, 466), Vector2(21, 478),
        Vector2(28, 481), Vector2(39, 489)
    ]), Color(0.84, 0.66, 0.46, 0.95), 2.5, true)
    draw_polyline(PoolVector2Array([
        Vector2(8, 520), Vector2(16, 534), Vector2(19, 548),
        Vector2(27, 559)
    ]), Color(0.73, 0.51, 0.33, 0.9), 2.0, true)
    draw_polyline(PoolVector2Array([
        Vector2(1, 579), Vector2(13, 590), Vector2(22, 605),
        Vector2(35, 614)
    ]), Color(0.18, 0.12, 0.085, 0.95), 2.5, true)
    draw_polyline(PoolVector2Array([
        Vector2(8, 643), Vector2(19, 651), Vector2(29, 666),
        Vector2(43, 679)
    ]), Color(0.79, 0.57, 0.37, 0.9), 2.0, true)
    draw_polyline(PoolVector2Array([
        Vector2(226, 674), Vector2(253, 667), Vector2(281, 671),
        Vector2(308, 664), Vector2(337, 671), Vector2(365, 665),
        Vector2(394, 672)
    ]), Color(0.25, 0.17, 0.12, 0.9), 2.5, true)
    draw_polyline(PoolVector2Array([
        Vector2(52, 790), Vector2(81, 801), Vector2(109, 798),
        Vector2(139, 807), Vector2(168, 800)
    ]), Color(0.34, 0.23, 0.16, 0.8), 2.0, true)

    # A few small fractured chips at the edge make the silhouette less uniform.
    for chip in [
        [38.0, 501.0, 7.0], [48.0, 518.0, 5.0], [31.0, 590.0, 6.0],
        [47.0, 630.0, 5.0], [61.0, 718.0, 6.0], [88.0, 754.0, 4.0]
    ]:
        var chip_x = chip[0]
        var chip_y = chip[1]
        var chip_size = chip[2]
        draw_colored_polygon(PoolVector2Array([
            Vector2(chip_x - chip_size, chip_y),
            Vector2(chip_x - 2.0, chip_y - chip_size * 0.7),
            Vector2(chip_x + chip_size, chip_y - chip_size * 0.2),
            Vector2(chip_x + chip_size * 0.4, chip_y + chip_size),
            Vector2(chip_x - chip_size * 0.5, chip_y + chip_size * 0.6)
        ]), Color(0.51, 0.35, 0.23, 0.95))

    # A few naturally tapered ceiling formations and loose floor stones.
    for stalactite in [
        [276.0, 654.0, 17.0], [352.0, 657.0, 11.0], [405.0, 656.0, 14.0]
    ]:
        var sx = stalactite[0]
        var sy = stalactite[1]
        var drop = stalactite[2]
        draw_colored_polygon(PoolVector2Array([
            Vector2(sx - 7, sy), Vector2(sx - 2, sy + 3),
            Vector2(sx + 1, sy + drop), Vector2(sx + 5, sy + 4),
            Vector2(sx + 8, sy)
        ]), Color(0.18, 0.12, 0.085, 1.0))
    for pebble in [
        Vector2(58, 786), Vector2(119, 805), Vector2(228, 804),
        Vector2(333, 800), Vector2(405, 808)
    ]:
        draw_circle(pebble, 2.5, Color(0.53, 0.37, 0.25, 0.85))

    draw_line(Vector2(38, CAVE_FLOOR), Vector2(CAVE_END_X, CAVE_FLOOR), Color(0.23, 0.15, 0.10, 0.7), 3.0)
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

    # Robot workshop and the buildable stone spawner.
    _draw_building(Vector2(350, 420), "Robot Workshop", Color(0.28, 0.38, 0.43))
    if prestige_count >= SPAWNER_prestige_REQUIREMENT and spawner_built:
        _draw_building(spawner_position, "Stone Spawner", Color(0.42, 0.34, 0.22))

    for rock in ground_rocks:
        draw_set_transform(rock["pos"], float(rock.get("rotation", 0.0)), Vector2(1, 1))
        _draw_rock(Vector2.ZERO, rock["radius"])
        draw_set_transform(Vector2.ZERO, 0.0, Vector2(1, 1))
    for rock in spawner_falling_rocks:
        draw_set_transform(rock["pos"], rock["rotation"], Vector2(1, 1))
        _draw_rock(Vector2.ZERO, ROCK_RADIUS)
        draw_set_transform(Vector2.ZERO, 0.0, Vector2(1, 1))
    for rock in flying_rocks:
        if not rock["settled"]:
            _draw_rock(rock["pos"], rock["radius"])
    if bulldozer_active:
        _draw_bulldozer()
    for rock in cave_rocks:
        _draw_rock(rock["pos"], rock["radius"])
    for bot in robots:
        _draw_robot(bot)

func _draw_building(center, label_text, tint):
    var is_workshop = label_text == "Robot Workshop"
    # Flat foundation without a cast shadow.
    draw_rect(Rect2(center.x - 82, center.y + 22, 164, 18), Color(0.16, 0.18, 0.18), true)
    draw_rect(Rect2(center.x - 82, center.y + 22, 164, 5), Color(0.43, 0.44, 0.40), true)
    draw_rect(Rect2(center.x - 82, center.y + 28, 152, 8), Color(0.09, 0.11, 0.12), true)

    # Main body: bevel-like light band, dark lower wall and strong outline.
    draw_rect(Rect2(center.x - 72, center.y - 35, 144, 64), tint.darkened(0.22), true)
    draw_rect(Rect2(center.x - 68, center.y - 31, 136, 55), tint, true)
    draw_rect(Rect2(center.x - 68, center.y - 31, 136, 8), tint.lightened(0.28), true)
    draw_rect(Rect2(center.x - 68, center.y + 17, 136, 7), Color(0.10, 0.13, 0.14), true)
    draw_rect(Rect2(center.x - 72, center.y - 35, 144, 64), Color(0.07, 0.09, 0.10), false, 3.0)

    for side in [-1, 1]:
        draw_rect(Rect2(center.x + side * 62 - 5, center.y - 27, 10, 52), Color(0.13, 0.18, 0.19), true)
        draw_rect(Rect2(center.x + side * 62 - 2, center.y - 25, 3, 47), Color(0.69, 0.61, 0.45), true)
        draw_line(Vector2(center.x + side * 53, center.y - 20), Vector2(center.x + side * 39, center.y - 5), Color(0.77, 0.66, 0.45), 2.0)

    if is_workshop:
        # Broad pitched roof with a bright front fascia.
        draw_colored_polygon(PoolVector2Array([
            Vector2(center.x - 88, center.y - 34), Vector2(center.x - 61, center.y - 63),
            Vector2(center.x, center.y - 82), Vector2(center.x + 61, center.y - 63),
            Vector2(center.x + 88, center.y - 34), Vector2(center.x + 70, center.y - 27),
            Vector2(center.x, center.y - 57), Vector2(center.x - 70, center.y - 27)
        ]), Color(0.17, 0.25, 0.29))
        draw_colored_polygon(PoolVector2Array([
            Vector2(center.x - 61, center.y - 63), Vector2(center.x, center.y - 82),
            Vector2(center.x, center.y - 57), Vector2(center.x - 70, center.y - 27)
        ]), Color(0.29, 0.39, 0.43))
        draw_line(Vector2(center.x - 88, center.y - 34), Vector2(center.x, center.y - 82), Color(0.75, 0.79, 0.75), 3.0)
        draw_line(Vector2(center.x, center.y - 82), Vector2(center.x + 88, center.y - 34), Color(0.75, 0.79, 0.75), 3.0)
        draw_rect(Rect2(center.x - 35, center.y - 48, 70, 13), Color(0.08, 0.15, 0.18), true)
        draw_rect(Rect2(center.x - 35, center.y - 48, 70, 13), Color(0.72, 0.61, 0.40), false, 1.5)
        # Large segmented garage shutter.
        draw_rect(Rect2(center.x - 31, center.y - 12, 62, 41), Color(0.08, 0.13, 0.15), true)
        draw_rect(Rect2(center.x - 27, center.y - 8, 54, 33), Color(0.29, 0.36, 0.37), true)
        for seam in range(1, 5):
            draw_line(Vector2(center.x - 25, center.y - 8 + seam * 6), Vector2(center.x + 25, center.y - 8 + seam * 6), Color(0.58, 0.61, 0.56), 1.5)
        draw_rect(Rect2(center.x - 34, center.y - 13, 4, 44), Color(0.88, 0.65, 0.29), true)
        draw_rect(Rect2(center.x + 30, center.y - 13, 4, 44), Color(0.88, 0.65, 0.29), true)
        # Blue-lit side windows.
        for side in [-1, 1]:
            draw_rect(Rect2(center.x + side * 48 - 9, center.y - 18, 18, 22), Color(0.07, 0.17, 0.20), true)
            draw_rect(Rect2(center.x + side * 48 - 6, center.y - 15, 12, 16), Color(0.45, 0.77, 0.79), true)
            draw_line(Vector2(center.x + side * 48, center.y - 15), Vector2(center.x + side * 48, center.y + 1), Color(0.14, 0.27, 0.29), 1.5)
        # Exhaust stack and warning beacon.
        draw_rect(Rect2(center.x + 47, center.y - 75, 16, 36), Color(0.20, 0.24, 0.25), true)
        draw_rect(Rect2(center.x + 43, center.y - 78, 24, 6), Color(0.67, 0.69, 0.64), true)
        draw_circle(Vector2(center.x + 55, center.y - 83), 5.0, Color(1.0, 0.66, 0.25))
        draw_circle(Vector2(center.x + 55, center.y - 83), 9.0, Color(1.0, 0.66, 0.25, 0.18))
    else:
        # Industrial hopper with sloped metal funnel.
        draw_rect(Rect2(center.x - 56, center.y - 53, 112, 9), Color(0.12, 0.17, 0.18), true)
        draw_colored_polygon(PoolVector2Array([
            Vector2(center.x - 52, center.y - 48), Vector2(center.x + 52, center.y - 48),
            Vector2(center.x + 34, center.y - 8), Vector2(center.x - 34, center.y - 8)
        ]), Color(0.72, 0.54, 0.31))
        draw_colored_polygon(PoolVector2Array([
            Vector2(center.x - 52, center.y - 48), Vector2(center.x, center.y - 42),
            Vector2(center.x, center.y - 8), Vector2(center.x - 34, center.y - 8)
        ]), Color(0.87, 0.68, 0.40))
        draw_line(Vector2(center.x - 48, center.y - 44), Vector2(center.x + 48, center.y - 44), Color(0.96, 0.78, 0.47), 3.0)
        # Reinforced legs and cross braces.
        for side in [-1, 1]:
            draw_rect(Rect2(center.x + side * 36 - 5, center.y - 10, 10, 38), Color(0.20, 0.25, 0.26), true)
            draw_line(Vector2(center.x + side * 34, center.y + 3), Vector2(center.x - side * 34, center.y + 25), Color(0.62, 0.49, 0.31), 3.0)
        # Crusher outlet and short conveyor.
        draw_rect(Rect2(center.x - 22, center.y - 8, 44, 31), Color(0.16, 0.22, 0.23), true)
        draw_rect(Rect2(center.x - 17, center.y - 3, 34, 20), Color(0.34, 0.41, 0.40), true)
        draw_circle(Vector2(center.x, center.y + 7), 8.0, Color(0.13, 0.18, 0.19))
        draw_circle(Vector2(center.x, center.y + 7), 4.0, Color(0.83, 0.65, 0.36))
        draw_rect(Rect2(center.x - 52, center.y + 18, 104, 8), Color(0.12, 0.16, 0.17), true)
        draw_line(Vector2(center.x - 47, center.y + 20), Vector2(center.x + 47, center.y + 20), Color(0.91, 0.67, 0.30), 2.5)
        # Small rocks on the conveyor.
        draw_colored_polygon(PoolVector2Array([
            Vector2(center.x + 24, center.y + 16), Vector2(center.x + 29, center.y + 9),
            Vector2(center.x + 36, center.y + 13), Vector2(center.x + 35, center.y + 19)
        ]), Color(0.58, 0.58, 0.54))
        draw_colored_polygon(PoolVector2Array([
            Vector2(center.x + 38, center.y + 16), Vector2(center.x + 42, center.y + 11),
            Vector2(center.x + 48, center.y + 15), Vector2(center.x + 47, center.y + 20)
        ]), Color(0.70, 0.68, 0.61))
        for stripe in range(4):
            var stripe_x = center.x - 28 + stripe * 18
            draw_line(Vector2(stripe_x, center.y + 27), Vector2(stripe_x + 7, center.y + 27), Color(0.95, 0.68, 0.25), 3.0)

    draw_circle(Vector2(center.x + 58, center.y + 32), 4.0, Color(0.34, 0.91, 0.48))
    for bolt_x in [-60, 60]:
        draw_circle(Vector2(center.x + bolt_x, center.y + 21), 2.0, Color(0.83, 0.82, 0.72))

    if label_text == "Stone Spawner":
        # A clearly visible gravity chute carries stones out of the hopper.
        # Its flared mouth is the exact origin used by _process_spawner.
        draw_colored_polygon(PoolVector2Array([
            Vector2(center.x + 8, center.y - 5),
            Vector2(center.x + 27, center.y - 9),
            Vector2(center.x + 67, center.y + 10),
            Vector2(center.x + 60, center.y + 29),
            Vector2(center.x + 43, center.y + 21),
            Vector2(center.x + 5, center.y + 5)
        ]), Color(0.16, 0.20, 0.20))
        draw_colored_polygon(PoolVector2Array([
            Vector2(center.x + 14, center.y - 1),
            Vector2(center.x + 25, center.y - 4),
            Vector2(center.x + 59, center.y + 12),
            Vector2(center.x + 55, center.y + 21),
            Vector2(center.x + 45, center.y + 16),
            Vector2(center.x + 12, center.y + 3)
        ]), Color(0.67, 0.55, 0.36))
        draw_line(Vector2(center.x + 12, center.y - 1), Vector2(center.x + 58, center.y + 18), Color(0.91, 0.76, 0.49), 3.0)
        draw_line(Vector2(center.x + 47, center.y + 12), Vector2(center.x + 67, center.y + 21), Color(0.10, 0.13, 0.14), 5.0)
        draw_line(Vector2(center.x + 45, center.y + 9), Vector2(center.x + 65, center.y + 18), Color(0.85, 0.69, 0.43), 3.0)
        draw_colored_polygon(PoolVector2Array([
            Vector2(center.x + 53, center.y + 11),
            Vector2(center.x + 70, center.y + 18),
            Vector2(center.x + 66, center.y + 29),
            Vector2(center.x + 49, center.y + 22)
        ]), Color(0.13, 0.16, 0.16))
        draw_colored_polygon(PoolVector2Array([
            Vector2(center.x + 57, center.y + 14),
            Vector2(center.x + 67, center.y + 18),
            Vector2(center.x + 64, center.y + 25),
            Vector2(center.x + 54, center.y + 21)
        ]), Color(0.035, 0.045, 0.045))
        draw_line(Vector2(center.x + 52, center.y + 12), Vector2(center.x + 70, center.y + 19), Color(0.95, 0.76, 0.43), 3.0)


func _spawner_outlet_position():
    # Keep the falling stone origin exactly at the visible chute mouth.
    return spawner_position + Vector2(58.0, 20.0)


func _draw_rock(pos, radius):
    draw_circle(pos, radius, Color(0.43, 0.42, 0.38))
    draw_circle(pos + Vector2(-2, -2), radius * 0.38, Color(0.62, 0.59, 0.52))

# Faded ivory enamel, old oxblood tin, tarnished brass and dark iron.
# The light shell stays distinct from the earth while the painted body feels aged.
const ROBOT_ENAMEL_COLOR = Color(0.78, 0.68, 0.49)
const ROBOT_ENAMEL_LIGHT = Color(0.94, 0.85, 0.67)
const ROBOT_BODY_COLOR = Color(0.43, 0.22, 0.15)
const ROBOT_BODY_LIGHT = Color(0.63, 0.34, 0.22)
const ROBOT_BRASS_COLOR = Color(0.72, 0.52, 0.25)
const ROBOT_INK_COLOR = Color(0.12, 0.085, 0.065)

func _draw_robot(bot):
    var p = bot["pos"]
    var facing = float(bot.get("facing", 1.0))
    if facing == 0.0:
        facing = 1.0
    var walk_phase = float(bot.get("walk_phase", 0.0))
    var bob = sin(walk_phase * 2.0) * 1.2
    var leg_swing = sin(walk_phase) * 3.0
    var base = p + Vector2(0, bob)

    # A small, old-fashioned tin workshop helper: painted enamel, rounded
    # cast-metal shapes, visible fasteners and warm brass details.

    # Boots and short articulated legs, with curved knee guards.
    draw_colored_polygon(PoolVector2Array([
        base + Vector2(-9, 14), base + Vector2(-3, 14),
        base + Vector2(-4 + leg_swing, 23), base + Vector2(-12 + leg_swing, 23),
        base + Vector2(-14 + leg_swing, 21), base + Vector2(-12, 18)
    ]), ROBOT_INK_COLOR)
    draw_colored_polygon(PoolVector2Array([
        base + Vector2(3, 14), base + Vector2(9, 14),
        base + Vector2(12 - leg_swing, 19), base + Vector2(10 - leg_swing, 23),
        base + Vector2(2 - leg_swing, 23), base + Vector2(1, 20)
    ]), ROBOT_INK_COLOR)
    draw_line(base + Vector2(-8, 15), base + Vector2(-9, 21), ROBOT_BRASS_COLOR, 2.0)
    draw_line(base + Vector2(7, 15), base + Vector2(9, 21), ROBOT_BRASS_COLOR, 2.0)
    draw_colored_polygon(PoolVector2Array([
        base + Vector2(-14, 22), base + Vector2(-3, 22),
        base + Vector2(-2, 26), base + Vector2(-15, 26),
        base + Vector2(-17, 24)
    ]), Color(0.28, 0.20, 0.15))
    draw_colored_polygon(PoolVector2Array([
        base + Vector2(1, 22), base + Vector2(13, 22),
        base + Vector2(16, 24), base + Vector2(14, 26),
        base + Vector2(1, 26)
    ]), Color(0.28, 0.20, 0.15))
    draw_line(base + Vector2(-13, 23), base + Vector2(-4, 23), ROBOT_BRASS_COLOR, 1.2)
    draw_line(base + Vector2(3, 23), base + Vector2(14, 23), ROBOT_BRASS_COLOR, 1.2)

    # Rounded coat-like torso with curved shoulders and a flared lower edge.
    var torso = PoolVector2Array([
        base + Vector2(-8, -5), base + Vector2(-13, -2),
        base + Vector2(-15, 5), base + Vector2(-12, 13),
        base + Vector2(-8, 17), base + Vector2(8, 17),
        base + Vector2(12, 13), base + Vector2(15, 5),
        base + Vector2(13, -2), base + Vector2(8, -5)
    ])
    draw_colored_polygon(torso, ROBOT_BODY_COLOR)
    draw_polyline(PoolVector2Array([
        base + Vector2(-8, -4), base + Vector2(-13, 0),
        base + Vector2(-14, 7), base + Vector2(-9, 15),
        base + Vector2(8, 15), base + Vector2(14, 7),
        base + Vector2(12, 0), base + Vector2(8, -4)
    ]), ROBOT_INK_COLOR, 1.6, true)
    draw_colored_polygon(PoolVector2Array([
        base + Vector2(-8, -3), base + Vector2(0, -6),
        base + Vector2(8, -3), base + Vector2(7, 11),
        base + Vector2(0, 14), base + Vector2(-7, 11)
    ]), ROBOT_BODY_LIGHT)
    draw_line(base + Vector2(0, -3), base + Vector2(0, 11), Color(0.34, 0.18, 0.13), 1.4)
    draw_colored_polygon(PoolVector2Array([
        base + Vector2(-4, -1), base + Vector2(0, 2),
        base + Vector2(4, -1), base + Vector2(0, 5)
    ]), ROBOT_BRASS_COLOR)
    for button_y in [7.0, 12.0]:
        draw_circle(base + Vector2(0, button_y), 1.2, ROBOT_ENAMEL_LIGHT)

    # Worn finish: an old analogue gauge, chipped enamel and rusty scratches.
    draw_circle(base + Vector2(0, 5), 4.2, ROBOT_INK_COLOR)
    draw_circle(base + Vector2(0, 5), 3.2, Color(0.76, 0.68, 0.49))
    draw_arc(base + Vector2(0, 5), 2.5, PI, TAU, 12, ROBOT_BRASS_COLOR, 0.9, true)
    draw_line(base + Vector2(0, 5), base + Vector2(1.7, 3.4), ROBOT_INK_COLOR, 0.9)
    draw_circle(base + Vector2(-10, -1), 1.1, ROBOT_BRASS_COLOR)
    draw_circle(base + Vector2(10, -1), 1.1, ROBOT_BRASS_COLOR)
    draw_colored_polygon(PoolVector2Array([
        base + Vector2(-12, 8), base + Vector2(-9, 6),
        base + Vector2(-8, 10), base + Vector2(-11, 12)
    ]), Color(0.24, 0.12, 0.085))
    draw_colored_polygon(PoolVector2Array([
        base + Vector2(8, -4), base + Vector2(12, -5),
        base + Vector2(11, -2), base + Vector2(9, -1)
    ]), Color(0.30, 0.15, 0.10))
    draw_line(base + Vector2(-6, 14), base + Vector2(-3, 15), ROBOT_ENAMEL_LIGHT.darkened(0.35), 1.0)
    draw_line(base + Vector2(5, -2), base + Vector2(7, 0), Color(0.30, 0.15, 0.10), 1.0)

    # Shoulder caps and little mitten hands.
    for side in [-1, 1]:
        draw_circle(base + Vector2(side * 13, 1), 4.0, ROBOT_BRASS_COLOR)
        draw_circle(base + Vector2(side * 13, 1), 2.0, ROBOT_ENAMEL_COLOR)
        draw_line(base + Vector2(side * 14, 4), base + Vector2(side * 17, 10), ROBOT_ENAMEL_COLOR, 3.0)
        draw_circle(base + Vector2(side * 17, 11), 2.7, ROBOT_BODY_LIGHT)
        draw_circle(base + Vector2(side * 17, 11), 1.1, ROBOT_BRASS_COLOR)

    # Large rounded porcelain head with a sculpted brow and cheek plates.
    draw_circle(base + Vector2(0, -12), 12.5, ROBOT_INK_COLOR)
    draw_circle(base + Vector2(0, -12.5), 11.5, ROBOT_ENAMEL_COLOR)
    draw_arc(base + Vector2(0, -12.5), 11.2, PI * 1.08, PI * 1.92, 20, ROBOT_ENAMEL_LIGHT, 2.0, true)
    draw_colored_polygon(PoolVector2Array([
        base + Vector2(-10, -17), base + Vector2(-7, -23),
        base + Vector2(0, -25), base + Vector2(7, -23),
        base + Vector2(10, -17), base + Vector2(7, -15),
        base + Vector2(-7, -15)
    ]), Color(0.62, 0.48, 0.31))
    draw_line(base + Vector2(-8, -19), base + Vector2(8, -19), ROBOT_BRASS_COLOR, 2.0)
    # Scratched, slightly dented crown plate and a tiny old maker's badge.
    draw_line(base + Vector2(-5, -23), base + Vector2(-1, -24), Color(0.35, 0.20, 0.12), 1.0)
    draw_circle(base + Vector2(0, -21), 1.6, ROBOT_BRASS_COLOR)
    draw_circle(base + Vector2(0, -21), 0.7, ROBOT_INK_COLOR)
    # Ear pieces are cast side plates, not exposed high-tech components.
    for side in [-1, 1]:
        draw_circle(base + Vector2(side * 11, -12), 3.8, ROBOT_INK_COLOR)
        draw_circle(base + Vector2(side * 11, -12), 2.8, ROBOT_BRASS_COLOR)
        draw_circle(base + Vector2(side * 11, -12), 1.3, ROBOT_ENAMEL_LIGHT)

    # Face inset, soft eyes, nose and a friendly curved mouth.
    draw_colored_polygon(PoolVector2Array([
        base + Vector2(-4.5, -17), base + Vector2(4.5, -17),
        base + Vector2(7.5, -14), base + Vector2(7.5, -10),
        base + Vector2(4.5, -7.5), base + Vector2(-4.5, -7.5),
        base + Vector2(-7.5, -10), base + Vector2(-7.5, -14)
    ]), Color(0.22, 0.20, 0.16))
    draw_circle(base + Vector2(-3.2, -12.5), 1.7, Color(0.88, 0.79, 0.57))
    draw_circle(base + Vector2(3.2, -12.5), 1.7, Color(0.88, 0.79, 0.57))
    draw_circle(base + Vector2(-3.2, -12.8), 0.65, Color(0.12, 0.15, 0.13))
    draw_circle(base + Vector2(3.2, -12.8), 0.65, Color(0.12, 0.15, 0.13))
    draw_circle(base + Vector2(0, -9.2), 1.1, ROBOT_BRASS_COLOR)
    draw_arc(base + Vector2(0, -8.7), 3.1, 0.18, PI - 0.18, 12, ROBOT_INK_COLOR, 1.0, true)
    draw_circle(base + Vector2(-7.2, -7.5), 1.2, Color(0.83, 0.48, 0.35, 0.7))
    draw_circle(base + Vector2(7.2, -7.5), 1.2, Color(0.83, 0.48, 0.35, 0.7))

    # A simple old-fashioned winding key on the back.
    draw_line(base + Vector2(-11, -2), base + Vector2(-17, -4), ROBOT_BRASS_COLOR, 2.0)
    draw_circle(base + Vector2(-18, -5), 2.5, ROBOT_BRASS_COLOR)
    draw_circle(base + Vector2(-18, -5), 1.0, ROBOT_BODY_COLOR)

    # One arm presents the carried stone; its reach changes during the throw.
    var arm_start = base + Vector2(10.0 * facing, 3)
    var throw_progress = clamp(float(bot.get("throw_anim", 0.0)) / 0.06, 0.0, 1.0)
    var arm_reach = lerp(14.0, 24.0, throw_progress)
    var arm_end = base + Vector2(arm_reach * facing, lerp(-1.0, -8.0, throw_progress))
    draw_line(arm_start, arm_end, ROBOT_ENAMEL_COLOR, 4.0)
    draw_line(arm_start, arm_end, ROBOT_BRASS_COLOR, 1.2)
    draw_circle(arm_start, 3.0, ROBOT_BRASS_COLOR)
    draw_circle(arm_end, 2.8, ROBOT_BODY_COLOR)
    if bot["carried"] and throw_progress <= 0.0:
        draw_circle(base + Vector2(20.0 * facing, -12), 6.5, Color(0.43, 0.43, 0.40))
        draw_circle(base + Vector2(18.0 * facing, -14), 2.0, Color(0.72, 0.69, 0.61))
