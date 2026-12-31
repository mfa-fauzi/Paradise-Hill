extends Node2D

# Paradise Hill clickable map and sub-area vertical slice
var screen := "map"
var day := 1
var period := "Morning"
var money := 1200
var energy := 10
var message := "Choose a place to visit."
var dialogue_open := false
var dialogue_line := 0
var jill_texture: Texture2D
var map_points = {
    "MC House": Rect2(120,250,250,120),
    "Royce Estate": Rect2(820,190,270,125),
    "Café Aurelia": Rect2(420,430,260,120),
    "Paradise Park": Rect2(850,440,260,120)
}

func _ready():
    jill_texture = load("res://jill_portrait.png")
    queue_redraw()

func _process(_delta):
    queue_redraw()

func _input(event):
    if event is InputEventKey and event.pressed:
        if event.keycode == KEY_ESCAPE:
            if dialogue_open: dialogue_open = false
            elif screen != "map": screen = "map"
        if event.keycode == KEY_F5: save_game()
        if event.keycode == KEY_F9: load_game()
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        handle_click(event.position)

func handle_click(pos: Vector2):
    if dialogue_open:
        if Rect2(820,590,360,54).has_point(pos):
            dialogue_line += 1
            if dialogue_line >= 3:
                dialogue_open = false
                message = "Jill seems more comfortable around you. Relationship +1"
            queue_redraw()
        return
    if screen == "map":
        for name in map_points:
            if map_points[name].has_point(pos):
                screen = "house" if name == "Royce Estate" else "area"
                message = "You arrived at " + name + "."
                queue_redraw()
                return
    elif screen == "area":
        if Rect2(470,585,340,55).has_point(pos):
            screen = "map"
        elif Rect2(830,240,330,65).has_point(pos):
            screen = "house"
    elif screen == "house":
        if Rect2(55,585,250,55).has_point(pos):
            screen = "map"
        elif Rect2(820,585,360,54).has_point(pos):
            dialogue_open = true
            dialogue_line = 0

func save_game():
    var f = FileAccess.open("user://paradise_hill_save.json", FileAccess.WRITE)
    f.store_string(JSON.stringify({"day":day,"period":period,"money":money,"energy":energy,"screen":"map"}))
    message = "Game saved."

func load_game():
    if FileAccess.file_exists("user://paradise_hill_save.json"):
        var f = FileAccess.open("user://paradise_hill_save.json", FileAccess.READ)
        var d = JSON.parse_string(f.get_as_text())
        day = d.day; period = d.period; money = d.money; energy = d.energy
        screen = "map"; message = "Game loaded."

func _draw():
    if screen == "map": draw_map()
    elif screen == "area": draw_area()
    else: draw_house()
    draw_hud()
    if dialogue_open: draw_dialogue()

