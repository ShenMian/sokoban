extends WorldEnvironment


func _ready() -> void:
	# Compatibility adds sunlight and ambient light in sRGB space.
	if RenderingServer.get_current_rendering_method() == &"gl_compatibility":
		$Sun.light_energy = 0.26
