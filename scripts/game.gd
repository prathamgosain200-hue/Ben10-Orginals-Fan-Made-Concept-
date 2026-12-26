extends Node2D

const AlienCatalog = preload("res://scripts/alien_catalog.gd")
const LevelCatalog = preload("res://scripts/level_catalog.gd")
const ENEMY_ATLAS: Texture2D = preload("res://assets/sprites/enemy_roster.svg")

const SAVE_PATH := "user://ben10_originals_save.json"
const LEVELS := [
    "Bellwood Forest", "Bellwood Streets", "Abandoned Factory", "Bellwood Sewers",
    "Downtown Bellwood", "Abandoned Carnival", "Old Castle", "Castle Dungeon",
    "Desert Highway", "Alien Crash Site", "Secret Laboratory", "Null Void",
    "Forever Knights Base", "Vilgax Spaceship", "Final Showdown",
    "Welcome to the Future", "The Ultimate Team-Up"
]
const BOSSES := ["Mutant Alpha", "Gang Leader", "Dr. Animo", "Sewer Brute", "Zombozo", "Freak Leader", "Hex", "Charmcaster", "SixSix", "Kraab", "Kevin 11", "Void Warden", "Knight Commander", "Vilgax Champion", "Vilgax", "Future Vilgax", "Vilgax & Dr. Animo"]
const WAVES := [
    ["Wild creatures", "Mutant wolves", "Forest brute"], ["Street punks", "Gang bruisers", "Gang enforcers"],
    ["Animo frogs", "Mutant bats", "Lab mutants"], ["Sewer crawlers", "Toxic slimes", "Mutant brute"],
    ["Carnival clowns", "Acrobats", "Zombozo crew"], ["Circus freaks", "Strongmen", "Fire jugglers"],
    ["Castle guards", "Hex minions", "Enchanted armor"], ["Spell wisps", "Stone guardians", "Magic constructs"],
    ["Highway raiders", "Drone scouts", "Bounty hunters"], ["Kraab drones", "Alien scouts", "Combat bots"],
    ["Mutated thugs", "Energy mutants", "Kevin's minions"], ["Null Void beasts", "Phase crawlers", "Void stalkers"],
    ["Knight recruits", "Armored guards", "Elite knights"], ["Vilgaxian soldiers", "War drones", "Elite guards"],
    ["Vilgaxian soldiers", "Heavy bots", "War commander"], ["Future drones", "Mutant invaders", "Vilgaxian elites"],
    ["Animo mutants", "Vilgaxian soldiers", "Future war machines"]
]
const CUTSCENES := [
    ["BEN: Bellwood Forest mein kuch ajeeb ho raha hai.","GWEN: Sambhal kar, Ben. Ye normal animals nahi lag rahe.","MAX: Omnitrix ready rakho. Humein source dhoondhna hai."],
    ["BEN: Bellwood ki streets par bhi hungama?","GWEN: Mutants shehar mein fail rahe hain.","MAX: Civilians ko safe rakhna pehli priority hai."],
    ["BEN: Ye factory Dr. Animo ki hai!","ANIMO: Mere experiments ko koi nahi rok sakta!","BEN: Tere experiments aaj yahin band honge."],
    ["GWEN: Mutants sewer system mein chhupe hain.","BEN: Great. Bellwood ki sabse badbudaar mission.","MAX: Dhyaan se. Neeche kuch bhi ho sakta hai."],
    ["BEN: Downtown mein Zombozo ka circus?","ZOMBOZO: Show shuru hone wala hai, bachche!","BEN: Tera show ab cancel."],
    ["GWEN: Carnival traps se bhara hua hai.","BEN: Clowns se zyada mujhe unke traps pasand nahi.","MAX: Team ke saath raho."],
    ["BEN: Purana castle... Hex yahin hoga.","HEX: Tumhari himmat yahin khatam hogi.","GWEN: Magic ko magic se jawab milega."],
    ["CHARMCASTER: Is dungeon se koi bachkar nahi jaata.","BEN: Main koi normal visitor nahi hoon.","GWEN: Ben, uske spells par nazar rakho."],
    ["MAX: Desert highway par alien bounty hunters hain.","BEN: SixSix ko lagta hai woh mujhe pakad lega?","BEN: Dekhte hain."],
    ["BEN: Crash site par alien technology hai.","MAX: Kraab us technology ko le jaane aaya hai.","BEN: Pehle usse rokna hoga."],
    ["KEVIN: Tumhara Omnitrix mujhe chahiye, Ben!","BEN: Kevin, ye tumhara last chance hai.","GWEN: Ben, uski energy unstable hai!"],
    ["MAX: Null Void ka portal khul gaya hai.","BEN: Andar jaakar sabko wapas bhejte hain.","GWEN: Portal ko zyada der khula mat rehne dena."],
    ["BEN: Forever Knights phir se?","MAX: Unka base band karna hoga.","BEN: Chalo, armour party khatam karte hain."],
    ["BEN: Vilgax ka warship... finally.","VILGAX: Omnitrix ab mera hoga!","BEN: Sapne dekhna band kar, Vilgax."],
    ["VILGAX: Is baar tum nahi bachoge, Tennyson!","BEN: Bellwood ke liye, aur sabke liye!","MAX: Team, final assault!"],
    ["BEN: Ye future Bellwood hai?","BEN 10,000: Tum kaafi late ho, kid.","BEN: Wait... tum main ho?"],
    ["BEN 10,000: Vilgax aur Animo ne milkar attack kiya hai.","BEN: To phir dono ko saath mein haraate hain!","BEN 10,000: Team-up time. Let's go!"]
]
const TRANSFORM_DURATION := 720.0
const OMNITRIX_COOLDOWN := 7.5
const WORLD_WIDTH := 2400.0

