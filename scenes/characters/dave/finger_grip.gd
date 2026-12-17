extends SkeletonModifier3D

# Skeleton3D restores the animated pose after evaluating modifiers.
var grip: Node3D
var _wrist: int = -1
var _offset: Quaternion = Quaternion.IDENTITY
var _rotations: Dictionary[int, Quaternion] = {}


func configure(tool: ToolDefinition) -> void:
	_rotations.clear()
	_wrist = -1
	if tool:
		var skeleton: Skeleton3D = get_skeleton()
		if not tool.wrist_offset.is_equal_approx(Quaternion.IDENTITY):
			_wrist = skeleton.find_bone("mixamorig_RightHand")
			_offset = tool.wrist_offset.normalized()
		for suffix: StringName in tool.finger_pose:
			if suffix.is_empty():
				continue
			var index: int = skeleton.find_bone("mixamorig_RightHand" + String(suffix))
			if index >= 0:
				_rotations[index] = tool.finger_pose[suffix].normalized()
	active = _wrist >= 0 or not _rotations.is_empty()


func _process_modification_with_delta(_delta: float) -> void:
	# Camera occlusion may hide Dave for a frame. Only putting the tool
	# away (including a reaction) should release his fingers.
	if not grip.visible:
		return
	var skeleton: Skeleton3D = get_skeleton()
	if _wrist >= 0:
		skeleton.set_bone_pose_rotation(_wrist, skeleton.get_bone_pose_rotation(_wrist) * _offset)
	for index: int in _rotations:
		skeleton.set_bone_pose_rotation(index, _rotations[index])
