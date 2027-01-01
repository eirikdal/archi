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
		"arrival": "KYIV, THE FOLLOWING MORNING",
		"road": [Vector2(24.42, 49.97), Vector2(25.15, 50.08), Vector2(25.73, 50.42),
			Vector2(26.25, 50.62), Vector2(27.61, 50.59), Vector2(28.66, 50.25), Vector2(29.54, 50.41)],
		"call": [
			["OLHA", "АЛЛО, PETRO? OLHA. OUTSIDE KYIV.\nLAST EVACUATION BUS LEFT WITHOUT ME.", 6.2, 0.0],
			["RYS", "YOU RUN THE WARNING STATION.\nYOU TOLD EVERYONE TO LEAVE.", 5.3],
			["OLHA", "ТАК. SOMEBODY HAD TO STAY\nTO SAY IT TWICE.", 4.3, 1.65],
			["PETRO", "OWLBOYS, GET IN. FROM NOW ON,\nWHEREVER THEY CALL, WE GO.", 5.3],
		],
	},
	{
		"city": "POLTAVA", "title": "ROOM FOR ONE MORE", "point": Vector2(34.55, 49.59),
		"scene": "res://scenes/Poltava.tscn",
		"arrival": "POLTAVA, LATE SUMMER",
		"road": [Vector2(31.4, 50.35), Vector2(32.55, 50.2), Vector2(33.6, 49.96)],
		"call": [
			["OLHA", "POLTAVA DEPOT. NADIA SAYS\nTO USE THE SIDE ENTRANCE.", 5.0, 0.0],
			["PETRO", "I KNOW WHERE THE STOP IS.", 3.5],
		],
	},
]
