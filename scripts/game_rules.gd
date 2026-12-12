extends RefCounted
## All tunable game rules live here. Edit numbers freely without touching gameplay code.

const START_METER := 50.0
const WIN_METER := 100.0
const ROUND_START_METER := 40.0
const BASE_DECAY := 0.7          # meter points lost per second in round 1
const DECAY_PER_ROUND := 0.2     # extra decay per later round
const MOOD_TIME := 8.0           # seconds before her mood changes
const ARM_TIME := 5.0            # seconds the SLAP button stays armed

const MIN_SLAP_SPEED := 450.0    # px/s needed to count as a slap
const MAX_SLAP_SPEED := 3200.0   # px/s that gives full power
const HIT_Z := -0.5              # hand depth (camera space) where a slap lands
const SLAP_LIGHT_MAX := 0.35
const SLAP_MEDIUM_MAX := 0.70

const MOODS := ["romantic", "playful", "teasing"]
const MOOD_NAME := {"romantic": "Romantic", "playful": "Playful", "teasing": "Teasing"}
const MOOD_HINT := {
    "romantic": "she wants a KISS",
    "playful": "she wants a LIGHT slap",
    "teasing": "kiss or light slap",
}

const KISS_DELTA := {"romantic": 16.0, "playful": -6.0, "teasing": 8.0}
const SLAP_DELTA := {
    "romantic": {"light": -8.0, "medium": -16.0, "hard": -26.0},
    "playful": {"light": 14.0, "medium": 4.0, "hard": -16.0},
    "teasing": {"light": 9.0, "medium": -5.0, "hard": -22.0},
}

const LINES := {
    "mood_romantic": ["Say something sweet...", "I'm in a cuddly mood~"],
    "mood_playful": ["Come on, tease me!", "Make me laugh!"],
    "mood_teasing": ["Hmm, surprise me?", "Let's see what you do..."],
    "kiss_good": ["Mwah! Again~", "Aww, you're sweet!"],
    "kiss_bad": ["Not now, silly!", "Hmph! Too serious!"],
    "slap_light": ["Hehe, a love tap!", "Ooh, cheeky!"],
    "slap_medium": ["Hey! That stings!", "Rude! Pillow time!"],
    "slap_hard": ["WAAAH! Too much!", "Boo-hoo! Overreacting!"],
}

func decay(round_no: int) -> float:
    return BASE_DECAY + DECAY_PER_ROUND * float(round_no - 1)

func slap_class(power: float) -> String:
    if power < SLAP_LIGHT_MAX:
        return "light"
    if power < SLAP_MEDIUM_MAX:
        return "medium"
    return "hard"

func slap_delta(mood: String, kind: String) -> float:
    return SLAP_DELTA[mood][kind]

func kiss_delta(mood: String) -> float:
    return KISS_DELTA[mood]

func line(key: String) -> String:
    var arr: Array = LINES[key]
    return arr[randi() % arr.size()]

func random_mood(current: String) -> String:
    var m: String = MOODS[randi() % MOODS.size()]
    while m == current:
        m = MOODS[randi() % MOODS.size()]
    return m

func mood_text(mood: String, round_no: int) -> String:
    if round_no <= 2:
        return "Mood: %s - %s" % [MOOD_NAME[mood], MOOD_HINT[mood]]
    return "Read her mood!"
