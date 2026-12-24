extends SceneTree
func _initialize():call_deferred('go')
func go():
 var g=load('res://zero/scenes/cas_game_v2.tscn').instantiate()
 root.add_child(g)
 var i=0
 for p in [Vector2(220,315),Vector2(982,306),Vector2(692,560),Vector2(1290,650),Vector2(1290,650),Vector2(1800,317)]:
  g.warp(p)
  if i==5:g.ui.inventory_toggle()
  if i==4:g.veil.mode=2;Input.warp_mouse(Vector2(960,335))
  for j in 5:await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png('/tmp/z03_%d.png'%i)
  i+=1
 quit()