func draw_hud():
    draw_rect(Rect2(0,0,1280,88), Color("#fbfaf7"))
    draw_line(Vector2(0,88),Vector2(1280,88),Color("#31465a"),3)
    draw_string(ThemeDB.fallback_font,Vector2(28,36),"DAY %02d" % day,HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color("#30455b"))
    draw_string(ThemeDB.fallback_font,Vector2(28,68),"%s" % period,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#65778a"))
    draw_string(ThemeDB.fallback_font,Vector2(190,52),"¥ %s" % money,HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("#d39d27"))
    draw_string(ThemeDB.fallback_font,Vector2(370,52),"⚡ %s" % energy,HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("#4ba6d3"))
    button(Rect2(990,20,115,48),"Bag")
    button(Rect2(1110,20,140,48),"Menu")

func draw_map():
    draw_rect(Rect2(0,88,1280,632),Color("#b8d9b0"))
    # city blocks and roads
    for x in range(0,1280,160): draw_rect(Rect2(x,100,3,620),Color("#d4e6c7"))
    for y in range(120,720,115): draw_rect(Rect2(0,y,1280,3),Color("#d4e6c7"))
    draw_rect(Rect2(0,370,1280,52),Color("#e9dfca")); draw_rect(Rect2(590,88,55,632),Color("#e9dfca"))
    draw_string(ThemeDB.fallback_font,Vector2(50,135),"PARADISE HILL",HORIZONTAL_ALIGNMENT_LEFT,-1,34,Color("#2c5a4b"))
    draw_string(ThemeDB.fallback_font,Vector2(50,165),"Select a destination",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#527063"))
    for name in map_points:
        var r: Rect2 = map_points[name]
        draw_rect(r,Color("#ffffff"),true)
        draw_rect(r,Color("#30465b"),false,4)
        draw_rect(Rect2(r.position+Vector2(12,12),Vector2(r.size.x-24,62)),Color("#d9eef3"))
        draw_string(ThemeDB.fallback_font,r.position+Vector2(24,52),name,HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("#30465b"))
        var sub = "Your apartment" if name == "MC House" else ("Jill's home" if name == "Royce Estate" else "Explore location")
        draw_string(ThemeDB.fallback_font,r.position+Vector2(24,96),sub,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#6a7b89"))
    draw_string(ThemeDB.fallback_font,Vector2(50,690),"Click a location  •  F5 Save  •  F9 Load",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#527063"))

func draw_area():
    draw_rect(Rect2(0,88,1280,632),Color("#b9d8e4"))
    draw_rect(Rect2(0,390,1280,330),Color("#88a88c"))
    draw_rect(Rect2(0,470,1280,70),Color("#d7c5a3"))
    draw_circle(Vector2(1070,180),90,Color("#f3d58d"))
    draw_string(ThemeDB.fallback_font,Vector2(50,140),"PARADISE HILL • RESIDENTIAL BLOCK",HORIZONTAL_ALIGNMENT_LEFT,-1,28,Color("#30465b"))
    draw_string(ThemeDB.fallback_font,Vector2(50,175),message,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#527063"))
    # house
    draw_rect(Rect2(820,220,330,230),Color("#f4eee4")); draw_colored_polygon(PackedVector2Array([Vector2(790,220),Vector2(985,120),Vector2(1180,220)]),Color("#b66b62"))
    draw_rect(Rect2(930,330,105,120),Color("#7899ae")); draw_string(ThemeDB.fallback_font,Vector2(870,500),"Royce Estate",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("#30465b"))
    button(Rect2(830,240,330,65),"Enter Royce Estate")
    button(Rect2(470,585,340,55),"Return to City Map")

func draw_house():
    draw_rect(Rect2(0,88,1280,632),Color("#ead7c0"))
    draw_rect(Rect2(0,420,1280,300),Color("#9b6c50"))
    draw_rect(Rect2(70,150,1140,310),Color("#f5f0e7"))
    draw_rect(Rect2(95,175,350,190),Color("#8fb8d0")); draw_rect(Rect2(110,190,320,160),Color("#c8e4e6"))
    draw_rect(Rect2(780,160,300,250),Color("#d9d0c1")); draw_rect(Rect2(810,185,240,190),Color("#b8a68f"))
    draw_string(ThemeDB.fallback_font,Vector2(60,135),"ROYCE ESTATE • LIVING ROOM",HORIZONTAL_ALIGNMENT_LEFT,-1,27,Color("#30465b"))
    # MC avatar
    draw_circle(Vector2(350,340),42,Color("#e7b078")); draw_circle(Vector2(350,320),36,Color("#1d1b22")); draw_rect(Rect2(305,380,90,120),Color("#202938")); draw_string(ThemeDB.fallback_font,Vector2(315,535),"MC",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("#30465b"))
    # Jill portrait
    if jill_texture:
        draw_texture_rect(jill_texture, Rect2(760,112,380,430), false)
    else:
        draw_circle(Vector2(930,330),45,Color("#edc19d"))
    draw_string(ThemeDB.fallback_font,Vector2(910,555),"JILL",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("#30465b"))
    button(Rect2(55,585,250,55),"Return to Map")
    button(Rect2(820,585,360,54),"Talk with Jill")

func draw_dialogue():
    draw_rect(Rect2(45,520,1190,170),Color("#fffdf9")); draw_rect(Rect2(45,520,1190,170),Color("#30465b"),false,4)
    var lines = ["Jill: You made it to Paradise Hill. I was wondering when you would visit.","Jill: It is easier to breathe here when someone treats me like a person.","Jill: Then stay for tea. We have a lot to talk about."]
    draw_string(ThemeDB.fallback_font,Vector2(80,565),lines[dialogue_line],HORIZONTAL_ALIGNMENT_LEFT,1060,22,Color("#30465b"))
    button(Rect2(820,590,360,54),"Continue")

func button(r: Rect2, label: String):
    draw_rect(r,Color("#ffffff")); draw_rect(r,Color("#30465b"),false,3)
    draw_string(ThemeDB.fallback_font,r.position+Vector2(18,r.size.y/2+8),label,HORIZONTAL_ALIGNMENT_CENTER,r.size.x-36,20,Color("#30465b"))
