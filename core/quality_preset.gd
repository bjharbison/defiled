extends Resource

@export var render_scale: float = 1.0
@export var shadow_atlas_size: int = 2048
@export var sdfgi: bool = false
@export var volumetric_fog: bool = false
@export var fsr: bool = false

func apply(viewport: Viewport, environment: Environment = null) -> PackedStringArray:
	var unsupported := PackedStringArray()
	var forward := RenderingServer.get_current_rendering_method() == "forward_plus"
	if viewport != null:
		viewport.positional_shadow_atlas_size = shadow_atlas_size
		if forward:
			viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if fsr else Viewport.SCALING_3D_MODE_BILINEAR
			viewport.scaling_3d_scale = render_scale
		else:
			unsupported.append("Forward+ render scaling/FSR unavailable")
	if environment != null:
		environment.sdfgi_enabled = sdfgi and forward
		environment.volumetric_fog_enabled = volumetric_fog and forward
		if not forward:
			unsupported.append("Forward+ environment features unavailable")
	return unsupported
