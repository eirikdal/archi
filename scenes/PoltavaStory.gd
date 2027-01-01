extends RefCounted

const SHEET := preload("res://art/night/poltava.png")
const LIVERY := [Color("#ffdb71"),Color("#67e3d1"),Color("#fea180"),Color("#e6b5ff")]
const INK := Color("#10152e")
const Village := preload("res://scenes/Village.gd")
const Salvage := preload("res://ui/Salvage.gd")
const Radio := preload("res://scenes/ForestRadio.gd")
const DEPOT := [
	["yard",3,"NADIA","YOU'RE LATE.","one"],
	["yard",3,"PETRO","YOU MOVED THE STOP.","one"],
	["yard",3,"NADIA","IN 1998.","one"],
	["yard",3,"PETRO","I CAN MAKE FOUR TRIPS.","one"],
	["yard",3,"NADIA","WHAT SHALL I DO WITH MINE?","reveal"],
	["yard",3,"RYS","I ONLY SAW ONE BUS.","fleet"],
	["yard",3,"NADIA","TOOK ME AGES TO PARK THEM LIKE THAT.","fleet"],
	["pit",3,"VOICE","THIRTEEN.","boots"],
	["pit",3,"RYS","PASSENGERS?","boots"],
	["pit",3,"VOICE","MILLIMETRES.","boots"],
]
const PIT := ["pit",3,"INSPECTION PIT","","choose"]
const QUESTIONS := [
	[["pit",3,"RYS","WE'RE LOOKING FOR A MECHANIC."],["pit",3,"VOICE","TRY A GARAGE."],
	["pit",3,"RYS","THIS IS A GARAGE."],["pit",3,"VOICE","GOOD START."]],
	[["pit",3,"RYS","SOMETHING'S LEAKING."],["pit",3,"VOICE","WHERE?!","peek"],
	["pit",3,"RYS","BY THE WHEEL.","peek"],["pit",3,"VOICE","THAT'S MY TEA.","peek"]],
	[["pit",3,"RYS","NICE BOOTS."],["pit",3,"VOICE","YOUR LEFT ONE SQUEAKS."],
	["pit",3,"RYS","I FIXED THAT IN KYIV."],["pit",3,"VOICE","THEN IT'S THE OTHER ONE."]],
]
const REPAIR := [
	["pit",3,"TARAS","TARAS. THEY CALL ME YIZHAK.","meet"],
	["pit",3,"RYS","BECAUSE OF THE SPIKES?","meet"],
	["pit",3,"TARAS","THREE WINTERS UNDER A GARAGE.","meet"],
	["pit",3,"TARAS","ONE MINUTE. THIS DOOR STILL CLOSES.","meet"],
	["yard",3,"NADIA","SEAT BELTS.","fleet"],
	["yard",3,"RYS","WE'RE ON THE ROOF.","fleet"],
	["yard",3,"NADIA","I KNOW.","fleet"],
]
const ROUTES := [
	["routes",3,"PETRO","I'LL TAKE THE RIDGE. THAT BEND..."],
	["routes",3,"NADIA","MY STOP'S ON THAT BEND."],
	["routes",3,"OLHA","RIDGE FOUR, CALL IN WHEN YOU GET THERE."],
	["routes",3,"PETRO","GET WHERE...?"],
	["routes",3,"LIDA","MILL HERE. I'LL LISTEN FOR HER."],
	["routes",3,"RYS","TWELVE AND THIRTY-ONE."],
	["routes",3,"SOVA","FORTY-THREE.","check"],
	["routes",3,"RYS","IT WAS THE FIRST TIME, TOO.","check"],
	["salvage",3,"MYKOLA","BEAUTIFUL."],
	["salvage",3,"RYS","IT'S UPSIDE DOWN."],
	["salvage",3,"MYKOLA","EASIER TO WORK ON.","pass"],
]
const EXPRESS := [
	["later",2.6,"","MEANWHILE, AT THE OTHER\nEND OF THE TABLE..."],
	["arrival",3,"VELIKIN","COULD I HAVE THIS HOT?","point"],
	["desk",3,"BLINOV","EXPRESS SERVICE, MR PRESIDENT.","tea"],
	["print",3,"GERASIMKIN","WE FOUND THE BUS."],
	["print",3,"VELIKIN","I COUNT FOUR. WHICH HAD LEFT AND RIGHT?"],
	["staff",3,"BLINOV","THE FIRST.","clarify"],
	["desk",3,"VELIKIN","THEN WHO SENT THE OTHER THREE?","back"],
	["staff",3,"GERASIMKIN","CATERING. HERE'S THE BILL.","inspect"],
	["staff",3,"BLINOV","THOSE ARE THE TEAS.","note"],
]

var choice := 0
var polished := false
var asked: Array[int] = []

