extends SceneTree
func _initialize():
 for k in ['ground','sky','mask']:
  for n in 6:
   var path='res://zero/regions/'+k+str(n)
   var im=Image.load_from_file(path+'.png')
   assert(ResourceSaver.save(im,path+'.res',ResourceSaver.FLAG_COMPRESS)==OK)
 quit()