var mode := "menu"
var dialogue_index := 0
var dialogue_active := false
var current_level := 0
var unlocked_level := 0
var player_hp := 5
var enemy_hp := 4
var enemy_max_hp := 4
var enemy_x := 690.0
var enemy_y := 418.0
var enemy_speed := 42.0
var enemy_attack_clock := 0.0
var enemy_attack_gap := 2.0
var enemy_flash := 0.0
var boss_phase := 0
var boss_attack_state := "approach"
var boss_telegraph_left := 0.0
var boss_special_clock := 0.0
var hazard_clock := 0.0
var platforms: Array[StaticBody2D] = []
var enemy_wave := 0
var boss_active := false
var transform_left := 0.0
var recharge_left := 0.0
var alien_active := false
var unlocked_aliens: Array[int] = [1, 2, 3, 4]
var selected_alien := 1
var score := 0
var camera_offset := 0.0
var level_time := 0.0
var attack_cooldown := 0.0
var ability_cooldown := 0.0
var special_effect_left := 0.0
var invulnerable_left := 0.0
var message := "PRESS ENTER TO START"
var player: CharacterBody2D
var save_data: Dictionary = {}
var touch_left := false
var touch_right := false
var touch_jump := false
var touch_attack := false
var touch_transform := false
var touch_select := false
var touch_pause := false

func _ready() -> void:
    player = $Player
    _bind_keys()
    _load_save()
    queue_redraw()

func _bind_keys() -> void:
    var binds := {"move_left":[KEY_A,KEY_LEFT], "move_right":[KEY_D,KEY_RIGHT], "jump":[KEY_SPACE,KEY_W,KEY_UP], "attack":[KEY_J,KEY_Z], "special":[KEY_H,KEY_V], "transform":[KEY_K,KEY_X], "select_alien":[KEY_L,KEY_C], "pause":[KEY_ESCAPE,KEY_P], "confirm":[KEY_ENTER,KEY_KP_ENTER]}
    for action in binds:
        if not InputMap.has_action(action): InputMap.add_action(action)
        for code in binds[action]:
            var ev := InputEventKey.new()
            ev.physical_keycode = code
            if not InputMap.action_has_event(action, ev): InputMap.action_add_event(action, ev)

