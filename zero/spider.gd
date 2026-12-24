extends 'res://zero/lab/09/receiver.gd'
var g
static var body:ImageTexture
var hp:=36
var normal:=Vector2.DOWN
var velocity:=Vector2.ZERO
var phase:=0.0
var cooldown:=0.0
var attached:=false
var face:=1.0
func _ready():
 super()
 texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
 if body==null:body=ImageTexture.create_from_image(load("res://zero/scenery/button_body.res"))
 add_to_group('buttons')
 hitbox=Rect2(-6,-4,12,8)
 z_index=3
 phase=position.x*.13
func solid(p:Vector2)->bool:
 return g.world.get_cell(floori(p.x),floori(p.y)) in ['stone','wood','ice','sand']
func _physics_process(dt):
 var target:Vector2=g.player.position-Vector2(0,7)-position
 if target.length()>350:return
 phase+=dt
 cooldown=maxf(0,cooldown-dt)
 var was_attached:=attached
 attached=false
 for test in [normal,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP]:
  if solid(position+test*4) and (was_attached or velocity.dot(test)>=0):
   normal=test
   attached=true
   break
 if attached:
  var tangent:=Vector2(normal.y,-normal.x)
  var direction:=signf(target.dot(tangent)) if target.length()<105 else signf(sin(phase*.92))
  face=direction if direction!=0 else face
  if target.length()<58 and target.normalized().dot(normal)<.3 and cooldown<=0:
   velocity=target.normalized()*125-normal*38
   attached=false
   cooldown=1.15
  else:
   velocity=tangent*face*46
   if not solid(position+velocity*dt+normal*6):velocity+=normal*38
 else:
  velocity.y=minf(velocity.y+390*dt,155)
 for delta in [Vector2(velocity.x*dt,0),Vector2(0,velocity.y*dt)]:
  if not solid(position+delta+delta.normalized()*2):position+=delta
 if target.length()<9:g.health-=18*dt
 rotation=lerp_angle(rotation,normal.angle()-PI*.5,minf(1,dt*13))
 queue_redraw()
func receive_damage(amount:int,_spell:StringName):
 hp-=amount
 if hp<=0:queue_free()
func _draw():
 for side in [-1,1]:
  for i in 4:
   var gait:=roundf(sin(phase*27+i*PI+side)*1.2)
   var leg:=PackedVector2Array([Vector2(side*2,i-3),Vector2(side*(4+i%2),-1+gait),Vector2(side*(6+i%2),1+i*.45-gait)])
   draw_polyline(leg,Color('#241e31'),2)
   draw_polyline(leg,Color('#aea1ad'),.75)
 draw_texture(body,Vector2(-5,-5))
