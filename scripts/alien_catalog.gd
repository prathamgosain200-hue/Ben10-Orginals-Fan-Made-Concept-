extends RefCounted
class_name AlienCatalog

const ROSTER := {
    0: {"name":"Ben","role":"balanced human","cooldown":0.0,"damage":1,"range":118.0,"speed":1.0,"ability":"Omnitrix strike"},
    1: {"name":"Heatblast","role":"ranged fire attacker","cooldown":4.0,"damage":5,"range":330.0,"speed":1.0,"ability":"Fireball"},
    2: {"name":"Four Arms","role":"heavy bruiser","cooldown":5.0,"damage":7,"range":155.0,"speed":0.78,"ability":"Ground slam"},
    3: {"name":"XLR8","role":"speed fighter","cooldown":3.0,"damage":4,"range":270.0,"speed":1.5,"ability":"Velocity dash"},
    4: {"name":"Diamondhead","role":"defensive ranged fighter","cooldown":4.5,"damage":5,"range":300.0,"speed":0.95,"ability":"Crystal shard"},
    5: {"name":"Wildmutt","role":"close-range tracker","cooldown":3.5,"damage":5,"range":170.0,"speed":1.15,"ability":"Savage pounce"},
    6: {"name":"Grey Matter","role":"small tactical specialist","cooldown":6.0,"damage":2,"range":260.0,"speed":1.1,"ability":"Gadget sabotage"},
    7: {"name":"Upgrade","role":"technology specialist","cooldown":6.0,"damage":4,"range":240.0,"speed":1.0,"ability":"Tech overtake"},
    8: {"name":"Stinkfly","role":"aerial ranged attacker","cooldown":4.0,"damage":4,"range":320.0,"speed":1.2,"ability":"Stinger volley"},
    9: {"name":"Ripjaws","role":"close-range aquatic fighter","cooldown":4.0,"damage":6,"range":150.0,"speed":1.0,"ability":"Tidal bite"},
    10: {"name":"Ghostfreak","role":"phase ambusher","cooldown":6.0,"damage":5,"range":190.0,"speed":1.1,"ability":"Phase strike"},
    11: {"name":"Ditto","role":"clone pressure specialist","cooldown":7.0,"damage":6,"range":240.0,"speed":1.0,"ability":"Clone rush"},
    12: {"name":"Way Big","role":"late-game powerhouse","cooldown":9.0,"damage":10,"range":260.0,"speed":0.75,"ability":"Cosmic stomp"}
}

static func get_alien(index: int) -> Dictionary:
    return ROSTER.get(index, ROSTER[0]).duplicate(true)

static func all_ids() -> Array[int]:
    var ids: Array[int] = []
    for key in ROSTER.keys():
        ids.append(int(key))
    ids.sort()
    return ids
