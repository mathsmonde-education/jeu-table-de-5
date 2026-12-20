class_name ThemeMM
## Couleurs, polices et reglages du theme course nocturne de la chaine Maths Monde.

const ROSE := Color("#f72585")
const VIOLET := Color("#7209b7")
const BLEU_FONCE := Color("#3a0ca3")
const BLEU := Color("#4361ee")
const CYAN := Color("#4cc9f0")
const FOND := Color("#0d0d17")
const FOND_CLAIR := Color("#1b1b2c")
const BLANC := Color("#f4fcfe")
const VERT := Color("#2ddb8a")
const ROUGE_VIE := Color("#ff4d6d")
const ORANGE := Color("#ff9e40")
const ORANGE_CLAIR := Color("#ffbe6b")

const ASPHALTE := Color("#191922")
const ASPHALTE_CLAIR := Color("#22222e")
const TROTTOIR := Color("#2b2b38")
const BATIMENT := Color("#13131f")
const BATIMENT_CLAIR := Color("#1d1d2e")
const FENETRE := Color("#ffd166")

const LANE_COLORS := [ROSE, VIOLET, BLEU, CYAN]

const FONT_TITRE: Font = preload("res://assets/fonts/orbitron_800.ttf")
const FONT_UI: Font = preload("res://assets/fonts/chakra_petch_500.ttf")
const FONT_UI_BOLD: Font = preload("res://assets/fonts/chakra_petch_700.ttf")

const YT_URL := "https://www.youtube.com/@mathsmondes"

const VIEW_W := 720.0
const VIEW_H := 1280.0

# Route : voie de circulation au centre, trottoirs et immeubles sur les cotes.
const SIDE_W := 84.0
const ROAD_X := SIDE_W
const ROAD_W := VIEW_W - 2.0 * SIDE_W
const LANE_W := ROAD_W / 4.0

const CAR_Y := 1140.0
const SPAWN_Y := -160.0
const STAGGER_MAX := 1400.0

const DIFFICULTES := {
	"facile": {
		"libelle": "Facile",
		"fall": 3.6,
		"prepare": 1.8,
		"gap": 1.6,
		"scroll": 190.0,
		"lives": 5,
		"couleur": CYAN,
	},
	"normal": {
		"libelle": "Normal",
		"fall": 2.8,
		"prepare": 1.4,
		"gap": 1.2,
		"scroll": 260.0,
		"lives": 3,
		"couleur": BLEU,
	},
	"difficile": {
		"libelle": "Difficile",
		"fall": 2.1,
		"prepare": 1.0,
		"gap": 0.9,
		"scroll": 340.0,
		"lives": 2,
		"couleur": ROSE,
	},
}


static func lane_center_x(lane: int) -> float:
	return ROAD_X + LANE_W * (lane + 0.5)
