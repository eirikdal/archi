extends RefCounted
## Ordered stops. The destination owns its incoming call and road, in longitude/latitude.
const STOPS := [
	{
		"city": "LVIV", "title": "THE LAST BUS", "point": Vector2(24.03, 49.84),
		"scene": "res://scenes/Game.tscn",
	},
	{
		"city": "KYIV", "title": "ONE MORE STOP", "point": Vector2(30.52, 50.45),
		"scene": "res://scenes/Dawn.tscn",
		"road": [Vector2(24.42, 49.97), Vector2(25.15, 50.08), Vector2(25.73, 50.42),
			Vector2(26.25, 50.62), Vector2(27.61, 50.59), Vector2(28.66, 50.25), Vector2(29.54, 50.41)],
		"call": [
			["OLHA", "АЛЛО, PETRO? OLHA. OUTSIDE KYIV.\nLAST EVACUATION BUS LEFT WITHOUT ME.", 4.0, 0.0],
			["RYS", "YOU RUN THE WARNING STATION.\nYOU TOLD EVERYONE TO LEAVE.", 3.2],
			["OLHA", "ТАК. SOMEBODY HAD TO STAY\nTO SAY IT TWICE.", 3.0, 1.65],
			["PETRO", "OWLBOYS, GET IN. FROM NOW ON,\nWHEREVER THEY CALL, WE GO.", 3.6],
		],
	},
]