func _process(delta: float) -> void:
    if mode == "story":
        if Input.is_action_just_pressed("confirm"):
            advance_dialogue()
    elif mode == "game":
        level_time += delta
        attack_cooldown = maxf(0.0, attack_cooldown - delta)
        ability_cooldown = maxf(0.0, ability_cooldown - delta)
        special_effect_left = maxf(0.0, special_effect_left - delta)
        invulnerable_left = maxf(0.0, invulnerable_left - delta)
        enemy_flash = maxf(0.0, enemy_flash - delta)
        boss_telegraph_left = maxf(0.0, boss_telegraph_left - delta)
        boss_special_clock += delta
        hazard_clock += delta
        _update_stage_hazards(delta)
        if alien_active:
            transform_left = maxf(0.0, transform_left - delta)
            if transform_left <= 0.0:
                alien_active = false
                player.alien_index = 0
                recharge_left = OMNITRIX_COOLDOWN
                message = "OMNITRIX RECHARGING"
        elif recharge_left > 0.0:
            recharge_left = maxf(0.0, recharge_left - delta)
        _update_enemy(delta)
        if enemy_hp <= 0:
            if enemy_wave < 3:
                enemy_wave += 1
                _spawn_wave()
            else:
                _complete_level()
        if Input.is_action_just_pressed("pause") or touch_pause:
            mode = "pause"
            touch_pause = false
    elif mode == "menu" and Input.is_action_just_pressed("confirm"):
        start_new_game()
    elif mode == "pause" and Input.is_action_just_pressed("confirm"):
        mode = "game"
    elif mode == "game_over" and Input.is_action_just_pressed("confirm"):
        start_new_game()
    queue_redraw()

func _update_enemy(delta: float) -> void:
    if enemy_hp <= 0: return
    var distance := player.position.x - enemy_x
    if absf(distance) > 75.0:
        enemy_x += signf(distance) * enemy_speed * delta
    enemy_attack_clock += delta
    if boss_active:
        _update_boss_pattern(delta, distance)
    elif absf(distance) < 95.0 and enemy_attack_clock >= enemy_attack_gap:
        enemy_attack_clock = 0.0
        _damage_player(1, "ENEMY HIT")

func advance_dialogue() -> void:
    if mode != "story": return
    dialogue_index += 1
    if dialogue_index >= CUTSCENES[current_level].size():
        mode = "game"
        dialogue_active = false
        message = "MISSION START"

func _damage_player(amount: int, label: String) -> void:
    if invulnerable_left > 0.0 or mode != "game": return
    player_hp = maxi(0, player_hp - amount)
    invulnerable_left = 0.9
    message = label + " — WATCH YOUR HEALTH"
    if player_hp <= 0:
        mode = "game_over"
        message = "BEN DOWN — PRESS ENTER TO RESTART"

func _update_boss_pattern(delta: float, distance: float) -> void:
    # Bosses telegraph heavy attacks before committing, so players can dodge.
    var hp_ratio := float(enemy_hp) / maxf(1.0, float(enemy_max_hp))
    boss_phase = 2 if hp_ratio <= 0.30 else (1 if hp_ratio <= 0.65 else 0)
    if boss_attack_state == "approach":
        if absf(distance) < 270.0 and boss_special_clock >= maxf(1.0, 3.1 - boss_phase*0.55):
            boss_attack_state = "telegraph"
            boss_telegraph_left = 0.72 if boss_phase == 0 else 0.52
            boss_special_clock = 0.0
            message = "BOSS WINDING UP — DODGE!"
        elif absf(distance) < 130.0 and enemy_attack_clock >= enemy_attack_gap:
            enemy_attack_clock = 0.0
            _damage_player(1, "BOSS MELEE")
    elif boss_attack_state == "telegraph":
        if boss_telegraph_left <= 0.0:
            boss_attack_state = "strike"
            var reach := 210.0 + boss_phase*65.0
            if absf(distance) < reach:
                _damage_player(2 if boss_phase == 2 else 1, "BOSS SPECIAL ATTACK")
            else:
                message = "BOSS ATTACK MISSED — COUNTER!"
            boss_attack_state = "recover"
            boss_special_clock = 0.0
    elif boss_attack_state == "recover" and boss_special_clock >= (1.15 if boss_phase == 0 else 0.85):
        boss_attack_state = "approach"
        enemy_attack_clock = 0.0

