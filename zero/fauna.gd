extends Node2D
var g
var animals=[]
func _ready():
 z_index=1
 for x in [232,265,431,1670,1780,1880,1950,2045]:
  animals.append([float(x),0.,1 if x%2 else -1,x in [431,1780,1950],0.,x*.03])
func _process(dt):
 for a in animals:
  a[5]+=dt
  a[4]-=dt
  if a[4]<=0 and a[1]<=0:
   a[4]=randf_range(.48,2.3);a[2]=1 if randf()>.5 else -1;a[1]=1.
  var step=dt*(48 if a[3] else 35)*a[2]
  if a[1]>0:
   a[1]=maxf(0,a[1]-dt*(.72 if a[3] else 2.2))
   var x=int(a[0]+step+9*a[2])
   if x<70 or x>2170 or (x>480 and x<1580) or g.world.get_cell(x,338)!='stone' or g.world.get_cell(x,334)!='air':a[2]*=-1
   else:a[0]+=step
 queue_redraw()
func box(x,y,w,h,col):draw_rect(Rect2(x,y,w,h),Color(col))
func _draw():
 for a in animals:
  if g.world.get_cell(int(a[0]),338)!='stone':continue
  var gait=round(sin(a[1]*TAU*2)*3)
  draw_set_transform(Vector2(round(a[0]),338-round(sin(a[1]*PI)*(1 if a[3] else 8))),0,Vector2(a[2],1))
  if not a[3]:
   box(-6,-5,3,3,'ffefcf');box(-4,-6,7,5,'bd9069');box(-3,-2,8,2,'ffefcf');box(1,-8,5,5,'e9cba4');box(4,-7,1,1,'28182b')
   for x in [1,4]:box(x,-12+round(sin(a[5]*4)),2,5,'d4aa87');box(x,-11,1,3,'995e55')
  else:
   for x in [-8,-5,5,8]:draw_line(Vector2(x,-12),Vector2(x+gait*(1 if x%2 else -1),0),Color('633b37' if x%2 else '392631'),2)
   box(-10,-17,20,7,'905039');box(-9,-18,17,2,'d88a4e');box(-10,-15,4,4,'ffe6af');box(-6,-11,14,2,'e8b474');box(7,-23,5,11,'a9603a');box(9,-25,8,5,'be7744');box(14,-23,1,1,'211525');box(16,-22,3,2,'33212c')
   for x in [8,12]:
    draw_line(Vector2(x+2,-24),Vector2(x-3,-33),Color('dac198'),1.5);box(x,-34,1,6,'fce3ad')
   for x in [-5,-1,3]:box(x,-16,2,1,'ffcf85')
