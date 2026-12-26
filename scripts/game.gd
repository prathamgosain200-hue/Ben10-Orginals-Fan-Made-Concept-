extends Node2D

const SAVE_PATH := "user://ben10_originals_save.json"
const LEVELS := [
    "Bellwood Forest", "Bellwood Streets", "Abandoned Factory", "Bellwood Sewers",
    "Downtown Bellwood", "Abandoned Carnival", "Old Castle", "Castle Dungeon",
    "Desert Highway", "Alien Crash Site", "Secret Laboratory", "Null Void",
    "Forever Knights Base", "Vilgax Spaceship", "Final Showdown",
    "Welcome to the Future", "The Ultimate Team-Up"
]
const BOSSES := ["Forest Mutant Alpha", "Street Gang Leader", "Dr. Animo", "Sewer Mutant Brute", "Zombozo", "Circus Freaks Leader", "Hex", "Charmcaster", "SixSix", "Kraab", "Kevin 11", "Null Void Warden", "Forever Knight Commander", "Vilgax's Champion", "Vilgax", "Future Vilgax", "Vilgax & Dr. Animo"]
const WAVES := [
    ["Wild creatures", "Mutant wolves", "Forest brute"], ["Street punks", "Gang bruisers", "Gang enforcers"],
    ["Animo frogs", "Mutant bats", "Lab mutants"], ["Sewer crawlers", "Toxic slimes", "Mutant brute"],
    ["Carnival clowns", "Acrobats", "Zombozo's crew"], ["Circus freaks", "Strongmen", "Fire jugglers"],
    ["Castle guards", "Hex's minions", "Enchanted armor"], ["Spell wisps", "Stone guardians", "Charmcaster's constructs"],
    ["Highway raiders", "Drone scouts", "Bounty hunters"], ["Kraab's drones", "Alien scouts", "Combat bots"],
    ["Mutated thugs", "Energy mutants", "Kevin's minions"], ["Null Void beasts", "Phase crawlers", "Void stalkers"],
    ["Knight recruits", "Armored guards", "Elite knights"], ["Vilgaxian soldiers", "War drones", "Elite guards"],
    ["Vilgaxian soldiers", "Heavy bots", "War commander"], ["Future drones", "Mutant invaders", "Vilgaxian elites"],
    ["Animo mutants", "Vilgaxian soldiers", "Future war machines"]
]

const TRANSFORM_DURATION := 720.0
const OMNITRIX_COOLDOWN := 7.5
var mode := "menu"
var current_level := 0
var unlocked_level := 0
var player_hp := 5
var enemy_hp := 4
var enemy_max_hp := 4
var enemy_x := 690.0
var enemy_wave := 0
var boss_active := false
var transform_left := 0.0
var recharge_left := 0.0
var alien_active := false
var unlocked_aliens: Array[int] = [1, 2]
var selected_alien := 1
var score := 0
var message := "PRESS ENTER TO START"
var player: CharacterBody2D
var save_data: Dictionary = {}

func _ready() -> void:
    player = $Player
    _bind_keys()
    _load_save()
    queue_redraw()

func _bind_keys() -> void:
    var binds := {"move_left":[KEY_A,KEY_LEFT], "move_right":[KEY_D,KEY_RIGHT], "jump":[KEY_SPACE,KEY_W,KEY_UP], "attack":[KEY_J,KEY_Z], "transform":[KEY_K,KEY_X], "select_alien":[KEY_L,KEY_C], "pause":[KEY_ESCAPE,KEY_P], "confirm":[KEY_ENTER]}
    for action in binds:
        if not InputMap.has_action(action): InputMap.add_action(action)
        for code in binds[action]:
            var ev := InputEventKey.new()
            ev.physical_keycode = code
            if not InputMap.action_has_event(action, ev): InputMap.action_add_event(action, ev)

func _process(delta: float) -> void:
    if mode == "game":
        if alien_active:
            transform_left = maxf(0.0, transform_left - delta)
            if transform_left <= 0.0:
                alien_active = false
                player.alien_index = 0
                recharge_left = OMNITRIX_COOLDOWN
                message = "OMNITRIX RECHARGING"
        elif recharge_left > 0.0:
            recharge_left = maxf(0.0, recharge_left - delta)
        if enemy_hp > 0:
            enemy_x += signf(player.position.x - enemy_x) * 35.0 * delta
        if Input.is_action_just_pressed("pause"):
            mode = "pause"
        if enemy_hp <= 0:
            if enemy_wave < 3:
                enemy_wave += 1
                _spawn_wave()
            else:
                _complete_level()
    elif mode == "menu" and Input.is_action_just_pressed("confirm"):
        start_new_game()
    elif mode == "pause" and Input.is_action_just_pressed("confirm"):
        mode = "game"
    queue_redraw()

func start_new_game() -> void:
    current_level = 0
    unlocked_level = 0
    score = 0
    player_hp = 5
    unlocked_aliens = [1, 2]
    selected_alien = 1
    alien_active = false
    transform_left = 0.0
    recharge_left = 0.0
    _start_level(0)

