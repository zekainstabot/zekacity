extends SceneTree

var failures = 0

func _init():
    call_deferred("_run")

func _expect(condition, message):
    if not condition:
        failures += 1
        push_error("RUNTIME_SMOKE_FAILED: " + message)

func _run():
    var packed = load("res://Main.tscn")
    _expect(packed != null, "Main.tscn must load")
    if packed == null:
        quit(1)
        return

    var game = packed.instance()
    _expect(game != null, "main scene must instance")
    if game == null:
        quit(1)
        return

    root.add_child(game)
    _expect(game.is_inside_tree(), "main scene must enter SceneTree and complete _ready")
    if game.has_method("_process"):
        game._process(0.016)
    _expect(is_instance_valid(game), "runtime scene remains valid after one process tick")
    root.remove_child(game)
    game.free()

    if failures > 0:
        push_error("RUNTIME_SMOKE_TESTS_FAILED count=%d" % failures)
        quit(1)
        return

    print("MAIN_SCENE_RUNTIME_SMOKE_OK")
    quit(0)
