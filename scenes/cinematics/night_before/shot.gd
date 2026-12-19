extends Marker3D

## Camera and timing in seconds. Local space is selected per cut.
@export_range(0.1, 30, 0.1) var seconds: float = 4.0
@export_enum("World", "Van", "Reception", "Cab", "Shelf", "Chair", "Sign") var space: int
@export var aim: Vector3
@export var drift: Vector3
@export var track_van: float
@export var lens: float = 42
@export var line: String
@export var line_in: float
@export var line_out: float
@export var cue: StringName
@export var cue_at: float
@export var lane_start: float = -1
@export var lane_end: float
@export var brake: bool
@export_enum("Morning", "Afternoon", "Sunset", "Night") var light: int = 1
@export var fade_in: float
@export var fade_out: float
