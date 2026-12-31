extends Node3D
var cam=Camera3D.new()
var sun=DirectionalLight3D.new()
var env=Environment.new()
var city=Node3D.new()
var blocks={}
var moving=[]
var t=0.0
var night=false
var phase=-1
var s={"angle":42,"zoom":34,"time":0,"fps":24,"xp":0,"focus":false,"theme":0,"auto":true}
var wall=OS.get_cmdline_user_args().has("wall")
var child=-1
var helper=-1
var info=Label.new()
var msg=Label.new()
var tick=0.0
var elapsed=0.0
var boxmesh=BoxMesh.new()
var mats={}
var folder=OS.get_executable_path().get_base_dir()
var parked=false
var names=["Kıyıkent","Sakura","Kuzey"]
func save():
 var f=FileAccess.open("user://city.json",FileAccess.WRITE)
 if f:f.store_string(JSON.stringify(s))
func load_state():
 if FileAccess.file_exists("user://city.json"):
  var data=JSON.parse_string(FileAccess.get_file_as_string("user://city.json"))
  if data is Dictionary:s.merge(data,true)
func material(col):
 if not mats.has(col):
  var m=StandardMaterial3D.new()
  m.albedo_color=Color(col)
  if col in ["ffda81","fff6c8","ff776d","73fff3"]:
   m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mats[col]=m
 return mats[col]
func block(x,y,z,w,h,d,col,parent=null):
 var tr=Transform3D(Basis().scaled(Vector3(w,h,d)),Vector3(x,y+h/2.0,z))
 if parent:
  var m=MeshInstance3D.new()
  m.mesh=boxmesh
  m.material_override=material(col)
  parent.add_child(m)
  m.transform=tr
 else:
  if not blocks.has(col):blocks[col]=[]
  blocks[col].append(tr)
func plant(x,z):
 block(x,0,z,.12,.7,.12,"755254")
 var leaf=["44ae88","ff96b0","76acbf"][int(s.theme)]
 block(x,.46,z,.61,.65,.61,leaf)
 block(x,1.11,z,.38,.26,.38,["99d580","ffcbd6","e3f6ff"][int(s.theme)])
func build():
 for node in city.get_children():node.free()
 blocks.clear()
 var snow=s.theme==2
 block(0,-.88,0,110,.1,110,"143456" if night else "50b0c6")
 for j in 95:
  var x=(j*71%43)-21
  var z=(j*29%47)-23
  block(x,-.775,z,.58,.02,.065,"477aa3" if night else "99e0de")
 block(0,-.77,0,22,.65,22,"bf9075")
 block(0,-.12,0,22,.1,22,"384762")
 for k in [-8,-4,0,4,8]:
  for j in 22:
   block(k,-.019,j-10.5,.045,.01,.45,"ebdcad")
   block(j-10.5,-.019,k,.45,.01,.045,"ebdcad")
 for i in 36:
  var x=(i%6)*4-10
  var z=floori(i/6.0)*4-10
  var seed_id=(i*17)%36
  var floors=mini(9,1+seed_id%3+int((int(s.xp/3)+35-seed_id)/36.0))
  if abs(x)+abs(z)<6:floors+=3
  var park=i%7==0 and s.xp<108
  block(x,-.06,z,2.94,.13,2.94,"e2eeff" if snow else ("8cca88" if park else "d7c9af"))
  plant(x+1.07,z-1)
  plant(x-1.06,z+1.08)
  if park:
   plant(x-.55,z-.65)
   block(x+.38,.08,z+.38,1.15,.06,1.15,"59cfdb")
   continue
  var h=floors*.63
  var col=["fb9277","f5c571","b1a0ec","75b7dd","f7e5ca"][seed_id%5]
  block(x,.07,z,1.83,h,1.83,col)
  block(x,h+.07,z,2,.15,2,"f8ffff" if snow else "f5edda")
  block(x-.26,h+.22,z,.72,.22,.56,"8297b1")
  for j in floors:
   for a in [-1,1]:
    var light="ffda81" if night and (j+i+a)%3 else "314365"
    for b in [-.53,0,.53]:
     block(x+a*.92,.25+j*.63,z+b,.03,.31,.32,light)
     block(x+b,.25+j*.63,z+a*.92,.32,.31,.03,light)
  if floors>=5:
   block(x,h+.25,z,.06,.85,.06,"586078")
   block(x,h+1.1,z,.13,.13,.13,"ff776d")
 for i in range(-9,10,3):
  block(i,-.77,11.5,.3,.78,.3,"795043")
  block(i,-.03,11.5,2.99,.1,.84,"cf9664")
  block(i,.07,11.82,.1,.6,.1,"62546a")
  block(i,.67,11.82,.19,.19,.19,"fff6c8")
 for col in blocks:
  var inst=MultiMeshInstance3D.new()
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=boxmesh
  mm.instance_count=blocks[col].size()
  for j in mm.instance_count:mm.set_instance_transform(j,blocks[col][j])
  inst.multimesh=mm
  inst.material_override=material(col)
  city.add_child(inst)
