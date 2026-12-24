extends Node
const MIN_X=-1120
const MAX_X=3360
const W=MAX_X-MIN_X
const ORIGINAL_WIDTH=2240
const H=3072
const C=128
const CHUNK_COLUMNS=35
const names=['air','sand','water','stone','wood','charred_wood','smoke','oil','fire','acid','lava','ice','steam','gunpowder','brick','soil','grass','statue','loose_soil','gravel','plant_bits']
const colors=['00000000','e7bd70','388f9d83','525669','95613d','47282a','75657888','755036','ff8820','38ff0e','ff461b','a2efff','b1eaf8aa','8f8397','22202d','754632','86ad37','00000000','77603c','676075','849943']
const density=[0,11,6,99,99,99,-1,3,-1,7,9,99,-1,10,99,99,99,99,12,13,8]
var cells:PackedByteArray
var age={}
var todo={}
var dirty={}
var sheets={}
var ticks=0
var momentum={}
var seen={}
var ids={}
var palette=[]
var canvas:Node2D
func boot(layer):
 canvas=layer
 var water_shader=ShaderMaterial.new()
 water_shader.shader=preload("res://zero/water.gdshader")
 set_meta('px_bounds',Vector2i(W,H))
 set_meta('px_origin',Vector2i(MIN_X,0))
 for k in names.size():
  ids[names[k]]=k
  palette.append(Color(colors[k]))
 var surface_path := "res://zero/scenery/surface/"
 for n in 6:
  var mask:Image=load('res://zero/regions/mask%d.res'%n)
  mask.convert(Image.FORMAT_L8)
  var west:Image=load(surface_path+'edge_0_mask%d.res'%n)
  var east:Image=load(surface_path+'edge_1_mask%d.res'%n)
  var mask_row := Image.create(W,512,false,Image.FORMAT_L8)
  mask_row.blit_rect(west,Rect2i(0,0,1120,512),Vector2i.ZERO)
  mask_row.blit_rect(mask,Rect2i(0,0,ORIGINAL_WIDTH,512),Vector2i(1120,0))
  mask_row.blit_rect(east,Rect2i(0,0,1120,512),Vector2i(3360,0))
  # Replace the old perimeter columns with the terrain at each new seam.
  mask_row.blit_rect(west,Rect2i(1116,0,4,512),Vector2i(1120,0))
  mask_row.blit_rect(east,Rect2i(0,0,4,512),Vector2i(3356,0))
  var row_data := mask_row.get_data()
  if n==0:cells=row_data
  else:cells.append_array(row_data)
  var old_art:Image=load(surface_path+'ground_center.res' if n==0 else 'res://zero/regions/ground%d.res'%n)
  old_art.convert(Image.FORMAT_RGBA8)
  var art := Image.create(W,512,false,Image.FORMAT_RGBA8)
  art.fill(Color('#31313a'))
  art.blit_rect(old_art,Rect2i(0,0,ORIGINAL_WIDTH,512),Vector2i(1120,0))
  if n==0:
   var west_art:Image=load(surface_path+'edge_0_ground0.res')
   var east_art:Image=load(surface_path+'edge_1_ground0.res')
   art.blit_rect(west_art,Rect2i(0,0,1120,512),Vector2i.ZERO)
   art.blit_rect(east_art,Rect2i(0,0,1120,512),Vector2i(3360,0))
   art.blit_rect(west_art,Rect2i(1116,0,4,512),Vector2i(1120,0))
   art.blit_rect(east_art,Rect2i(0,0,4,512),Vector2i(3356,0))
  for y in range(0,512,C):
   for x in range(0,W,C):
    var img=art.get_region(Rect2i(x,y,C,C))
    var spr=Sprite2D.new()
    spr.centered=false
    spr.material=water_shader
    spr.texture_filter=1
    spr.position=Vector2(x+MIN_X,y+n*512)
    spr.texture=ImageTexture.create_from_image(img)
    canvas.add_child(spr)
    sheets[(y+n*512)/C*CHUNK_COLUMNS+x/C]=[img,spr.texture]
func cell_index(x:int,y:int)->int:
 return y*W+x-MIN_X
func get_cell(x:int,y:int)->String:
 if x<MIN_X+1 or y<1 or x>=MAX_X-1 or y>=H-1:return 'stone'
 var m=cells[cell_index(x,y)]
 return 'stone' if m in [14,15,16,17] else names[m]
func set_cell(x:int,y:int,s:String):
 if x<MIN_X+2 or y<2 or x>=MAX_X-2 or y>=H-2 or not ids.has(s):return
 var i=cell_index(x,y)
 if cells[i]!=14:put(i,ids[s])