func select_tool(scene: Control, direction: int) -> void:
	if direction:
		choice = posmod(choice + direction, 5)
		while choice - 2 in asked:
			choice = posmod(choice + direction, 5)
		return
	var lines: Array
	if choice == 0:
		polished = true
		lines = [["pit",3,"RYS","HE'S POLISHED IT.","shine"], PIT]
	elif choice == 1:
		lines = REPAIR
	else:
		asked.append(choice - 2)
		lines = QUESTIONS[choice - 2] + [PIT]
	choice = 1
	scene.beats = lines
	scene.index = -1
	scene._advance()

static func _label(c: CanvasItem, x: int, y: int, words: String, width: int, color := Color("#ffdd86"), font_size := 12) -> void:
	c.draw_string(Radio.DISPLAY, Vector2(x,y), words, HORIZONTAL_ALIGNMENT_CENTER,width,font_size,color)

static func _coach(c: CanvasItem, x: int, y: int, width: int, id: int) -> void:
	c.draw_texture_rect_region(Village.ART, Rect2(x,y,width,width*0.42),Village.BUS)
	c.draw_rect(Rect2(x+3,y+width*0.22,width-6,maxi(2,width/50)),LIVERY[id])

static func _portrait(c: CanvasItem, taras: bool, x: int, bottom: int) -> void:
	c.draw_rect(Rect2(x-2,bottom-88,132,90),LIVERY[2 if taras else 3])
	c.draw_texture_rect_region(SHEET,Rect2(x,bottom-86,128,86),Rect2(780 if taras else 0,522,750,502))

static func stage(c: Node2D) -> void:
	var shot: String = c.shot
	var action: String = c.action
	c.draw_texture_rect_region(SHEET,Rect2(0,0,384,130),Rect2(0,0,1536,516))
	c.draw_rect(Rect2(0,121,384,47),Color("#484559"))
	c.draw_rect(Rect2(0,124,384,3),Color("#c79564"))
	if shot == "yard":
		for i in 3:
			var spread := 0.0 if action == "one" else 1.0
			if action == "reveal":
				spread = smoothstep(i*0.22,1.9+i*0.22,c.time)
			_coach(c, 296-roundi((2-i)*78*spread), 88-i*3, 86,i+1)
		_portrait(c,false,8,165)
	elif shot == "pit":
		c.draw_rect(Rect2(0,0,384,168),Color("#343448"))
		c.draw_rect(Rect2(27,116,330,36),INK)
		_coach(c,8,-51,370,3)
		for i in 15:
			c.draw_line(Vector2(30+i*22,152),Vector2(40+i*22,143),LIVERY[0],5)
		# Two boots, orange sleeve and a gloved palm.
		for x in [127,152]:
			var reach := 0 if action == "peek" else 10
			c.draw_rect(Rect2(x,92,14,18+reach),Color("#bf512f"))
			c.draw_rect(Rect2(x-4,100+reach,20,15),INK)
			c.draw_rect(Rect2(x-3,103+reach,17,8),Color("#92604a"))
			c.draw_rect(Rect2(x,104+reach,12,2),Color("#f9b277"))
			c.draw_rect(Rect2(x-6,109+reach,20,5),Color("#643f36"))
			c.draw_rect(Rect2(x-6,113+reach,22,3),Color("#17162a"))
		var grip := roundi(4*sin(c.time*10)) if action == "meet" and c.time < 1 else 0
		c.draw_rect(Rect2(186,91,12,27+grip),Color("#e86630"))
		c.draw_rect(Rect2(183,114+grip,21,9),Color("#ffd78f"))
		for finger in 4:
			c.draw_rect(Rect2(193+finger*4,109+grip,3,11),Color("#ffd78f"))
		c.draw_circle(Vector2(191,77),17,INK)
		c.draw_circle(Vector2(191,77),14,Color("#b7c9cf"))
		_label(c,175,83,"13",32,INK,17)
		c.draw_rect(Rect2(93,105,11,10),Color("#ecaa78"))
		c.draw_rect(Rect2(91,104,15,2),Color.WHITE)
		if action in ["meet","peek"]:
			_portrait(c,true,249,159)
		if action == "meet":
			c.draw_rect(Rect2(196,114+grip,55,11),Color("#3e495e"))
			c.draw_rect(Rect2(195,114+grip,21,9),LIVERY[0])
			c.draw_rect(Rect2(212,115+grip,4,9),INK)
	elif shot == "salvage":
		c.draw_set_transform(Vector2(128,104),PI,Vector2(1.55,1.55))
		Salvage.tow_arm(c,Vector2.ZERO)
		c.draw_set_transform(Vector2.ZERO)
		_portrait(c,true,248,162)
		Salvage.farmer(c,false,Vector2(46,49),2)
		c.draw_set_transform(Vector2.ZERO)
		if action == "pass":
			var reach := roundi(72*smoothstep(0,1,c.time))
			c.draw_rect(Rect2(226-reach,86,23+reach,11),Color("#d86a32"))
			_spanner(c,roundi(207-reach),90,13,true)
			c.draw_rect(Rect2(221-reach,81,12,18),Color("#f6b472"))
	else:
		if shot == "print":
			c.draw_rect(Rect2(0,0,384,168),Color("#522f36"))
			c.draw_rect(Rect2(12,8,360,152),Color("#fff0c8"))
			c.draw_texture_rect_region(SHEET,Rect2(18,14,348,140),Rect2(0,0,1536,516))
		for i in 4:
			_coach(c,22+i*85,88+(i%2)*18 + (roundi((i%2*2-1)*12*smoothstep(0,1.4,c.time)) if action=="check" else 0),82,i)
		if shot == "print":
			for i in 2:
				var pose: Texture2D = (c._owl if i==0 else c._lynx).get_frame_texture("breathe_idle",0)
				c.draw_texture_rect(pose,Rect2(Vector2(43+i*32,89)-Vector2(192,304)*0.13,pose.get_size()*0.13),false)
		else:
			c.draw_rect(Rect2(59,15,266,42),INK)
			_label(c,59,32,"MILL   12    /    RIDGE   31",266)
			_label(c,59,49,"43 ABOARD   •   FOUR BUSES",266,Color.WHITE)
			if action == "check":
				c.draw_rect(Rect2(150 if fmod(c.time,1.8)<0.9 else 234,34,18,2),LIVERY[0])
			if c.voice == "NADIA":
				_portrait(c,false,247,158)
			elif c.voice == "RYS":
				c.draw_set_transform(Vector2(90,0),0,Vector2(-1,1))
				c._print_pose(c._lynx,45)
				c.draw_set_transform(Vector2.ZERO)