func traffic():
 for i in 68:
  var p=Node3D.new()
  add_child(p)
  moving.append(p)
  var col=["e36967","ffe597","92cdef","aa89ce","61d6ac","fff1db"][i%6]
  if i<28:
   block(0,0,0,.37,.2,.76,col,p)
   block(0,.2,0,.33,.15,.42,"344469",p)
   block(0,.1,.38,.26,.055,.02,"fff6c8",p)
  elif i<64:
   block(0,0,0,.13,.26,.14,col,p)
   block(0,.26,0,.15,.14,.15,"ffcca3",p)
  else:
   block(0,0,0,.83,.23,1.9,col,p)
   block(0,.23,0,.63,.32,.9,"ffffff",p)
   block(0,.55,0,.07,.5,.07,"344469",p)
func update_scene():
 var n=s.time==2 or (s.time==0 and (Time.get_time_dict_from_system().hour>=19 or Time.get_time_dict_from_system().hour<7))
 var key=int(s.theme)*100000+int(s.xp/3)
 if phase!=key or night!=n:
  phase=key
  night=n
  sun.light_energy=.22 if night else 1.2
  env.ambient_light_color=Color("7d90de" if night else "fff1e6")
  env.ambient_light_energy=.54 if night else .72
  build()
 var a=deg_to_rad(s.angle)
 cam.position=Vector3(sin(a)*38,33,cos(a)*38)
 cam.look_at(Vector3(0,1,0))
 cam.size=s.zoom
 Engine.max_fps=5 if parked else int(s.fps)
func _ready():
 load_state()
 add_child(city)
 add_child(cam)
 cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 cam.environment=env
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("1a3853")
 add_child(sun)
 sun.rotation_degrees=Vector3(-49,-28,0)
 sun.shadow_enabled=true
 traffic()
 update_scene()
 if not wall:panel()
func _process(dt):
 tick+=dt
 if tick>=1:
  if wall:
   load_state()
   parked=s.auto and FileAccess.file_exists("user://pause")
   RenderingServer.render_loop_enabled=not parked
  else:
   parked=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_MINIMIZED or (s.auto and child>0 and FileAccess.file_exists("user://pause"))
   RenderingServer.render_loop_enabled=not parked
   if s.focus:
    elapsed+=tick
    if elapsed>=60:
     elapsed-=60
     s.xp+=1
     save()
   info.text="%s   /   %d dk   /   %02d sn"%[names[int(s.theme)],s.xp,elapsed]
   if child>0 and not OS.is_process_running(helper):
    stop()
    msg.text="Masaüstü desteklenmiyor."
  tick=0
  update_scene()
 if parked:return
 t+=dt
 for i in moving.size():
  var p=moving[i]
  var side=1 if i%2 else -1
  var x=(i%5-2)*4+side*(.24 if i<28 else .61)
  var z=fposmod(t*(1.55 if i<28 else .51)+i*3.75,21.8)-10.9
  if i<64:
   p.position=Vector3(x,.1,z*side) if i%4<2 else Vector3(z*side,.1,x)
   p.rotation.y=(0 if i%4<2 else PI/2)+(PI if side<0 else 0)
  else:
   p.position=Vector3(13+i%4,-.71+.06*sin(t*2+i),z*side)
