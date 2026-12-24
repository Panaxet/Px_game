extends SceneTree
var fails=0
func ck(x,n):
 print('PASS ' if x else 'FAIL ',n)
 if not x:fails+=1
func _initialize():call_deferred('run')
func run():
 var g=load('res://zero/scenes/cas_game_v2.tscn').instantiate()
 root.add_child(g)
 await process_frame
 var w=g.world
 ck(w.cells.size()==w.W*w.H and w.get_cell(200,339)=='stone' and w.get_cell(220,314)=='air','mask')
 ck(g.catalog.size()==9,'catalog')
 ck(g.wands[0].draw().size()==1 and g.wands[0].mana==77 and g.wands[0].draw().is_empty(),'deck mana cooldown')
 w.set_cell(200,100,'sand');w.step();ck(w.get_cell(200,101)=='sand','one tick')
 w.set_cell(200,102,'water');w.advance(w.cell_index(200,101));ck(w.get_cell(200,102)=='sand' and w.get_cell(200,101)=='water','sand sinks')
 w.set_cell(170,120,'water');w.set_cell(170,121,'oil');w.advance(w.cell_index(170,120));ck(w.get_cell(170,120)=='oil','oil floats')
 w.set_cell(156,110,'lava');w.set_cell(156,109,'water');w.advance(w.cell_index(156,110));ck(w.get_cell(156,110)=='stone' and w.get_cell(156,109)=='steam','quench')
 w.set_cell(194,110,'fire');w.set_cell(194,109,'ice');w.advance(w.cell_index(194,110));ck(w.get_cell(194,109)=='water','ice melts')
 w.set_cell(503,180,'air');ck(w.cells[w.cell_index(503,180)]==14,'black brick')
 for y in range(140,171):w.set_cell(360,y,'stone')
 for i in 3:
  var fx=g.catalog[i].launch(w,g,Vector2(308,155),Vector2.RIGHT,{})
  fx.state=1;fx.progress=1.0
  if i==0:ck(fx.sweep(Vector2(398,155)) and fx.position.x<360,'bolt vs 1px wall')
  if i==1:
   w.set_cell(319,155,'stone')
   fx.vel=Vector2(180,0);fx._physics_process(.05);ck(fx.vel.y>0,'gravity');fx.impact(Vector2(360,155),'stone');ck(w.cells[w.cell_index(319,155)]!=3 and w.cells.count(8)>0,'blast')
  if i==2:
   fx.impact(Vector2(307,158),'air');ck(w.cells.count(2)>470,'water transfer')
  fx.queue_free()
 for p in [Vector2(220,315),Vector2(949,310),Vector2(692,560),Vector2(1290,650)]:
  g.warp(p);ck(not g.player._is_blocked(p.x,p.y),str(p))
 g.ui.inventory_toggle();g.ui.inventory_toggle()
 g.warp(Vector2(220,315))
 for i in 75:await physics_frame
 ck(g.player.grounded,'landing')
 w.set_cell(170,177,'sand')
 for j in 6:w.step()
 ck(w.get_cell(170,189)=='sand','accelerated fall')
 for y in range(165,170):w.set_cell(90,y,'water')
 var amount=w.cells.count(2)
 for j in 12:w.step()
 ck(w.cells.count(2)==amount,'conservation')
 g.equip(1)
 var fire=g.catalog[1].launch(w,g,g.muzzle.global_position,Vector2.RIGHT,{})
 g.warp(Vector2(210,200));await process_frame
 g.player.set_physics_process(false)
 fire=g.catalog[1].launch(w,g,g.muzzle.global_position,Vector2.RIGHT,{})
 var down=InputEventMouseButton.new();down.button_index=1;down.pressed=true;Input.parse_input_event(down);Input.flush_buffered_events()
 fire.set_physics_process(false);fire._physics_process(.42);ck(fire.state==0,'fire charge')
 fire._physics_process(.47);ck(fire.state==0,'full hold');down=down.duplicate();down.pressed=false;Input.parse_input_event(down);Input.flush_buffered_events();fire._physics_process(.02);ck(fire.state==1,'fire launch');fire.queue_free()
 g.equip(2)
 var e=InputEventMouseButton.new();e.pressed=true;e.button_index=1;e.position=Vector2(980,324);Input.parse_input_event(e);Input.flush_buffered_events()
 var aqua=g.catalog[2].launch(w,g,g.muzzle.global_position,Vector2.RIGHT,{})
 aqua.set_physics_process(false);aqua._physics_process(.45);ck(aqua.state==0,'hold water')
 e=e.duplicate();e.pressed=false;Input.parse_input_event(e);Input.flush_buffered_events();aqua._physics_process(.015);ck(aqua.state==1,'release water')
 ck(g.wands[3].definition.id==&'rock','rock slot')
 ck(get_nodes_in_group('buttons').size()==6,'two spider groups')
 for statue in [g.dummy,g.serpent]:
  var found=false
  var corner=Vector2i(statue.position+statue.hitbox.position)
  for y in int(statue.hitbox.size.y):
   for x in int(statue.hitbox.size.x):
    if statue.mask.get_bit(x,y) and g.player._is_blocked(corner.x+x,corner.y+y):found=true;break
   if found:break
  ck(found,statue.name)
 for x in range(1600,1671):
  w.set_cell(x,160,'stone')
  for y in range(117,160):
   if x==1600 or x==1670 or (x==1635 and y<156):w.set_cell(x,y,'stone')
   elif x<1635 and y>=138:w.set_cell(x,y,'water')
 var original=w.cells.count(2)
 for j in 280:w.step()
 var l=0;var rr=0
 for x in range(1601,1670):
  for y in range(117,160):
   if w.get_cell(x,y)=='water':
    if x<1635:l+=1
    elif x>1635:rr+=1
 print('left/right ',l,' ',rr)
 ck(abs(l-rr)<=34 and rr>300,'U tube')
 ck(original==w.cells.count(2),'U mass')
 for x in range(1900,1910):
  for y in range(100,110):w.set_cell(x,y,'stone')
 w.set_cell(1904,109,'air')
 for j in 15:w.step()
 ck(w.get_cell(1900,110)=='air' and w.get_cell(1900,100)=='air' and w.get_cell(1900,160)=='stone','detachment')
 g.equip(3)
 var node=g.catalog[3].launch(w,g,Vector2(1800,140),Vector2.RIGHT,{})
 g.player.position=Vector2(1800,140)
 for k in 4:
  var x=1820+40*k
  var m=['water','sand','grass','gunpowder'][k]
  w.set_cell(x,140,m);node.collect_at(Vector2i(x,140),.1)
  ck(node.cargo.size()==k+1 and w.get_cell(x,140)=='air','drag '+m)
 node.position=Vector2(1770,155);node.impact(node.position,'air');ck(node.cargo.is_empty(),'delivery')
 var cap=g.catalog[3].launch(w,g,Vector2(2010,135),Vector2.RIGHT,{})
 for x in range(1990,2030):
  for y in range(115,155):w.set_cell(x,y,"water")
 for n in 80:cap.collect_at(Vector2i(2010,135),.08)
 ck(cap.cargo.size()==240,"cargo cap")
 cap.unload(true);ck(cap.cargo.is_empty() and w.get_cell(2010,135)=="water","cancel restores")
 cap.queue_free()
 node.queue_free()
 ck(g.sky.material==null,'static sky')
 ck(g.ui.root.find_child('GlobalLight',true,false)!=null,'visible global-light button')
 g.veil.toggle_global_light();ck(g.veil.global_light,'global light on');g.veil.toggle_global_light();ck(not g.veil.global_light,'global light off')
 g.player.set_physics_process(false);g.player.position=Vector2(w.MIN_X+80,100);g.player._physics_process(.016);ck(g.player.velocity.x>0,'fog pushback');g.player.set_physics_process(true)
 ck(w.get_cell(1030,165)=='air' and w.get_cell(1030,343)=='air','axis')
 g.player.position=Vector2(1800,145)
 var before:int=g.veil.ray_updates
 g.veil._process(.1)
 ck(g.veil.ray_updates==before,'no surface shadow rays')
 g.player.position=Vector2(1290,650)
 g.veil._process(.1)
 ck(g.veil.ray_updates==before+1,'cave shadow rays')
 g.ui.inventory_toggle()
 g.items[0]="Шов"
 g.ui.move_rune({"rune":"Шов","source_wand":-1,"source_index":0},0,0)
 ck(g.items[0]=="" and g.wands[0].runes[0]=="Шов",'rune to wand')
 g.ui.move_rune({"rune":"Шов","source_wand":0,"source_index":0},0,-1)
 ck(g.items[0]=="Шов" and g.wands[0].runes[0]=="",'rune back to backpack')
 g.ui.inventory_toggle()
 for y in range(97,122):w.set_cell(151,y,'brick')
 node=g.catalog[3].launch(w,g,Vector2(145,110),Vector2.RIGHT,{})
 node.charge_position=Vector2(145,110)
 node.move_charge(Vector2(164,110),.1)
 ck(node.charge_position.x<151 and not node.reachable_deposit(Vector2(145,110),Vector2(164,110)),'charged sphere and deposit blocked by wall')
 node.position=Vector2(127,110)
 node.cargo.append([Vector2i(127,110),15,0.,10])
 node.unload(false)
 ck(w.get_cell(127,110)=='loose_soil','rock spell deposits loose soil')
 node.queue_free()
 ck(w.W==4480 and w.MIN_X==-1120 and w.MAX_X==3360,'double surface width')
 for x in [-500,2800]:
  w.set_cell(x,140,'sand');w.advance(w.cell_index(x,140));w.flush()
  ck(w.get_cell(x,140)=='air' and w.get_cell(x,141)=='sand','material simulation on extension '+str(x))
 for seam in [0,2240]:
  var walkable:=true
  for x in range(seam-10,seam+11):
   var found:=false
   for y in range(283,393):
    if not g.player._is_blocked(x,y) and g.player._is_blocked(x,y+1):found=true;break
   walkable=walkable and found
  ck(walkable,'walkable seam '+str(seam))
 var rooted:=true
 for tree in g.get_node('Landscape').trees:
  rooted=rooted and w.get_cell(int(tree.position.x),int(tree.position.y)-1)=='stone' and w.get_cell(int(tree.position.x),int(tree.position.y)-5)=='air'
 ck(rooted and g.get_node('Landscape').trees.size()==20,'twenty trees rooted in collision surface')
 var fog_far:float
 for x in [w.MIN_X+130,w.MIN_X+55,w.MAX_X-55]:
  g.warp(Vector2(x,110));g.player._physics_process(.016)
  if x==w.MIN_X+130:fog_far=g.player.velocity.x
  elif x<0:ck(g.player.velocity.x>fog_far+100,'deeper fog increases pushback')
  else:ck(g.player.velocity.x< -100,'east fog pushes inward')
 var vision=preload('res://zero/scenery/tower_vision.gd').new()
 vision.update(Vector2(444,230),1.0)
 var outside:float=vision.current.x
 vision.update(Vector2(472,310),1.0)
 ck(vision.current.x>outside+.4 and vision.visited.x==0.,'entrance reveals hall from outside')
 vision.update(Vector2(1030,302),1.0)
 ck(vision.current.z>.2 and vision.visited.x>.8,'open shaft visible from inside hall')
 vision.update(Vector2(340,320),2.0)
 ck(vision.current.x>.85 and vision.visited.y==0.,'visited hall stays visible while untouched gallery remains hidden')
 g.equip(0)
 for idx in range(4,9):
  var light_card=g.catalog[idx]
  var staff=g.slot.item
  staff.deck[0]=light_card;staff.cursor=0;staff.wait=0.;staff.mana=60.
  var fired=g.slot.fire(w,g,g.muzzle,g.muzzle.global_position+Vector2.RIGHT*90)
  ck(fired==1 and staff.mana==50. and g.veil.light_left==60. and g.veil.orb_color==light_card.tint and light_card.icon!=null,str(light_card.id))
  g.veil.update_orb(10.)
 g.equip(1);g.warp(Vector2(1290,650));g.veil.update_orb(49.9)
 ck(g.veil.orb_pos.distance_to(g.player.position)<34 and g.veil.orb_sprite.visible,'light follows after switching')
 g.veil.update_orb(.11)
 ck(g.veil.light_left==0. and not g.veil.orb_sprite.visible,'light expires')
 for statue in [g.dummy,g.serpent]:
  var supported:=true
  for x in range(-int(statue.hitbox.size.x/2)+5,int(statue.hitbox.size.x/2)-5):
   supported=supported and w.get_cell(int(statue.position.x)+x,332)=='stone'
  ck(supported,'base '+str(statue.name))
 print('failures ',fails)
 for fx in get_nodes_in_group("zero_fx"):fx.queue_free()
 await create_timer(.35).timeout
 g.queue_free()
 await process_frame
 await process_frame
 quit(fails)
