extends Label

var _fade: Tween


func show_name(tool: ToolDefinition) -> void:
	if _fade:
		_fade.kill()
	_fade = create_tween()
	if tool:
		text = tool.display_name
		modulate.a = 0.0
		_fade.tween_property(self, "modulate:a", 1.0, 0.18)
		_fade.tween_interval(1.65)
	_fade.tween_property(self, "modulate:a", 0.0, 0.25)
