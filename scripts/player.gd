extends CharacterBody2D

const SPEED := 205.0
const JUMP_VELOCITY := -390.0
var gravity := 1050.0
var alien_index := 0
var anim_clock := 0.0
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
    if Input.is_action_just_pressed("jump") and is_on_floor(): velocity.y = JUMP_VELOCITY
    var direction := Input.get_axis("move_left", "move_right")
    velocity.x = direction * SPEED * (1.5 if alien_index == 3 else 1.0)
    if Input.is_action_just_pressed("attack"): game.player_attack()
    if Input.is_action_just_pressed("transform"): game.request_transform()
    if Input.is_action_just_pressed("select_alien"): game.select_next_alien()
    move_and_slide()
    position.x = clampf(position.x, 25.0, 930.0)
    if position.y > 560.0:
        position = Vector2(120, 420)
        velocity = Vector2.ZERO
    queue_redraw()

func _draw() -> void:
    var c: Color = alien_colors[alien_index]
    var bob := sin(anim_clock * 9.0) * 1.5 if is_on_floor() and absf(velocity.x) > 1.0 else 0.0
    draw_rect(Rect2(-10, -18 + bob, 8, 18), Color("#20283c"))
    draw_rect(Rect2(2, -18 - bob, 8, 18), Color("#20283c"))
    draw_rect(Rect2(-12, -43 + bob, 24, 27), c)
    draw_rect(Rect2(-9, -40 + bob, 18, 4), Color("#d9e4dc"))
    draw_rect(Rect2(-10, -59 + bob, 20, 17), Color("#e5b28b") if alien_index == 0 else c.lightened(0.16))
    draw_rect(Rect2(-11, -64 + bob, 7, 7), Color("#382b25"))
    draw_rect(Rect2(-4, -67 + bob, 9, 8), Color("#382b25"))
    draw_rect(Rect2(4, -63 + bob, 7, 5), Color("#382b25"))
    draw_rect(Rect2(-5, -53 + bob, 3, 2), Color("#17202a"))
    draw_rect(Rect2(3, -53 + bob, 3, 2), Color("#17202a"))
    draw_rect(Rect2(-4, -33 + bob, 8, 8), Color("#101b25"))
    draw_rect(Rect2(-2, -31 + bob, 4, 4), Color("#8cff52"))
