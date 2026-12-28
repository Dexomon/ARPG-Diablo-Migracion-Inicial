extends RefCounted
## Godot 4.3+ Environment glow, using only controls supported by Compatibility.
## Minimum glow per pixel stays at zero. Only highlights feed the blur.
## Threshold, transition width, intensity, ceiling.
const PROFILES := {
	"base":[0.96,0.68,0.35,2.4],
	"forest":[0.97,0.70,0.33,2.4],
	"ash":[1.02,0.72,0.32,2.4],
	"frost":[1.16,0.76,0.28,2.3],
	"citadel":[0.98,0.66,0.35,2.4],
	"abyss":[0.95,0.72,0.37,2.5]
}

static func configure(env: Environment, biome: String = "base") -> void:
	var recipe: Array = PROFILES.get(biome,PROFILES.base)
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = recipe[0]
	env.glow_hdr_scale = recipe[1]
	env.glow_intensity = recipe[2]
	env.glow_hdr_luminance_cap = recipe[3]
	env.glow_enabled = "--no-bloom" not in OS.get_cmdline_user_args()
