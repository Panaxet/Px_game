shader_type canvas_item;
varying vec2 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,0.0,1.0)).xy;}
void fragment(){
 vec4 t=texture(TEXTURE,UV);
 if(t.a>0.42 && t.a<0.7 && t.g>t.r && t.g>0.49){
  vec2 p=floor(pos);
  float beam=pow(max(0.0,sin(p.x*.23+p.y*.082+TIME*.8)),6.0);
  float r=sin(p.x*.48+TIME*2.0)+cos(p.x*.12-TIME*1.4);
  if(t.a>.62){t.rgb+=vec3(.18,.14,.10)*step(.75,r);}
  else{t.rgb=mix(vec3(.09,.37,.39),vec3(.26,.63,.56),beam*.48+.2);}
 }
 COLOR=t;
}