func _update_stage_hazards(delta: float) -> void:
    if hazard_clock < 1.0: return
    hazard_clock = 0.0
    var cycle := int(level_time / 3.0) % 5
    var hazard_x := 360.0 + float(cycle) * 440.0
    if absf(player.position.x - hazard_x) < 42.0 and player.position.y > 400.0:
        _damage_player(1, "STAGE HAZARD")

func start_new_game() -> void:
    current_level = 0
    unlocked_level = 0
    score = 0
    player_hp = 5
    unlocked_aliens = [1, 2, 3, 4]
    selected_alien = 1
    alien_active = false
    transform_left = 0.0
    recharge_left = 0.0
    _start_level(0)

func continue_game() -> void:
    if save_data.is_empty():
        start_new_game()
        return
    current_level = clampi(int(save_data.get("current_level", 0)), 0, 16)
    unlocked_level = clampi(int(save_data.get("unlocked_level", 0)), 0, 16)
    _start_level(current_level)
    player.position = Vector2(float(save_data.get("player_x", 120)), float(save_data.get("player_y", 420)))
    player_hp = int(save_data.get("player_hp", 5))
    selected_alien = int(save_data.get("selected_alien", 1))
    unlocked_aliens = save_data.get("unlocked_aliens", [1, 2, 3, 4])
    alien_active = bool(save_data.get("alien_active", false))
    transform_left = float(save_data.get("transform_left", 0.0))
    recharge_left = float(save_data.get("recharge_left", 0.0))
    player.alien_index = selected_alien if alien_active else 0
    enemy_wave = int(save_data.get("enemy_wave", 0))
    enemy_hp = int(save_data.get("enemy_hp", enemy_hp))
    mode = "game"
    message = "SAVE RESTORED"

func _start_level(index: int) -> void:
    current_level = clampi(index, 0, LEVELS.size() - 1)
    player.position = Vector2(120, 420)
    player.velocity = Vector2.ZERO
    player_hp = maxi(player_hp, 1)
    level_time = 0.0
    enemy_wave = 0
    _spawn_wave()
    _build_stage_platforms()
    dialogue_index = 0
    dialogue_active = true
    mode = "story"
    message = "MISSION: " + LEVELS[current_level].to_upper()

func _spawn_wave() -> void:
    if enemy_wave < 3:
        enemy_max_hp = 3 + enemy_wave + current_level / 5
        enemy_hp = enemy_max_hp
        boss_active = false
        enemy_speed = 38.0 + enemy_wave * 9.0 + current_level * 1.4
        enemy_attack_gap = 2.2 - enemy_wave * 0.18
        message = "WAVE " + str(enemy_wave + 1) + ": " + WAVES[current_level][enemy_wave].to_upper()
    else:
        enemy_max_hp = 12 + current_level * 2
        enemy_hp = enemy_max_hp
        boss_active = true
        enemy_speed = 48.0 + current_level * 1.8
        enemy_attack_gap = 1.55
        message = "BOSS: " + BOSSES[current_level].to_upper()
    enemy_x = minf(player.position.x + 470.0, WORLD_WIDTH - 100.0)
    enemy_attack_clock = 0.0
    boss_attack_state = "approach"
    boss_special_clock = 0.0
    boss_telegraph_left = 0.0

func _build_stage_platforms() -> void:
    for old in platforms:
        if is_instance_valid(old): old.queue_free()
    platforms.clear()
    var layout := LevelCatalog.get_level(current_level)
    var accent := Color("#" + str(layout.accent))
    for i in range(4):
        var x := 310.0 + i*520.0
        var y := 340.0 - float((i+current_level)%3)*38.0
        var body := StaticBody2D.new()
        body.position = Vector2(x,y)
        var shape_node := CollisionShape2D.new()
        var shape := RectangleShape2D.new()
        shape.size = Vector2(150,18)
        shape_node.shape = shape
        body.add_child(shape_node)
        add_child(body)
        platforms.append(body)

