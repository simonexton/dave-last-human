extends Resource

## The morning profile inherits the scene's authored sun, fill and fog.
@export var lighting: Environment
@export var azimuth: float = 0.0
@export_range(1, 88) var elevation: float = 32.0
@export var light_colour: Color = Color.WHITE
@export var energy: float = 1.3
@export var angular_size: float = 0.8
@export_range(0, 1) var lamps: float = 0.0

@export_group("Atmosphere")
@export var zenith: Color = Color("488aec")
@export var horizon: Color = Color("ffeae2")
@export var middle: Color = Color("93beff")
@export var disc: Color = Color("fff2d5")
@export_range(0, 1) var moon: float = 0.0
@export var highlight: Color = Color("fff3e5")
@export var shadow: Color = Color("a3b6da")
@export_range(0, 1) var coverage: float = 0.43
@export_range(0, 1) var density: float = 0.97
@export_range(0.25, 3) var cloud_scale: float = 1.0
@export_range(0, 1) var wisps: float = 0.0
