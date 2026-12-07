extends RefCounted
## Folded-paper icons for upgrades and weapons, looked up by content id.
## See assets/icons/upgrades/README.md and assets/icons/weapons/README.md.
## Returns null when an id has no icon, so callers keep their vector fallback.

const UPGRADE_PATH := "res://assets/icons/upgrades/%s.png"
const WEAPON_PATH := "res://assets/icons/weapons/%s.png"
## 64 px copies for HUD tiles, downscaled offline so they stay crisp.
const WEAPON_SMALL_PATH := "res://assets/icons/weapons/small/%s.png"

static var _cache: Dictionary = {}


static func upgrade(content_id: StringName) -> Texture2D:
	return _load(UPGRADE_PATH % content_id)


static func weapon(content_id: StringName) -> Texture2D:
	return _load(WEAPON_PATH % content_id)


static func weapon_small(content_id: StringName) -> Texture2D:
	return _load(WEAPON_SMALL_PATH % content_id)


static func _load(path: String) -> Texture2D:
	if not _cache.has(path):
		_cache[path] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _cache[path]