func player_attack() -> void:
    if mode != "game" or enemy_hp <= 0 or attack_cooldown > 0.0: return
    attack_cooldown = 0.42 if alien_active else 0.55
    if absf(player.position.x - enemy_x) < (185.0 if alien_active else 125.0):
        var damage := 3 if alien_active else 1
        if selected_alien == 1: damage += 1
        enemy_hp = maxi(0, enemy_hp - damage)
        enemy_flash = 0.16
        score += 10 * damage
        message = "ALIEN STRIKE! -" + str(damage) if alien_active else "PUNCH HIT! -" + str(damage)
    else:
        message = "TOO FAR — MOVE CLOSER"


func use_alien_ability() -> void:
    if mode != "game" or not alien_active:
        message = "TRANSFORM FIRST — SELECT AN ALIEN"
        return
    var data := AlienCatalog.get_alien(selected_alien)
    if ability_cooldown > 0.0:
        message = "ABILITY RECHARGING: " + str(snappedf(ability_cooldown, 0.1)) + "s"
        return
    ability_cooldown = float(data.cooldown)
    special_effect_left = 0.28
    var distance := absf(player.position.x - enemy_x)
    if distance <= float(data.range):
        var damage := int(data.damage)
        enemy_hp = maxi(0, enemy_hp - damage)
        enemy_flash = 0.22
        score += damage * 15
        message = str(data.ability).to_upper() + "  -" + str(damage)
    else:
        message = str(data.ability).to_upper() + " — TARGET OUT OF RANGE"

func request_transform() -> void:
    if mode != "game" or alien_active or recharge_left > 0.0: return
    if unlocked_aliens.is_empty(): return
    alien_active = true
    transform_left = TRANSFORM_DURATION
    player.alien_index = selected_alien
    message = "TRANSFORM: " + player.alien_names[selected_alien]

func select_next_alien() -> void:
    if unlocked_aliens.is_empty(): return
    var idx := unlocked_aliens.find(selected_alien)
    selected_alien = unlocked_aliens[(idx + 1) % unlocked_aliens.size()]
    if alien_active: player.alien_index = selected_alien
    message = "SELECTED: " + player.alien_names[selected_alien]

func _complete_level() -> void:
    unlocked_level = mini(LEVELS.size() - 1, maxi(unlocked_level, current_level + 1))
    score += 250 + current_level * 50
    if current_level in [2, 4, 6, 8, 10, 12, 14]:
        var unlock_id: int = int({2:5, 4:6, 6:7, 8:8, 10:9, 12:10, 14:11}.get(current_level, 5))
        if not unlocked_aliens.has(unlock_id): unlocked_aliens.append(unlock_id)
    save_progress()
    if current_level < 16:
        var cleared: String = LEVELS[current_level]
        current_level += 1
        _start_level(current_level)
        message = "MISSION CLEAR: " + cleared.to_upper()
    else:
        mode = "complete"
        message = "THE TEAM SAVED THE FUTURE!"
        save_progress()

func save_progress() -> void:
    save_data = {"current_level":current_level, "unlocked_level":unlocked_level, "player_hp":player_hp, "player_x":player.position.x, "player_y":player.position.y, "selected_alien":selected_alien, "unlocked_aliens":unlocked_aliens, "alien_active":alien_active, "transform_left":transform_left, "recharge_left":recharge_left, "enemy_wave":enemy_wave, "enemy_hp":enemy_hp, "score":score}
    var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify(save_data, "\t"))
        f.flush()

func _load_save() -> void:
    if not FileAccess.file_exists(SAVE_PATH): return
    var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if f:
        var parsed = JSON.parse_string(f.get_as_text())
        if parsed is Dictionary:
            save_data = parsed
            current_level = clampi(int(parsed.get("current_level", 0)), 0, 16)
            unlocked_level = clampi(int(parsed.get("unlocked_level", 0)), 0, 16)
            score = int(parsed.get("score", 0))

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        _handle_touch(event.position, event.pressed)
    elif event is InputEventScreenDrag:
        _set_touch_direction(event.position)

