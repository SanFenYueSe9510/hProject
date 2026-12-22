/* DT006.1. Run node tools/pose61.cjs from the repository root. */
const fs=require('fs'),z=require('zlib')
const W=112,H=80,N=40,buf=Buffer.alloc((W*N+1)*H)
const palette=['000000','181423','32273c','59445a','887286','b8a4b5','f5edf1','9e3f43','651932','ab203e','e6474b','ff8667','75413c','c68362','ffcb93','a26a3d','efb967','fff0ac','252338','403851','74617a','c9c2d3','ffffff','838098','efb5a2']
const {sin,cos,PI,round:R,abs}=Math
let frame
function dot(x,y,c){x=R(x)+50;y=R(y)+72;if(x<0||x>=W||y<0||y>=H)throw Error([frame,x,y]);buf[y*(W*N+1)+1+frame*W+x]=c}
function line(a,b,c,w=1){
 let n=Math.max(1,...a.map((v,i)=>abs(R(v)-R(b[i]))))
 for(let j=0;j<=n;j++)for(let x=-w>>1;x<=w;x++)for(let y=-w>>1;y<=w;y++)
 if((x+(w%2?0:.5))**2+(y+(w%2?0:.5))**2<=w*w/4)dot(a[0]+(b[0]-a[0])*j/n+x,a[1]+(b[1]-a[1])*j/n+y,c)
}
const add=([x,y],a,b)=>[x+a,y+b]
function path(p,c,w){for(let i=1;i<p.length;i++)line(p[i-1],p[i],c,w)}
function shape([x,y],ps,c){
 let p=ps.map(([a,b])=>[R(x+a),R(y+b)])
 for(let h=Math.min(...p.map(a=>a[1]));h<=Math.max(...p.map(a=>a[1]));h++){
 let xx=[];p.forEach(([a,b],i)=>{let [u,v]=p[(i+1)%p.length];if((h<b)!=(h<v))xx.push(R(a+(u-a)*(h-b)/(v-b)))})
 xx.sort((a,b)=>a-b);for(let j=1;j<xx.length;j+=2)line([xx[j-1],h],[xx[j],h],c)}
 path([...p,p[0]],1,1)
}
const head=[
'       11  11    ',
'    1116611611   ',
'  1166666666561  ',
'  15666655666661 ',
'1115655566665661 ',
' 1565566665565611',
' 145566655566151 ',
'114565554561de11 ',
' 1455545561de111 ',
'  14445541dde1e1 ',
' 1443444d1ddee11 ',
'  1134431cddeee1 ',
'   11431ccddeee1 ',
'    1131ccddd11  ',
'        11111    ']
function face(p,blink,turn){
 head.forEach((row,y)=>[...row].forEach((v,x)=>{if(v!=' ')dot(p[0]+x-8,p[1]+y-13,parseInt(v,16))}))
 if(!blink){dot(p[0]+5,p[1]-4,22);dot(p[0]+6,p[1]-4,1);line(add(p,3,-6),add(p,6,-5),2);dot(p[0]+4,p[1]-3,13)}
 line(add(p,-8,-6),add(p,-4,-8),5)
 if(turn)line(add(p,-6,-4),add(p,-1,-8),4,2)
}
// Hip height, torso lead, rear ankle, forward ankle, sword wrist, blade angle, shoulder twist.
const stop=[
[20,10,-15,-6,14,-2,8,-21,-1,1],[18,6,-11,-2,15,0,5,-19,-1,0],[17,1,-10,0,13,0,3,-18,-1,-1],[18,-2,-11,0,12,0,2,-20,-1,-2],[20,-2,-11,0,11,0,1,-21,-1,-1],[22,0,-9,-1,10,0,0,-22,-1,0],[23,1,-7,0,9,0,0,-23,-1,0],[23,1,-7,0,9,0,0,-23,-1,0]]
const cut=[
[22,2,-7,0,9,0,4,-23,-1,-2],[20,3,-7,0,9,0,7,-22,-1,-4],[18,6,-7,0,11,-2,8,-20,-1,-5],[16,8,-9,0,15,-3,10,-18,-1,-5],[17,10,-13,0,16,0,16,-23,-1,-2],[18,11,-17,0,13,0,24,-29,-.83,3],[18,12,-18,0,12,0,26,-25,-.13,5],[17,12,-18,0,12,0,23,-17,.40,6],[16,10,-18,0,12,0,18,-12,.36,5],[17,9,-17,0,12,0,16,-12,.32,4],[19,6,-13,-2,12,0,13,-17,.09,2],[21,3,-9,-2,11,0,10,-21,-.18,0],[22,2,-8,0,10,0,8,-23,-.22,-2],[23,1,-7,0,9,0,4,-23,-1,-1]]
// Ankle positions during flight and contact. One half-cycle per leg.
const stride=[[12,0],[4,0],[-4,0],[-12,0],[-17,-6],[-16,-13],[-7,-10],[3,-6],[12,-4],[17,-2]]
for(frame=0;frame<N;frame++){
 let run=frame>=8&&frame<18,brake=frame>=18&&frame<26,attack=frame>=26
 let f=frame<8?frame:run?frame-8:brake?frame-18:frame-26
 let u=2*PI*f/(run?10:8),wave=sin(u)
 let [h,lean,rx,ry,fx,fy,wx,wy,ang,twist]=attack?cut[f]:brake?stop[f]:run?[21-2*sin(2*u),9,...stride[(f+5)%10],...stride[f],3-13*wave,-24+3*cos(u),-1,-3*wave]:[23+wave*.5,1,-7,0,9,0,0,-22-wave,-1,wave]
 let hip=[0,-h],neck=[lean,-h-17+(run?3:0)],shoulder=add(neck,-3+twist,4)
 let guard=add(hip,5,-1),tip=add(hip,-32,run?3:8)
 function leg(x,y,near){
  let ankle=[x,y-4],knee=[x*.52+Math.max(2,(25-h-y)*.63),(-h+y-3)/2]
  let l=[hip,knee,ankle]
  path(l,1,9);path(l,near?19:18,6);line(knee,ankle,2,5)
  line(add(knee,-2,1),add(knee,2,1),near?15:3,2)
  line(add(ankle,-2,-2),add(ankle,2,-2),3)
  shape(ankle,[[-3,-1],[2,-1],[6,2],[6,4],[-3,4]],near?3:2)
  line(add(ankle,-1,1),add(ankle,3,2),near?4:3)
 }
 leg(rx,ry,false);leg(fx,fy,true)
 let flutter=run?4+sin(u*2):brake?6-f:attack?6*sin(f*.38):wave
 shape(hip,[[-5,-3],[-18-flutter,12-flutter],[-12,10],[-16,16-flutter],[-3,11],[3,4]],8)
 line(add(hip,-5,3),add(hip,-14-flutter,11-flutter),9,2)
 let far=add(neck,4-twist,5),elbow=add(far,run?4:3,8)
 let hand=run?add(hip,8+wave*9,-3-4*cos(u)):attack?add(guard,-4,1):add(hip,9,4)
 path([far,elbow,hand],1,7);path([far,elbow,hand],2,4);line(hand,hand,13,4)
 line(hip,neck,1,15);line(hip,neck,18,12)
 line(add(neck,4,4),add(hip,4,-1),19,4)
 line(add(neck,-4,3),add(hip,5,-3),15);line(add(neck,5,3),add(hip,-5,-3),3,2)
 shape(hip,[[-6,-4],[5,-3],[10,7],[2,5],[-5,10],[-12-flutter,11-flutter]],19)
 line(add(hip,-10-flutter,9-flutter),add(hip,1,3),16)
 line(add(hip,-6,-1),add(hip,6,-1),1,5);line(add(hip,1,-1),add(hip,4,-1),16,3)
 line(tip,guard,1,4);line(add(tip,0,-1),add(guard,0,-1),4)
 line(tip,tip,16,3);line(guard,guard,15,4);line(add(guard,-1,1),add(guard,-3,6),9,2);dot(guard[0]-2,guard[1]+2,10)
 if(ang==-1){line(guard,add(guard,12,-3),1,4);line(guard,add(guard,11,-3),7);line(add(guard,12,-3),add(guard,12,-3),16,2)}
 let scarf=add(neck,-4,0)
 for(let branch of [0,1]){
 let ps=[scarf]
 for(let j=1;j<=6;j++){
 let lift=run?1.48:brake?2-2*f/7:attack?Math.sin((f-j*.55)*.42)*1.9:0
 ps.push(add(scarf,-j*(branch?5:4),j*(branch?1.5:.3)-j*lift+sin(u-j*.88+branch)*j*.68))}
 path(ps,1,5);path(ps,branch?9:8,3);path(ps.map(a=>add(a,0,-1)),branch?10:9,1)
 }
 face(add(neck,run?4:2,-2),frame==6,twist>3)
 line(add(neck,-6,-1),add(neck,6,1),1,7);line(add(neck,-6,-1),add(neck,6,1),9,5);line(add(neck,-5,-2),add(neck,4,0),10)
 let wrist=[wx,wy],mid=[(wx+shoulder[0])*.5-(attack&&f>=5?1:5),(wy+shoulder[1])*.5+3]
 path([shoulder,mid,wrist],1,8);path([shoulder,mid,wrist],19,5)
 line(mid,wrist,2,4);line(add(wrist,-1,-2),add(wrist,2,-2),15)
 shape(shoulder,[[-6,2],[-4,-3],[1,-4],[5,0],[4,4],[-3,5]],23)
 line(add(shoulder,-4,0),add(shoulder,-2,-2),21,2);line(add(shoulder,0,2),add(shoulder,3,0),4,2);dot(shoulder[0]-3,shoulder[1]+2,17)
 line(add(shoulder,-3,-2),add(shoulder,1,-3),22,2);line(add(shoulder,-4,3),add(shoulder,3,3),16)
 if(ang!=-1){
 let ray=(n,b=0)=>[wx+n*cos(ang)-b*sin(ang),wy+n*sin(ang)+b*cos(ang)]
 let len=f==12?10:f==4?7:34
 let steel=[ray(4),ray(len*.78),ray(len,-2)]
 path(steel,1,4);path(steel,21,2);path(steel.map(v=>add(v,0,1)),22,1)
 line(ray(-8),ray(4),1,4);line(ray(4,-3),ray(4,3),16,2)
 }
 line(wrist,wrist,1,6);line(wrist,wrist,13,4);line(add(wrist,0,-1),add(wrist,1,-1),14)
}
function chunk(type,data){let a=Buffer.alloc(data.length+12);a.writeUInt32BE(data.length);a.write(type,4);data.copy(a,8);let c=-1;for(let v of a.subarray(4,-4)){c^=v;for(let j=0;j<8;j++)c=(c>>>1)^((c&1)?0xedb88320:0)}a.writeUInt32BE(~c>>>0,a.length-4);return a}
let h=Buffer.alloc(13);h.writeUInt32BE(W*N);h.writeUInt32BE(H,4);h[8]=8;h[9]=3
fs.writeFileSync('dt001/assets/hero61.png',Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',h),chunk('PLTE',Buffer.from(palette.join(''),'hex')),chunk('tRNS',Buffer.from([0])),chunk('IDAT',z.deflateSync(buf)),chunk('IEND',Buffer.alloc(0))]))
