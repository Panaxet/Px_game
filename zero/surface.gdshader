shader_type canvas_item;
uniform float scroll;
void fragment(){
 vec2 p=UV/TEXTURE_PIXEL_SIZE;
 float ext = (1.0-smoothstep(410.0,488.0,p.x))+smoothstep(1101.0,1181.0,p.x);
 float f=ext*(1.0-smoothstep(220.0,320.0,p.y));
 vec2 q=UV;
 q.x+=round(f*scroll)*TEXTURE_PIXEL_SIZE.x;
 COLOR=texture(TEXTURE,q);
}