func _handle_touch(pos: Vector2, pressed: bool) -> void:
    if mode == "story":
        if pressed: advance_dialogue()
        return
    if mode == "menu":
        if pressed and pos.y > 300.0:
            if save_data.is_empty(): start_new_game()
            else: continue_game()
        return
    if mode != "game": return
    if pos.y < 70.0 and pos.x > 850.0:
        touch_pause = pressed
        return
    if pos.y > 385.0:
        if pos.x < 170.0:
            touch_left = pressed
        elif pos.x < 320.0:
            touch_right = pressed
        elif pos.x > 790.0:
            if pressed: player_attack()
        elif pos.x > 635.0:
            if pressed: use_alien_ability()
        elif pos.x > 510.0:
            if pressed: request_transform()
        elif pos.x > 390.0:
            if pressed: select_next_alien()
        elif pos.x > 250.0:
            touch_jump = pressed
    if not pressed:
        if pos.x < 170.0: touch_left = false
        if pos.x < 320.0 and pos.x >= 170.0: touch_right = false
        if pos.x >= 250.0: touch_jump = false

func _set_touch_direction(pos: Vector2) -> void:
    if pos.y > 385.0:
        touch_left = pos.x < 170.0
        touch_right = pos.x >= 170.0 and pos.x < 320.0

func touch_axis() -> float:
    return float(touch_right) - float(touch_left)

func touch_jump_pressed() -> bool:
    if touch_jump:
        touch_jump = false
        return true
    return false

func _draw() -> void:
    _draw_environment()
    if mode == "menu":
        draw_set_transform(Vector2(camera_offset, player.position.y - 270.0))
        _draw_menu()
        draw_set_transform(Vector2.ZERO)
        return
    _draw_enemy()
    _draw_platforms()
    # Camera-following world art above; HUD and touch controls are screen-space.
    draw_set_transform(Vector2(camera_offset, player.position.y - 270.0))
    _draw_hud()
    _draw_touch_controls()
    if mode == "story":
        _draw_cutscene()
    elif mode == "pause":
        draw_rect(Rect2(180,170,600,190), Color(0.02,0.04,0.08,0.9))
        _text("PAUSED", Vector2(400,240), 34, Color("#9cff5c"))
        _text("PRESS ENTER TO RESUME", Vector2(330,285), 18)
    elif mode == "game_over":
        draw_rect(Rect2(180,170,600,190), Color(0.02,0.04,0.08,0.92))
        _text("BEN DOWN", Vector2(390,240), 34, Color("#ff6a62"))
        _text("PRESS ENTER TO RESTART", Vector2(320,285), 18)
    elif mode == "complete":
        draw_rect(Rect2(180,170,600,190), Color(0.02,0.04,0.08,0.92))
        _text("CAMPAIGN COMPLETE", Vector2(300,245), 30, Color("#9cff5c"))
    draw_set_transform(Vector2.ZERO)