func continue_game() -> void:
    if save_data.is_empty():
        start_new_game()
    else:
        _start_level(current_level)
        player.position = Vector2(float(save_data.get("player_x", 120)), float(save_data.get("player_y", 420)))
        player_hp = int(save_data.get("player_hp", 5))
        selected_alien = int(save_data.get("selected_alien", 1))
        unlocked_aliens = save_data.get("unlocked_aliens", [1, 2])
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
    enemy_wave = 0
    _spawn_wave()
    mode = "game"
    message = "MISSION: " + LEVELS[current_level].to_upper()

func _spawn_wave() -> void:
    if enemy_wave < 3:
        enemy_max_hp = 3 + enemy_wave + current_level / 5
        enemy_hp = enemy_max_hp
        boss_active = false
        message = "WAVE " + str(enemy_wave + 1) + ": " + WAVES[current_level][enemy_wave].to_upper()
    else:
        enemy_max_hp = 12 + current_level * 2
        enemy_hp = enemy_max_hp
        boss_active = true
        message = "BOSS: " + BOSSES[current_level].to_upper()
    enemy_x = 700.0

func player_attack() -> void:
    if mode != "game" or enemy_hp <= 0: return
    if absf(player.position.x - enemy_x) < 145.0:
        enemy_hp = max(0, enemy_hp - (3 if alien_active else 1))
        score += 10
        message = "HIT! " + str(enemy_hp) + " HP LEFT"

func request_transform() -> void:
    if mode != "game": return
    if alien_active or recharge_left > 0.0: return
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

func _complete_level() -> void:
    unlocked_level = mini(LEVELS.size() - 1, maxi(unlocked_level, current_level + 1))
    if current_level < 16:
        current_level += 1
        _start_level(current_level)
        message = "MISSION CLEAR — " + LEVELS[current_level - 1].to_upper()
        save_progress()
    else:
        mode = "complete"
        message = "THE TEAM SAVED THE FUTURE!"
        save_progress()

func save_progress() -> void:
    save_data = {"current_level":current_level, "unlocked_level":unlocked_level, "player_hp":player_hp, "player_x":player.position.x, "player_y":player.position.y, "selected_alien":selected_alien, "unlocked_aliens":unlocked_aliens, "alien_active":alien_active, "transform_left":transform_left, "recharge_left":recharge_left, "enemy_wave":enemy_wave, "enemy_hp":enemy_hp}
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

func _draw() -> void:
    draw_rect(Rect2(0,0,960,450), Color("#14243b"))
    for i in range(12):
        var x := float(i * 100) - fposmod(float(current_level * 13), 100.0)
        draw_rect(Rect2(x, 250 + (i % 3) * 18, 70, 200), Color("#203b55"))
    draw_rect(Rect2(0,430,960,110), Color("#263b38"))
    draw_rect(Rect2(0,425,960,8), Color("#65a86b"))
    if mode == "menu":
        _text("BEN 10 ORIGINALS", Vector2(300,145), 34, Color("#91ff58"))
        _text("17 MISSIONS • BELLWOOD TO THE FUTURE", Vector2(255,195), 18)
        _text("ENTER — NEW GAME", Vector2(365,300), 20)
        _text("A/D MOVE  •  SPACE JUMP  •  J ATTACK  •  K TRANSFORM", Vector2(170,370), 15)
        return
    _text(LEVELS[current_level].to_upper(), Vector2(24,34), 19, Color("#9cff5c"))
    _text("BEN HP " + str(player_hp) + "     SCORE " + str(score), Vector2(24,65), 15)
    _text("OMNITRIX  " + ("ACTIVE " + str(int(transform_left)) + "s" if alien_active else ("READY" if recharge_left <= 0 else "RECHARGE " + str(snappedf(recharge_left,0.1)))), Vector2(24,92), 14, Color("#8dff55"))
    _text(message, Vector2(24,130), 16, Color("#ffe28a"))
    draw_rect(Rect2(enemy_x-18,390,36,40), Color("#a94e52") if boss_active else Color("#d17b43"))
    draw_rect(Rect2(650,25,260,14), Color("#1a1a24"))
    draw_rect(Rect2(650,25,260.0 * float(enemy_hp) / maxf(1.0,float(enemy_max_hp)),14), Color("#d94f59"))
    _text(("BOSS " if boss_active else "ENEMY ") + str(enemy_hp) + "/" + str(enemy_max_hp), Vector2(650,18), 12)
    if mode == "pause":
        _text("PAUSED — PRESS ENTER TO RESUME", Vector2(280,260), 24, Color("#ffffff"))
    if mode == "complete":
        _text("CAMPAIGN COMPLETE", Vector2(340,260), 26, Color("#9cff5c"))

func _text(value: String, at: Vector2, size: int, color: Color = Color.WHITE) -> void:
    draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