func wake(i:int):
 if cells[i] not in [0,3,4,11,14,15,16,17]:todo[i]=true
func mark(i:int):
 var x=i%W
 var y=i/W
 var key=y/C*CHUNK_COLUMNS+x/C
 var col:Color=palette[cells[i]]
 if cells[i]==2:
  col=Color('a5f4dcac') if cells[i-W]==0 else Color('358e9974')
 elif cells[i]!=0:col=col.lightened(randf()*0.16)
 sheets[key][0].set_pixel(x%C,y%C,col)
 dirty[key]=true
 if cells[i+W]==2:
  var sy=y+1
  var below=sy/C*CHUNK_COLUMNS+x/C
  sheets[below][0].set_pixel(x%C,sy%C,Color('a5f4dcac') if cells[i]==0 else Color('358e9974'))
  dirty[below]=true
 for j in [i,i+1,i-1,i+W,i-W]:
  if cells[j] in [2,7,9,10]:pending[cells[j]][j]=true
 for j in [i,i-W,i-W-1,i-W+1,i-1,i+1,i+W]:wake(j)
func put(i:int,m:int):
 if i<W*2 or i>=W*(H-2) or i%W<2 or i%W>=W-2 or cells[i] in [14,17] or cells[i]==m:return
 if cells[i] in [3,15,16] and m not in [3,15,16]:
  for j in [i-W,i-1,i+1,i+W]:fracture[j]=true
 if m==9:strength[i]=10
 else:strength.erase(i)
 cells[i]=m
 momentum.erase(i)
 age.erase(i)
 if m in [5,6,8,12]:age[i]=randi_range(18,46) if m==8 else randi_range(65,120)
 mark(i)
func move(i:int,j:int):
 var a=cells[i]
 momentum.erase(i);momentum.erase(j)
 var b=cells[j]
 var t=age.get(i,0)
 var u=age.get(j,0)
 var acid_a=strength.get(i,0)
 var acid_b=strength.get(j,0)
 strength.erase(i);strength.erase(j)
 if acid_a:strength[j]=acid_a
 if acid_b:strength[i]=acid_b
 cells[j]=a
 cells[i]=b
 age.erase(i)
 age.erase(j)
 if t:age[j]=t
 if u:age[i]=u
 seen[j]=true
 seen[i]=true
 mark(i)
 mark(j)
func step():
 ticks+=1
 if ticks%4==0:balance()
 if not fracture.is_empty():detach()
 seen.clear()
 var batch=todo.keys()
 if ticks%2 and batch.size()<=3500:batch.reverse()
 var count=mini(3500,batch.size())
 for k in count:todo.erase(batch[k])
 for k in count:
  var i:int=batch[k]
  if not seen.has(i):advance(i)
func advance(i:int):
 var m=cells[i]
 if m in [0,3,4,11,14,15,16,17]:return
 var d=1 if randi()%2 else -1
 if age.has(i):
  age[i]-=1
  if age[i]<=0:
   put(i,6 if m in [5,8] else 0)
   return
  wake(i)
 if m in [8,10,9,5]:
  wake(i)
  for j in [i-W,i+d,i-d,i+W]:
   var b=cells[j]
   if m==9:
    if b in [3,4,11,1,15,16] and randf() < (.024 if b==3 else .055):
     put(j,0);strength[i]=strength.get(i,10)-1
     if strength[i]<=0:put(i,6)
     return
    continue
   if b==2:
    put(j,12);put(i,3 if m==10 else 0);return
   if b==11:put(j,2)
   if b==13:
    ignite(j);return
   if b==7:put(j,8)
   if b==4 and randf()<0.035:put(j,5)
   if m==5 and b==0 and randf()<0.018:put(j,8)
  if m==5:return
 if m in [6,8,12]:
  for j in [i-W,i-W+d,i-W-d,i+d]:
   if cells[j]==0:move(i,j);return
  return
 if cells[i+W]==0 and m!=10:
  var speed=minf(5.0,momentum.get(i,.5)+.5)
  var dest=i
  for n in int(speed):
   if cells[dest+W]!=0 or seen.has(dest+W):break
   dest+=W
  if dest==i:wake(i);return
  move(i,dest);momentum[dest]=speed;return
 momentum.erase(i)
 for j in [i+W,i+W+d,i+W-d]:
  if density[cells[j]]<density[m]:
   if seen.has(j):wake(i);return
   move(i,j);return
 if m in [1,13,18,19,20]:
  if density[cells[i+W]]<density[m]:wake(i)
  return
 # Prefer an outlet; spread a supported top layer into a contiguous sheet.
 var candidate=i
 for signum in [d,-d]:
  var dst=i
  for n in range(1,3 if m==10 else 12):
   var j=i+n*signum
   if cells[j]!=0 or j%W<2 or j%W>=W-2:break
   dst=j
   if cells[j+W]==0:break
  if dst==i:continue
  if cells[dst+W]==0:
   move(i,dst);return
  if cells[i-W]==m:candidate=i+signum
 if candidate!=i:move(i,candidate)
