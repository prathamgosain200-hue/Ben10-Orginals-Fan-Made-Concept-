extends CharacterBody2D

const ALIEN_ATLAS: Texture2D = preload("res://assets/sprites/alien_roster.svg")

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
    var frame := clampi(alien_index, 0, 12)
    var bob := sin(anim_clock * 9.0) * 1.5 if is_on_floor() and absf(velocity.x) > 1.0 else 0.0
    var scale_factor := 1.0
    if alien_index == 2: scale_factor = 1.18
    if alien_index == 6: scale_factor = 0.72
    if alien_index == 12: scale_factor = 1.42
    var target := Rect2(-16.0*scale_factor, -62.0*scale_factor + bob, 32.0*scale_factor, 64.0*scale_factor)
    var source := Rect2(frame * 32.0, 0.0, 32.0, 64.0)
    draw_texture_rect_region(ALIEN_ATLAS, target, source, Color.WHITE, false)
    # Small Omnitrix pulse on the wrist makes the transformation state readable.
    if alien_index == 0:
        draw_rect(Rect2(11.0*facing, -35.0+bob, 5, 5), Color("#9cff5c"))
