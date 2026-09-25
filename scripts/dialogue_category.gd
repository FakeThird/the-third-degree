## Static constant holder — never instanced. Central list of dialogue "moments"
## so category names aren't scattered as magic strings across the codebase.
class_name DialogueCategory
extends RefCounted

const ENTRANCE := "entrance"
const FIRST_TALK := "first_talk"
const CONSECUTIVE_TALK := "consecutive_talk"
const THREATENED := "threatened"
const COERCED := "coerced"
const GUARD_MAXED := "guard_maxed"       # Guard hits 0 — hostile/shutdown extreme
const RAPPORT_MAXED := "rapport_maxed"   # Guard hits 100 — fully complacent extreme
const CONFESSION := "confession"
const EJECTED := "ejected"
const NATURE_REVEALED := "nature_revealed"