func stop():
 if child>0 and OS.is_process_running(child):OS.kill(child)
 child=-1
 msg.text="Önizleme"
func launch():
 if child>0:
  stop()
  return
 save()
 child=OS.create_process(OS.get_executable_path(),["--position","0,0","--borderless","--","wall"])
 if child<=0:return
 helper=OS.create_process(folder+"/Desktop.exe",[str(child),str(OS.get_process_id()),OS.get_user_data_dir()])
 if helper<=0:
  stop()
  return
 msg.text="Masaüstü açık"
func refresh():
 save()
 update_scene()
func panel():
 var layer=CanvasLayer.new()
 add_child(layer)
 var pane=PanelContainer.new()
 layer.add_child(pane)
 pane.position=Vector2(24,24)
 var style=StyleBoxFlat.new()
 style.bg_color=Color("10192bea")
 style.set_corner_radius_all(22)
 style.set_content_margin_all(18)
 pane.add_theme_stylebox_override("panel",style)
 var list=VBoxContainer.new()
 pane.add_child(list)
 list.add_theme_constant_override("separation",9)
 var title=Label.new()
 title.text="Civora"
 title.add_theme_font_size_override("font_size",32)
 list.add_child(title)
 info.modulate=Color("96efd1")
 list.add_child(info)
 for k in ["theme","time","fps"]:
  var opts=OptionButton.new()
  list.add_child(opts)
  var values={"theme":names,"time":["Yerel saat","Gündüz","Gece"],"fps":["5 FPS","15 FPS","24 FPS","30 FPS","60 FPS"]}[k]
  for a in values:opts.add_item(a)
  opts.select([5,15,24,30,60].find(int(s.fps)) if k=="fps" else int(s[k]))
  opts.item_selected.connect(func(i):
   s[k]=[5,15,24,30,60][i] if k=="fps" else i
   refresh())
 for k in ["focus","auto"]:
  var ch=CheckButton.new()
  list.add_child(ch)
  ch.text="Odaklan" if k=="focus" else "Tam ekranda dur"
  ch.button_pressed=s[k]
  ch.toggled.connect(func(v):
   s[k]=v
   refresh())
 for title_text in ["Masaüstünü aç / kapat","PNG kaydet","Paneli gizle · H"]:
  var btn=Button.new()
  btn.text=title_text
  btn.custom_minimum_size.y=38
  list.add_child(btn)
  btn.pressed.connect(func():
   match title_text:
    "Masaüstünü aç / kapat":launch()
    "Paneli gizle · H":layer.visible=false
    _:
     layer.visible=false
     await RenderingServer.frame_post_draw
     var path=OS.get_system_dir(OS.SYSTEM_DIR_PICTURES).path_join("Civora-%d.png"%int(Time.get_unix_time_from_system()))
     var err=get_viewport().get_texture().get_image().save_png(path)
     layer.visible=true
     msg.text="Resimlere kaydedildi" if err==OK else "Kayıt başarısız"
  )
 msg.text="Sürükle · Tekerlekle yaklaş"
 list.add_child(msg)
 layer.name="Panel"
func _unhandled_input(e):
 if wall:return
 if e is InputEventKey and e.pressed and e.keycode==KEY_H:$Panel.visible=not $Panel.visible
 if e is InputEventMouseMotion and e.button_mask&1:
  s.angle+=e.relative.x*.3
  update_scene()
 if e is InputEventMouseButton:
  if e.button_index==4:s.zoom=maxf(12,s.zoom-1)
  if e.button_index==5:s.zoom=minf(45,s.zoom+1)
  refresh()
func _exit_tree():
 if not wall:
  save()
  stop()