func _draw_environment() -> void:
    var level := LevelCatalog.get_level(current_level)
    var sky := Color("#" + str(level.sky))
    var far := Color("#" + str(level.far))
    var ground := Color("#" + str(level.ground))
    var accent := Color("#" + str(level.accent))
    draw_rect(Rect2(-1000,-1000,WORLD_WIDTH+2000,2000), sky)
    # Distant skyline / terrain moves slower than the foreground camera.
    draw_set_transform(Vector2(camera_offset * 0.78, 0))
    for i in range(16):
        var x := float(i * 180 - 120)
        var h := 105.0 + float((i * 37 + current_level * 19) % 130)
        draw_rect(Rect2(x, 150.0-h, 135, h), far.darkened(float(i%3)*0.07))
        for w in range(3):
            draw_rect(Rect2(x+15+w*34, 170.0-h, 9, 11), accent.darkened(0.18))
    # Landmark silhouette changes by campaign region.
    if current_level in [0,1,4,15,16]:
        for i in range(5):
            var bx := float(260 + i*390)
            draw_rect(Rect2(bx, 70, 110, 340), far.darkened(0.12))
            draw_rect(Rect2(bx+14, 95, 82, 10), accent.darkened(0.15))
            draw_rect(Rect2(bx+46, 40, 18, 30), accent)
    elif current_level in [6,7,12]:
        for i in range(4):
            var tx := float(230+i*510)
            draw_rect(Rect2(tx, 75, 90, 340), far)
            draw_colored_polygon(PackedVector2Array([Vector2(tx-18,75),Vector2(tx+45,15),Vector2(tx+108,75)]),far.lightened(0.15))
    elif current_level in [13,14]:
        for i in range(6):
            var sx := float(180+i*390)
            draw_rect(Rect2(sx, 90, 160, 330), far.darkened(0.18))
            draw_rect(Rect2(sx+22, 125, 116, 9), accent)
    else:
        for i in range(8):
            var px := float(120+i*310)
            draw_rect(Rect2(px, 250, 120, 170), far.darkened(0.1))
            draw_rect(Rect2(px+18, 275, 84, 7), accent.darkened(0.2))
    draw_set_transform(Vector2.ZERO)
    # Foreground ground and stage-specific hazard markings.
    draw_rect(Rect2(0,455,WORLD_WIDTH,220),ground)
    draw_rect(Rect2(0,450,WORLD_WIDTH,8),accent)
    for i in range(55):
        var gx := float(i*47)
        draw_rect(Rect2(gx,470+(i%3)*9,25,3),accent.darkened(0.28))
    var hazard_color := accent.lightened(0.1)
    for i in range(5):
        var hx := float(360+i*440)
        draw_rect(Rect2(hx,438,92,12),hazard_color.darkened(0.18))
        draw_rect(Rect2(hx+8,430,76,5),hazard_color)
    if current_level >= 15:
        for i in range(7):
            var fx := float(180+i*330)
            draw_rect(Rect2(fx,120+(i%3)*38,105,4),Color("#47d7e7"))
            draw_rect(Rect2(fx+30,124+(i%3)*38,4,25),Color("#47d7e7"))
func _draw_cutscene() -> void:
    draw_rect(Rect2(32,345,896,165),Color(0.015,0.025,0.05,0.94))
    draw_rect(Rect2(32,345,896,5),Color("#91ff58"))
    _text("BEN 10 ORIGINALS  //  "+LEVELS[current_level].to_upper(),Vector2(55,378),15,Color("#9cff5c"))
    var lines: Array = CUTSCENES[current_level]
    var line := str(lines[mini(dialogue_index,lines.size()-1)])
    var speaker_end := line.find(":")
    if speaker_end > 0:
        _text(line.substr(0,speaker_end).to_upper(),Vector2(55,414),15,Color("#ffe28a"))
        _text(line.substr(speaker_end+1).strip_edges(),Vector2(55,449),17,Color.WHITE)
    _text("TAP / ENTER TO CONTINUE  "+str(dialogue_index+1)+"/"+str(lines.size()),Vector2(600,485),12,Color("#9bd9e8"))

func _draw_platforms() -> void:
    var accent := Color("#" + str(LevelCatalog.get_level(current_level).accent))
    for body in platforms:
        if is_instance_valid(body):
            var p := body.position
            draw_rect(Rect2(p.x-75,p.y-9,150,18),accent.darkened(0.35))
            draw_rect(Rect2(p.x-75,p.y-9,150,4),accent)

func _draw_enemy() -> void:
    var frame := clampi(current_level, 0, 16)
    var scale_factor := 1.35 if boss_active else 1.0
    var target := Rect2(enemy_x-16.0*scale_factor, 356.0-8.0*scale_factor, 32.0*scale_factor, 64.0*scale_factor)
    draw_texture_rect_region(ENEMY_ATLAS, target, Rect2(frame*32.0,0,32,64), Color.WHITE if enemy_flash>0.0 else Color.WHITE, false)
    if boss_active and boss_attack_state == "telegraph":
        draw_arc(Vector2(enemy_x,382), 65.0 + boss_phase*18.0, 0.0, TAU, 32, Color("#ff665e"), 4.0)
    if special_effect_left > 0.0:
        draw_line(Vector2(player.position.x, 382), Vector2(enemy_x, 382), Color("#9cff5c"), 5.0)
        draw_circle(Vector2(enemy_x, 382), 13.0 + (0.28-special_effect_left)*28.0, Color(0.5,1.0,0.35,0.45))

