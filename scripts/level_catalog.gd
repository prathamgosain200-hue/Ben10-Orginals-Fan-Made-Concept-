extends RefCounted
class_name LevelCatalog

const DATA := [
    {"region":"BELLWOOD WILDS","sky":"14243b","far":"203b55","ground":"263b38","accent":"65a86b","landmark":"PINE RIDGE","hazards":["fallen log","thorn patch"],"weather":"mist"},
    {"region":"BELLWOOD CITY","sky":"172c3b","far":"25475a","ground":"303a3d","accent":"5da8a5","landmark":"MAIN STREET","hazards":["road gap","moving van"],"weather":"clear"},
    {"region":"ANIMO INDUSTRIES","sky":"242b3a","far":"3b4a55","ground":"252f36","accent":"d17b43","landmark":"FACTORY STACKS","hazards":["steam vent","electric floor"],"weather":"smoke"},
    {"region":"SEWER NETWORK","sky":"142d35","far":"1c4b4b","ground":"233b38","accent":"59c2a1","landmark":"DRAIN TUNNELS","hazards":["toxic pool","pipe burst"],"weather":"drips"},
    {"region":"DOWNTOWN","sky":"26304a","far":"3c5270","ground":"343c48","accent":"e3b85f","landmark":"BELLWOOD PLAZA","hazards":["falling sign","traffic"],"weather":"night"},
    {"region":"ABANDONED CARNIVAL","sky":"30253d","far":"583c5b","ground":"3c3040","accent":"ed8a52","landmark":"FERRIS WHEEL","hazards":["swinging blade","flame jet"],"weather":"fog"},
    {"region":"OLD CASTLE","sky":"24253c","far":"41415d","ground":"353347","accent":"b99aff","landmark":"CASTLE TOWERS","hazards":["crumbling stone","spike floor"],"weather":"moonlight"},
    {"region":"CASTLE DUNGEON","sky":"1d2741","far":"35415b","ground":"292f42","accent":"9e83dc","landmark":"ARCANE CELLS","hazards":["magic rune","falling cage"],"weather":"embers"},
    {"region":"DESERT HIGHWAY","sky":"45352a","far":"8b6040","ground":"5a4332","accent":"e4bd65","landmark":"RED ROCKS","hazards":["sand pit","wreckage"],"weather":"dust"},
    {"region":"ALIEN CRASH SITE","sky":"172b42","far":"294a66","ground":"273b49","accent":"65c7d9","landmark":"CRASHED SHIP","hazards":["energy leak","falling debris"],"weather":"sparks"},
    {"region":"SECRET LAB","sky":"202b38","far":"334b59","ground":"27323a","accent":"66d6bd","landmark":"CONTAINMENT TANKS","hazards":["laser grid","mutagen spill"],"weather":"sterile"},
    {"region":"NULL VOID","sky":"252044","far":"44366e","ground":"332e4f","accent":"bd8aff","landmark":"FLOATING RUINS","hazards":["void rift","gravity surge"],"weather":"rift"},
    {"region":"FOREVER KNIGHTS","sky":"1b2d3d","far":"314b5e","ground":"293945","accent":"d4b86a","landmark":"FORTRESS WALL","hazards":["turret lane","security beam"],"weather":"rain"},
    {"region":"VILGAX WARSHIP","sky":"182638","far":"2a3d51","ground":"252d3c","accent":"e35b68","landmark":"SHIP CORE","hazards":["plasma conduit","airlock"],"weather":"alarms"},
    {"region":"FINAL SHOWDOWN","sky":"321f32","far":"603448","ground":"392a3c","accent":"ff705f","landmark":"EARTH BATTLEFIELD","hazards":["shockwave","meteor debris"],"weather":"fire"},
    {"region":"FUTURE BELLWOOD","sky":"102e45","far":"1b5872","ground":"1d394c","accent":"47d7e7","landmark":"PLUMBER SKYWAY","hazards":["hover traffic","drone beam"],"weather":"holograms"},
    {"region":"FUTURE BATTLE ZONE","sky":"102b3a","far":"1a5262","ground":"203b48","accent":"7cf4d1","landmark":"FUTURE BELLWOOD CORE","hazards":["gravity pulse","alien artillery"],"weather":"energy storm"}
]

static func get_level(index: int) -> Dictionary:
    return DATA[clampi(index, 0, DATA.size()-1)].duplicate(true)
