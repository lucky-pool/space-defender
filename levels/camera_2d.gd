extends Camera2D

func _ready() -> void:
	add_to_group("camera")

func shake(intensity: float) -> void:
	if not SaveManager.is_shake_enabled:
		return
	var tween = create_tween()
	
	for i in range(5):
		var random_offset = Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		tween.tween_property(self, "offset", random_offset, 0.04)
	
	tween.tween_property(self, "offset", Vector2.ZERO, 0.04)