func _draw_hud() -> void:
    draw_rect(Rect2(12,10,936,112),Color(0.015,0.025,0.05,0.86))
    _text(LEVELS[current_level].to_upper(),Vector2(25,34),18,Color("#9cff5c"))
    _text("BEN",Vector2(25,61),13)
    for i in range(5):
        draw_rect(Rect2(70+i*22,48,17,12),Color("#62e66d") if i < player_hp else Color("#4b5660"))
    _text("SCORE "+str(score),Vector2(25,88),14,Color("#f6d879"))
    _text("OMNITRIX",Vector2(200,60),13,Color("#8dff55"))
    var meter := transform_left/TRANSFORM_DURATION if alien_active else (1.0-recharge_left/OMNITRIX_COOLDOWN if recharge_left>0 else 1.0)
    draw_rect(Rect2(285,48,170,14),Color("#293746"))
    draw_rect(Rect2(285,48,170.0*clampf(meter,0.0,1.0),14),Color("#7fff55") if recharge_left<=0 else Color("#e3b84f"))
    _text(player.alien_names[selected_alien] if selected_alien < player.alien_names.size() else "BEN",Vector2(470,60),13)
    _text("POWER "+str(snappedf(ability_cooldown,0.1))+"s" if ability_cooldown>0.0 else "POWER READY",Vector2(470,105),11,Color("#8de8ff"))
    _text("ACTIVE "+str(int(transform_left))+"s" if alien_active else ("READY" if recharge_left<=0 else "RECHARGE "+str(snappedf(recharge_left,0.1))+"s"),Vector2(470,88),12,Color("#a8e8a0"))
    _text(message,Vector2(25,112),12,Color("#ffe28a"))
    _text(("BOSS " if boss_active else "ENEMY ")+str(enemy_hp)+"/"+str(enemy_max_hp),Vector2(700,31),13)
    if boss_active: _text("PHASE "+str(boss_phase+1)+"  "+boss_attack_state.to_upper(),Vector2(700,91),11,Color("#ff9c8c"))
    draw_rect(Rect2(700,40,220,13),Color("#29313b"))
    draw_rect(Rect2(700,40,220.0*float(enemy_hp)/maxf(1.0,float(enemy_max_hp)),13),Color("#ed5964") if boss_active else Color("#e49a50"))
    _text("WAVE "+str(mini(enemy_wave+1,4))+"/4",Vector2(700,75),12)

func _draw_touch_controls() -> void:
    var controls := [{"r":Rect2(18,475,70,52),"t":"◀"},{"r":Rect2(94,475,70,52),"t":"▶"},{"r":Rect2(250,475,76,52),"t":"JUMP"},{"r":Rect2(390,475,78,52),"t":"CYCLE"},{"r":Rect2(510,475,82,52),"t":"OMNI"},{"r":Rect2(635,475,82,52),"t":"POWER"},{"r":Rect2(790,475,82,52),"t":"HIT"}]
    for c in controls:
        draw_rect(c.r,Color(0.06,0.12,0.18,0.82),true,2.0)
        draw_rect(c.r,Color("#80bd78"),false,2.0)
        _text(c.t,c.r.position+Vector2(12,33),14,Color.WHITE)

func _draw_menu() -> void:
    draw_rect(Rect2(0,0,960,540),Color("#0b1729"))
    for i in range(12):
        draw_rect(Rect2(i*86,250-(i%3)*22,60,290),Color("#18334b"))
    draw_rect(Rect2(0,450,960,90),Color("#263b38"))
    _text("BEN 10",Vector2(365,130),25,Color("#ffffff"))
    _text("ORIGINALS",Vector2(300,195),48,Color("#91ff58"))
    _text("BELLWOOD • NULL VOID • FUTURE COLLISION",Vector2(220,250),17,Color("#b9d8e6"))
    _text("TAP TO "+("CONTINUE" if not save_data.is_empty() else "START") ,Vector2(350,355),22,Color("#ffe28a"))
    _text("MOVE  •  JUMP  •  ATTACK  •  TRANSFORM",Vector2(250,405),15)

func _text(value: String, at: Vector2, size: int, color: Color = Color.WHITE) -> void:
    draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
