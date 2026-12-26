extends CharacterBody2D

const SPEED := 205.0
const JUMP_VELOCITY := -390.0
var gravity := 1050.0
var alien_index := 0
var anim_clock := 0.0
var facing := 1.0
var alien_names := ["BEN", "HEATBLAST", "FOUR ARMS", "XLR8", "DIAMONDHEAD", "WILDMUTT", "GREY MATTER", "UPGRADE", "STINKFLY", "RIPJAWS", "GHOSTFREAK", "DITTO", "WAY BIG"]
var alien_colors := [Color("#37bd63"), Color("#f0782b"), Color("#a64cce"), Color("#46c8df"), Color("#50c8bd"), Color("#b87544"), Color("#8b9ba9"), Color("#555d73"), Color("#7cbb55"), Color("#4d91c7"), Color("#d6e4dc"), Color("#9bdf54"), Color("#d35a59")]

func _physics_process(delta: float) -> void:
    anim_clock += delta
    var game = get_parent()
    if game.mode != "game":
        velocity.x = move_toward(velocity.x, 0.0, SPEED * 8.0 * delta)
        if not is_on_floor(): velocity.y += gravity * delta
        move_and_slide()
        queue_redraw()
        return
    if not is_on_floor(): velocity.y += gravity * delta
    if (Input.is_action_just_pressed("jump") or game.touch_jump_pressed()) and is_on_floor():
        velocity.y = JUMP_VELOCITY
    var direction := Input.get_axis("move_left", "move_right")
    direction = clampf(direction + game.touch_axis(), -1.0, 1.0)
    if direction != 0.0: facing = signf(direction)
    var speed_multiplier := 1.5 if alien_index == 3 else (0.78 if alien_index == 2 else 1.0)
    velocity.x = direction * SPEED * speed_multiplier
    if Input.is_action_just_pressed("attack"): game.player_attack()
    if Input.is_action_just_pressed("special"): game.use_alien_ability()
    if Input.is_action_just_pressed("transform"): game.request_transform()
    if Input.is_action_just_pressed("select_alien"): game.select_next_alien()
    move_and_slide()
    position.x = clampf(position.x, 25.0, 2300.0)
    if position.y > 600.0:
        position = Vector2(120, 420)
        velocity = Vector2.ZERO
    game.camera_offset = clampf(position.x - 480.0, 0.0, 1440.0)
    queue_redraw()

func _draw() -> void:
    var c: Color = alien_colors[alien_index]
    var bob := sin(anim_clock * 9.0) * 1.5 if is_on_floor() and absf(velocity.x) > 1.0 else 0.0
    var s := 1.0
    if alien_index == 2: s = 1.18
    if alien_index == 6: s = 0.72
    if alien_index == 12: s = 1.42
    draw_set_transform(Vector2.ZERO, 0.0, Vector2(s, s))
    # Silhouette and legs
    draw_rect(Rect2(-12, -18 + bob, 10, 18), Color("#20283c"))
    draw_rect(Rect2(3, -18 - bob, 10, 18), Color("#20283c"))
    # Torso and arms
    draw_rect(Rect2(-14, -44 + bob, 28, 28), c)
    draw_rect(Rect2(-20, -40 + bob, 7, 22), c.darkened(0.12))
    draw_rect(Rect2(13, -40 + bob, 7, 22), c.darkened(0.12))
    # Ben's recognizable green-and-black jacket panel / alien chest markings
    if alien_index == 0:
        draw_rect(Rect2(-10, -42 + bob, 20, 18), Color("#26343a"))
        draw_rect(Rect2(-5, -38 + bob, 10, 10), Color("#82ee4d"))
    else:
        draw_rect(Rect2(-9, -40 + bob, 18, 5), c.lightened(0.25))
        draw_rect(Rect2(-4, -33 + bob, 8, 8), Color("#17202a"))
        draw_rect(Rect2(-2, -31 + bob, 4, 4), Color("#8cff52"))
    # Head, hair / alien crest, face
    draw_rect(Rect2(-11, -61 + bob, 22, 18), Color("#e5b28b") if alien_index == 0 else c.lightened(0.16))
    draw_rect(Rect2(-12, -66 + bob, 24, 8), Color("#382b25") if alien_index == 0 else c.darkened(0.45))
    draw_rect(Rect2(-7, -54 + bob, 3, 3), Color("#17202a"))
    draw_rect(Rect2(4, -54 + bob, 3, 3), Color("#17202a"))
    if alien_index == 1:
        draw_rect(Rect2(-13,-70+bob,8,5),Color("#ffb33f"))
        draw_rect(Rect2(5,-70+bob,8,5),Color("#ffb33f"))
    elif alien_index == 3:
        draw_rect(Rect2(-14,-60+bob,28,5),Color("#e7f8ff"))
    elif alien_index == 4:
        draw_rect(Rect2(-15,-44+bob,30,4),Color("#b8ffff"))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