static func _spanner(c: CanvasItem,x: int,y: int,n: int,bright: bool) -> void:
	var steel := Color("#faffef") if bright else Color("#9eb1c6")
	c.draw_rect(Rect2(x-31,y-7,62,14),steel)
	for d in [-1,1]:
		c.draw_circle(Vector2(x+d*30,y),11,steel)
		c.draw_rect(Rect2(x+d*36-6,y-5,12,10),INK)
	_label(c,x-18,y+5,str(n),36,INK,14)

func overlay(c: Control, action: String) -> void:
	if c.stage.shot in ["yard","pit"]:
		c.draw_rect(Rect2(0,0,1152,53),INK)
		_label(c,0,37,"POLTAVA   /   43 WAITING    •    PETRO   /   12 SEATS",1152,LIVERY[0],30)
	if action == "note":
		c.draw_rect(Rect2(70,340,493,95),Color("#ffebbf"))
		_label(c,70,379,"PLEASE COME HERE",493,INK,30)
		_label(c,70,414,"IN PERSON.",493,INK,30)
	if action not in ["choose","shine"]:
		return
	c.draw_set_transform(Vector2(0,415),0,Vector2(3,3))
	for i in 2:
		var x := 61+i*236
		c.draw_rect(Rect2(x-46,-15,92,33),LIVERY[0] if i==choice else INK)
		c.draw_rect(Rect2(x-44,-13,88,29),INK)
		_spanner(c,x,1,10 if i==0 else 13,polished and i==0)
		if i == 0 and polished:
			c.draw_line(Vector2(74,-11),Vector2(74,-3),Color.WHITE,2)
			c.draw_line(Vector2(70,-7),Vector2(78,-7),Color.WHITE,2)
	c.draw_set_transform(Vector2.ZERO)
	if action == "choose":
		var names := ["PASS 10","PASS 13","MECHANIC?","LEAK?","BOOTS?"]
		for i in names.size():
			var tint := Color("#778294") if i-2 in asked else Color.WHITE
			if i == choice:
				tint = LIVERY[0]
			_label(c,16+i*224,607,("• " if i==choice else "")+names[i],224,tint,29)

static func trolley(c: Node2D) -> void:
	var note: bool = c.action == "note"
	var progress := smoothstep(0,1.6,c.time)
	var x := roundi(lerpf(-37,134,progress) if note else lerpf(410,128,progress))
	c.draw_set_transform(Vector2(x,96))
	c.draw_rect(Rect2(-27,-8,54,10),INK)
	c.draw_rect(Rect2(-26,-7,52,4),LIVERY[3])
	for w in [-18,18]:
		c.draw_circle(Vector2(w,3),5,INK)
		c.draw_circle(Vector2(w,3),2,LIVERY[0])
	if note:
		c.draw_rect(Rect2(-18,-29,36,21),Color("#fff1ce"))
		for i in 3:
			c.draw_rect(Rect2(-14,-24+i*5,28,2),INK)
	else:
		c.draw_circle(Vector2(16,-22),9,INK)
		c.draw_circle(Vector2(16,-22),6,LIVERY[0])
		c.draw_circle(Vector2(9,-18),12,INK)
		c.draw_circle(Vector2(9,-18),10,Color("#ca5b3e"))
		c.draw_rect(Rect2(-3,-29,22,4),INK)
		c.draw_line(Vector2(3,-18),Vector2(-8,-26),Color("#dc7542"),5)
		c.draw_rect(Rect2(-24,-17,14,9),Color("#fff1dd"))
		for i in 3:
			c.draw_rect(Rect2(-20+sin(c.clock*4+i)*2,-23-i*5,3,4),Color("#fff4d6"))
	c.draw_set_transform(Vector2.ZERO)
