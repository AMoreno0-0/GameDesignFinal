extends Node
# Day/night lighting for an outdoor scene. exterior_nav.gd adds this to the
# scene; it finds the scene's "Sun" light and WorldEnvironment and fades them
# between their daytime look (as set up in the editor) and a dark blue night,
# following TickManager.daylight().

const NIGHT_SUN_ENERGY := 0.08        # fraction of the daytime sun left at night (moonlight)
const NIGHT_SUN_COLOR := Color(0.55, 0.65, 1.0)
const NIGHT_SKY_COLOR := Color(0.03, 0.05, 0.12)
const NIGHT_AMBIENT := 0.25           # fraction of the daytime ambient light left at night

var _sun: DirectionalLight3D
var _env: Environment
var _day_sun_energy := 1.0
var _day_sun_color := Color.WHITE
var _day_sky_color := Color.WHITE
var _day_ambient := 1.0

func _ready() -> void:
	var scene := get_parent()
	_sun = scene.find_child("Sun", true, false) as DirectionalLight3D
	if _sun:
		_day_sun_energy = _sun.light_energy
		_day_sun_color = _sun.light_color
	var world := scene.find_child("WorldEnvironment", true, false) as WorldEnvironment
	if world and world.environment:
		# Copy it: the scene file's Environment is shared between visits, and
		# changing the original would carry the darkness into the next visit.
		_env = world.environment.duplicate()
		world.environment = _env
		_day_sky_color = _env.background_color
		_day_ambient = _env.ambient_light_energy
	_update()

func _process(_delta: float) -> void:
	_update()

func _update() -> void:
	var light := TickManager.daylight()
	if _sun:
		_sun.light_energy = lerpf(_day_sun_energy * NIGHT_SUN_ENERGY, _day_sun_energy, light)
		_sun.light_color = NIGHT_SUN_COLOR.lerp(_day_sun_color, light)
	if _env:
		_env.background_color = NIGHT_SKY_COLOR.lerp(_day_sky_color, light)
		_env.ambient_light_energy = lerpf(_day_ambient * NIGHT_AMBIENT, _day_ambient, light)