func ignite(i:int):
 for dy in range(-5,6):
  for dx in range(-5,6):
   var j=i+dy*W+dx
   if j>W and j<W*(H-1) and dx*dx+dy*dy<26 and cells[j] in [0,4,13,7]:put(j,8)
func flush():
 for k in dirty:sheets[k][1].update(sheets[k][0])
 dirty.clear()

var strength={}
var fracture={}
var pending={2:{},7:{},9:{},10:{}}
# Worker reads a shared, immutable grid. All edits are committed after the barrier.
func scan_flow(m,seeds,output):
 var visited={}
 var pairs=[]
 for start in seeds:
  if cells[start]!=m or visited.has(start):continue
  if visited.size()>12500:break
  var stack=[start]
  visited[start]=true
  var outlets=[]
  var high=[]
  var top=H
  var low=0
  var dest=[]
  while stack and visited.size()<16000:
   var i:int=stack.pop_back()
   var y=i/W
   if cells[i-W]==0:
    if y<top:top=y;high.clear()
    if top==y:high.append(i)
   for j in [i-1,i+1,i+W,i-W]:
    if cells[j]==m and not visited.has(j):visited[j]=true;stack.append(j)
    elif cells[j]==0 and j/W>1 and j/W<H-2 and j%W>=2 and j%W<W-2:
     if j/W>low:low=j/W;dest.clear()
     if j/W==low:dest.append(j)
  if top>=low:continue
  var cap=mini(32,1+(low-top)*2) if m!=10 else 2
  if m==7:cap=mini(cap,6)
  for n in mini(cap,mini(high.size(),dest.size())):pairs.append([high[n],dest[n]])
 output.append(pairs)
func balance():
 var work=[]
 for m in pending:
  if pending[m].is_empty():continue
  var out=[]
  var seeds=pending[m].keys()
  pending[m].clear()
  var job=WorkerThreadPool.add_task(scan_flow.bind(m,seeds,out))
  work.append([job,m,out])
 for w in work:WorkerThreadPool.wait_for_task_completion(w[0])
 for w in work:
  for pair in w[2][0]:
   if cells[pair[0]]==w[1] and cells[pair[1]]==0:move(pair[0],pair[1])
# Small disconnected islands translate as a group, preserving cell IDs and art.
var falls={}
func detach():
 var tested={}
 var count=0
 var front=falls
 falls={}
 for seed_i in front.keys()+fracture.keys():
  if count>5 and not front.has(seed_i):break
  fracture.erase(seed_i)
  if tested.has(seed_i) or not cells[seed_i] in [3,15,16]:continue
  count+=1
  var block={seed_i:true}
  var stack=[seed_i]
  var fixed=false
  while stack and not fixed:
   var i:int=stack.pop_back()
   tested[i]=true
   for j in [i-W,i+W,i+1,i-1]:
    if cells[j] in [14,17] or block.size()>2048 or j<2*W or j>=(H-2)*W or j%W<2 or j%W>=W-2:fixed=true;break
    if cells[j] in [3,15,16] and not block.has(j):block[j]=true;stack.append(j)
  for idx in block:fracture.erase(idx)
  if fixed:continue
  var indices=block.keys()
  indices.sort();indices.reverse()
  var speed=minf(6.,front.get(seed_i,0.5)+.55)
  var delta=int(speed)
  for i in indices:
   for n in range(1,delta+1):
    var dst=i+W*n
    if cells[dst]!=0 and not block.has(dst):delta=n-1;break
   if delta==0:break
  if delta==0:continue
  for i in indices:
   var x=i%W
   var y=i/W
   var tint=sheets[y/C*CHUNK_COLUMNS+x/C][0].get_pixel(x%C,y%C)
   move(i,i+delta*W)
   sheets[(y+delta)/C*CHUNK_COLUMNS+x/C][0].set_pixel(x%C,(y+delta)%C,tint)
   tested[i+delta*W]=true
  falls[seed_i+delta*W]=speed
  fracture[seed_i+delta*W]=true
func stamp(obj):
 var corner=Vector2i(obj.position+obj.hitbox.position)
 for y in int(obj.hitbox.size.y):
  for x in int(obj.hitbox.size.x):
   if obj.mask.get_bit(x,y):cells[cell_index(corner.x+x,corner.y+y)]=17
