extends RefCounted

const Enc = preload("encounters.gd")
const NOTES = {
	"spool":"A wandering spindle of living thread.",
	"mimic":"A child's toy with a second mouth.",
	"beetle":"Closes in under a shell of bone.",
	"slug":"Slow, relentless and dangerous on contact.",
	"hound":"Weaves from side to side as it hunts.",
	"burrower":"Wait for it to surface before firing.",
	"moth":"Circles at close range. Aim above the floor.",
	"wick":"A living candle that spits solitary embers.",
	"guard":"Armoured and hard to bring down.",
	"lancer":"Keep out of the point of its lance.",
	"ram":"Sidestep its charge after the warning.",
	"sentry":"A rooted turret. Strike while it is exposed.",
	"priest":"Keeps its distance and fires a fan of five.",
	"shears":"Springs forward after a short windup.",
	"marrow":"A tough skeleton with a close-range spread.",
	"choir":"Sings six notes in a deadly fan.",
	"oracle":"Circles and fires in rapid succession.",
	"hexer":"A shrouded caster. Keep moving.",
	"wasp":"A swift flier that stings on contact.",
	"shard":"A splinter of the salt seam.",
	"miner":"Watch its pick at close quarters.",
	"prism":"Strafes and fires three shards at once.",
	"nautilus":"Alternates pairs and volleys of four.",
	"bellman":"A drowned servant of the Last Bell.",
	"drowned":"A revenant dragged up from the belfry.",
	"widow":"Dances around you and fires in threes.",
	"leech":"Rushes in a zigzag at close range.",
	"cinder":"Weaves through the ash and spits pairs.",
	"kiln":"A walking furnace that vents rings of fire.",
	"salamander":"Flanks quickly between single shots.",
	"corona":"Sends ten sparks in a widening ring.",
	"artery":"Rooted in the floor. Fires five at a time.",
	"graft":"Lunges in short, sudden bursts.",
	"suture":"Switches direction between double shots.",
	"puppet":"Marks the floor beneath you. Dodge the triple spread.",
	"crusher":"Locks onto your position before charging.",
	"warden":"Charges through a wide fan of shots.",
	"regent":"Find the gaps in the rings of salt.",
	"toll":"Each toll sends a ring across the room.",
	"harrow":"Charges between dense rings of fire.",
	"heart":"Its pulse quickens at half life.",
	"axon":"Circles at range. Fires three pulses in quick succession.",
	"coil":"Compresses before dashing in a fixed direction.",
	"glia":"Its spinning shell shields it. Shoot when it opens.",
	"drip":"An infusion stand that sways between paired shots.",
	"scanner":"Step off its red line or jump as the light flares.",
	"orderly":"Zigzags into range for a close triple shot.",
	"synapse":"Stores your recent positions. Move before the memories flare.",
	"reflection":"Mirrors your movements and answers your shots after a short delay.",
	"custodian":"Fly above its shockwaves. Bank away when the eye fixes a beam on you."
}

static func title(key):
	return Enc.NAMES[Enc.LORDS.find(key)] if key in Enc.LORDS else key.capitalize()

static func items(game):
	return game.GIFTS_FPS.keys()+game.omens.GLYPHS.keys()
