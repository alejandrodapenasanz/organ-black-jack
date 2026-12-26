class_name RetroSettings
extends RefCounted

# Presentation tuning, never stored in the player's economy/profile. There is
# no full-screen grain or dithering pass; those effects remain absent.
const WORLD_SHRINK: int = 2
const ATLAS_FILTER: BaseMaterial3D.TextureFilter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
const MONITOR_SIZE := Vector2i(384, 224)
const MONITOR_HZ: float = 10.0
const CRT_SCANLINE_ALPHA: float = 0.04
