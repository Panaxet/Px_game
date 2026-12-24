shader_type canvas_item;
uniform sampler2D rays:filter_linear,repeat_enable;
uniform vec2 src;
uniform vec2 aim;
uniform int mode;
uniform vec2 hero;
uniform vec2 orb_at;
uniform vec3 orb_tint;
uniform float orb_power=0.;
uniform vec2 wake;
uniform bool global_light=false;
uniform sampler2D tower_mask: filter_linear, repeat_disable;
uniform vec3 tower_reveal;
uniform vec3 tower_memory;
varying vec2 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,0.,1.)).xy;}
float hash(vec2 p){return fract(52.982*fract(dot(p,vec2(.06711,.005837))));}
float noise(vec2 p){vec2 i=floor(p),f=smoothstep(vec2(0.),vec2(1.),fract(p));return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);}
void fragment(){
 vec2 p=floor(wp);float e=min(p.x+1120.,3360.-p.x); vec4 result=vec4(0.);
 if(p.y<391. && e<158.){
 vec2 delta=p-hero;
 float wake_mask=exp(-dot(delta+wake*.24,delta+wake*.24)/2600.);
 vec2 v=(p+normalize(delta+vec2(.01,0.))*wake_mask*length(wake)*.46)*.018;float t=TIME*.105;
 float n=noise(v+vec2(t,t*.3))*.56+noise(v*2.3-vec2(t*.8,t))*.29+noise(v*5.+t)*.15;
 float a=(1.-smoothstep(8.,142.,e+55.*(.45-n)))*(1.-smoothstep(338.,390.,p.y));
 result=vec4(vec3(.47,.49,.54)+n*.39,min(1.,a*(.92+n*.33)*(1.-wake_mask*min(.76,length(wake)*.018))));}
 float dark=smoothstep(423.,522.,p.y)*.96*step(1170.,p.x);
 dark*=smoothstep(0.,260.,p.x)*(1.-smoothstep(2180.,2480.,p.x))*(1.-float(global_light));
 if(dark>0.){
 vec2 v=p-src;float d=length(v);float an=atan(v.y,v.x+.0001)/6.2831853;
 float limit=texture(rays,vec2(an,.5)).r*255.;
 float cover=1.-smoothstep(limit,limit+7.,d);
 float k=1.-smoothstep(8.,144.,d);
 if(mode==2){float cone=smoothstep(.68,.985,dot(v/max(d,.01),aim));k=max(1.-smoothstep(6.,42.,d),cone*(1.-smoothstep(40.,238.,d)));}
 k=mode==0?0.:k*cover;
 vec3 tint=mode==1?vec3(.95,.56,.18):vec3(.48,.79,1.);
 result=vec4(tint*k*k*.29,dark*(1.-k*.91));}
 vec2 tower_uv=(p-vec2(470.,0.))/vec2(1120.,448.);
 if(tower_uv.x>0. && tower_uv.x<1. && tower_uv.y>=0. && tower_uv.y<1. && !global_light){
  vec4 field=texture(tower_mask,tower_uv);
  vec2 room_delta=(p-hero)*vec2(1.0, 2.05);
  float near_view=1.0-smoothstep(88.0, 430.0, length(room_delta));
  vec3 reveal=max(tower_memory,tower_reveal*near_view);
  float seen=max(max(field.r*reveal.x,field.g*reveal.y),field.b*reveal.z);
  float shade=(1.-smoothstep(395.,410.,p.y))*field.a*(1.-seen)*.986;
  result=vec4(mix(result.rgb,vec3(.009,.008,.014),shade),max(result.a,shade));
 }
 if(orb_power>0. && !global_light){
  float energy=orb_power*(1.-smoothstep(65.,285.,distance(p,orb_at)));
  float ambient=result.a;
  result.a*=1.-energy*.99;
  float hue=energy*(.12+.19*ambient);
  float opacity=result.a+hue*(1.-result.a);
  result.rgb=(result.rgb*result.a*(1.-hue)+orb_tint*hue)/max(opacity,.0001);
  result.a=opacity;
 }
 COLOR=result;
}
