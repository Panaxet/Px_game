extends Node2D
var g
var mode=1
var elapsed:=1.0
var wake:=Vector2.ZERO
var ray_updates:=0
var global_light:=false
var tower := preload("res://zero/scenery/tower_vision.gd").new()
const RAYS:=128
var tex
var line=Image.create(RAYS,1,false,Image.FORMAT_R8)
var line_updates:=0
var mat=ShaderMaterial.new()
func _ready():
 mat.shader=preload('res://zero/shade.gdshader')
 line.fill(Color.WHITE)
 tex=ImageTexture.create_from_image(line)
 mat.set_shader_parameter('rays',tex)
 mat.set_shader_parameter("tower_mask", ImageTexture.create_from_image(load("res://zero/scenery/surface/tower_mask.res")))
 material=mat
func _process(dt):
 update_orb(dt)
 elapsed+=dt
 var p=g.player.position-Vector2(0,6)
 var src=g.muzzle.global_position if mode==2 and g.slot.item else p
 if g.world.get_cell(int(src.x),int(src.y))=='stone':src=p
 mat.set_shader_parameter('src',src)
 mat.set_shader_parameter('mode',mode)
 mat.set_shader_parameter('aim',src.direction_to(get_global_mouse_position()))
 tower.update(p, dt)
 mat.set_shader_parameter("tower_reveal", tower.current)
 mat.set_shader_parameter("tower_memory", tower.visited * 0.91)
 wake=wake.lerp(g.player.velocity.limit_length(90),minf(dt*5.,1.))
 mat.set_shader_parameter("wake",wake)
 mat.set_shader_parameter("hero",p)
 mat.set_shader_parameter("global_light",global_light)
 if not global_light and mode!=0 and p.x>900 and p.x<2240 and p.y>425 and elapsed>=0.10:
  elapsed=0
  ray_updates+=1
  line_updates+=1
  var grid:PackedByteArray=g.world.cells
  for j in RAYS:
   var v=Vector2.from_angle((j+.5)*TAU/float(RAYS))
   var q:Vector2=src
   var length_ray=240 if mode==2 else 146
   for i in length_ray:
    q+=v
    if q.x<g.world.MIN_X+1 or q.x>=g.world.MAX_X-1 or q.y<1 or q.y>=g.world.H-1 or grid[g.world.cell_index(int(q.x),int(q.y))] in [1,3,4,11,14,15,16,17]:length_ray=i+1;break
   line.set_pixel(j,0,Color(length_ray/255.,0,0))
  tex.update(line)
func toggle_global_light()->void:
 global_light=not global_light
 if global_light or mode==0:
  line.fill(Color.WHITE)
  tex.update(line)

func _draw():draw_rect(Rect2(-1700,-1024,5600,5120),Color.WHITE)

var light_left := 0.0
var orb_pos := Vector2.ZERO
var orb_color := Color.WHITE
var orb_sprite: Node2D

func summon(tint:Color) -> void:
 light_left=60.0
 orb_color=tint
 if orb_sprite==null:
  orb_sprite=Node2D.new()
  add_child(orb_sprite)
  orb_sprite.draw.connect(draw_orb)
 update_orb(0.)

func update_orb(dt:float) -> void:
 if light_left<=0.:return
 light_left=maxf(0.,light_left-dt)
 var pos:Vector2=g.player.position
 var offset:=Vector2(sin(light_left*2.)*4.,-29.+sin(light_left*3.)*2.5)
 for j in range(15,34):
  if g.world.get_cell(floori(pos.x+offset.x),floori(pos.y)-j)=="stone":
   offset.y=maxf(offset.y,-j+4.)
   break
 orb_pos=(pos+offset).round()
 orb_sprite.position=orb_pos
 orb_sprite.visible=light_left>0.
 orb_sprite.queue_redraw()
 mat.set_shader_parameter('orb_at',orb_pos)
 mat.set_shader_parameter('orb_tint',Vector3(orb_color.r,orb_color.g,orb_color.b))
 mat.set_shader_parameter('orb_power',minf(light_left*2.,1.))

func draw_orb() -> void:
 for r in [18,13,9,6,4]:
  orb_sprite.draw_circle(Vector2.ZERO,r,Color(orb_color,1.0/r))
 orb_sprite.draw_circle(Vector2.ZERO,3.5,orb_color)
 orb_sprite.draw_circle(Vector2(-.5,-.5),2.0,Color.WHITE)
 for i in 4:
  var q:=Vector2.from_angle(light_left*1.7+i*1.57)*(6.+2.*sin(i+light_left*3.))
  orb_sprite.draw_rect(Rect2(q.round(),Vector2.ONE),orb_color)
