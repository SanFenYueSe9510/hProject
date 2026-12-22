// DT0064. Run node tools/ink64.cjs in the project directory. No source sprites or dependencies.
const fs=require('fs'), zlib=require('zlib')
const {round:R,cos,sin,PI,sqrt,abs,hypot,min,max}=Math
const color=s=>parseInt(s.length==6?s+'ff':s,16)
const pal={k:'120f20',d:'1d192d',p:'302842',m:'443950',l:'625375',b:'86779a',
  n:'23253c',a:'353953',u:'57617c',t:'959eba',i:'c1c7d9',w:'fff8ea',
  r:'651331',s:'a91636',v:'e63142',f:'ff694e',h:'ffb06a',g:'bd7441',j:'ffcf82',
  c:'8a4240',o:'d88456',x:'ffc38a',y:'ffdfa5'}
for(const k in pal)pal[k]=color(pal[k])
const crc=a=>{let c=-1;for(let x of a){c^=x;for(let i=8;i--;)c=c>>>1^((c&1)?0xedb88320:0)}return (c^-1)>>>0}
const u32=v=>{const a=Buffer.alloc(4);a.writeUInt32BE(v);return a}
function chunk(name,bytes){let b=Buffer.concat([Buffer.from(name),bytes]);return Buffer.concat([u32(bytes.length),b,u32(crc(b))])}
function bitmap(w,h){
 let d=new Uint32Array(w*h)
 return {w,h,d,p(x,y,c){x=R(x);y=R(y);if(x>=0&&y>=0&&x<w&&y<h)d[y*w+x]=c},
 save(file){
  let raw=Buffer.alloc(h*(1+w*4))
  for(let y=0;y<h;y++)for(let x=0;x<w;x++)raw.writeUInt32BE(d[y*w+x],y*(w*4+1)+x*4+1)
  fs.writeFileSync(file,Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',Buffer.concat([u32(w),u32(h),Buffer.from([8,6,0,0,0])])),chunk('IDAT',zlib.deflateSync(raw)),chunk('IEND',Buffer.alloc(0))]))
 }}
}
const W=96,H=64, actor=bitmap(8*W,3*H)
let num=0,ox,oy
function cell(index){num=index;ox=W*(index%8)+45;oy=H*Math.floor(index/8)+52}
function dot(x,y,c){
 if(x< -45||x>=51||y< -52||y>=12)throw Error([num,x,y])
 actor.p(ox+x,oy+y,pal[c])
}
function line(c,...v){
 for(let k=2;k<v.length;k+=2){
  let x=v[k-2],y=v[k-1],a=v[k],b=v[k+1],n=max(abs(a-x),abs(b-y),1)
  for(let j=0;j<=n;j++)dot(R(x+(a-x)*j/n),R(y+(b-y)*j/n),c)
 }
}
function poly(c,...v){
 let ys=v.filter((a,i)=>i%2)
 for(let y=min(...ys);y<=max(...ys);y++){
  let hits=[]
  for(let j=0;j<v.length;j+=2){
   let x=v[j],b=v[j+1],q=v[(j+2)%v.length],a=v[(j+3)%v.length]
   if((y<b)!=(y<a))hits.push(x+(q-x)*(y-b)/(a-b))
  }
  hits.sort((a,b)=>a-b)
  for(let j=1;j<hits.length;j+=2)for(let x=R(hits[j-1]);x<=R(hits[j]);x++)dot(x,y,c)
 }
 line(c,...v,v[0],v[1])
}
function sprite(x,y,rows){
 rows.forEach((s,j)=>{for(let i=0;i<s.length;i++)if(s[i]!='.')dot(x+i,y+j,s[i])})
}
function beam(c,x,y,a,b,rad){
 let dx=a-x,dy=b-y,h=hypot(dx,dy)||1
 let u=R(-dy*rad/h),v=R(dx*rad/h)
 poly(c,x+u,y+v,a+u,b+v,a-u,b-v,x-u,y-v)
}
function outline(){
 const a=actor.d.slice(),w=actor.w
 for(let y=-51;y<=10;y++)for(let x=-44;x<=49;x++){
  const i=(y+oy)*w+x+ox
  if(!a[i]&&(a[i-1]||a[i+1]||a[i-w]||a[i+w]))dot(x,y,'k')
 }
}
// Head faces east. Coordinates below are relative to the boot line.
const hair=[
 '......ii...i....',
 '....iwwwwiiwi...',
 '..iiwwwwwwwwwi..',
 '.twwwwwwiwwwwwi.',
 '..iiwwiwwwwiiwit',
 '..tiiitwwiwiitit',
 '.tiiitiwttwitkt.',
 '...utittuotiokx.',
 '..utuutocxxkkxy.',
 '....uaaucooxxyx.',
 '...u.auu.cooxx..',
 '......n...coo...']
function head(x,y,tilt){
 sprite(x-8,y-7,hair)
 if(tilt){line('i',x-4,y-4,x-9,y-5);dot(x-8,y-5,'t')}
 dot(x+5,y+1,'n');dot(x+3,y-1,'t');dot(x+4,y,'c');dot(x+2,y+1,'x');dot(x+3,y+1,'x');dot(x+4,y+1,'y');dot(x+5,y+2,'y');dot(x+6,y+1,'o');dot(x+6,y,'o')
}
function boot(x,y,near){
 sprite(x-2,y-4,near?['.mp...','upu...','pmdm..','dnppl.','kkkkkk']:['.nd...','nnd...','nadp..','dnnda.','kkkkkk'])
}
function leg(hip,knee,foot,near){
 const [x,y]=hip,[k,j]=knee,[a,b]=foot
 beam('k',x,y,k,j,3.7);beam('k',k,j,a,b-3,2.6)
 beam(near?'p':'n',x,y,k,j,3)
 poly(near?'m':'a',x-2,y-2,x+2,y-1,k+2,j-2,k-2,j+1,k-4,j-1)
 line(near?'l':'u',x+2,y-1,k+2,j-2,k+1,j-1)
 line('d',x,y+2,k-1,j-1,k-2,j+1)
 beam('d',k,j,a,b-3,1.9);line(near?'m':'a',k+1,j,a+1,b-3)
 line('g',k-1,j+1,k+1,j)
 line(near?'l':'u',a-1,b-4,a+1,b-5)
 boot(a,b,near)
}
function cloth(x,y,cx,cy,wind){
 const back=x-9-wind
 poly('d',cx-4,cy-2,x+4,y-3,x+5,y+2,x+1,y+4,back,y+6,back+2,y+3,back-4,y+4,x-6,y)
 poly('a',x-5,y-3,x+1,y-1,back,y+4,back-3,y+4)
 line('u',back-3,y+4,x-5,y)
 line('m',x+1,y,back+3,y+5);line('g',x-2,y+2,back+2,y+6);line('b',x-1,y+1,back+4,y+4)
 poly('n',cx-5,cy-2,cx+3,cy-2,cx+6,cy+3,x+4,y,x-4,y,x-6,y-4)
 poly('a',cx-4,cy-2,cx+2,cy-1,cx+1,cy+3,x-3,y-3,x-5,y-4)
 line('u',cx+3,cy-1,x+1,y-4)
 line('p',cx+4,cy+3,x+2,y-2)
 line('k',x-5,y-2,x+4,y-4)
 line('g',x-4,y-1,x+4,y-3)
 line('s',x-4,y,x+4,y-2);dot(x+2,y-2,'j')
}
// Each ribbon uses two delayed waves. Tips change direction after the shoulders.
function scarf(x,y,time,wind,drop){
 for(let k=1;k>=0;k--){
  let last,sz=0,L=26+wind-4*k
  for(let j=1;j<L;j++){
   let r=j/L,cy=R(y+2*k+drop*r-3*sin(r*PI)+r*3.7*sin(8*r-time-1.1*k)+k*r*4)
   let s=max(0,R((1-r)*2.4+0.95*sin(PI*r)-k*0.6))
   if(last!==undefined){
    poly(k?'r':'s',x-j+1,last-sz,x-j,cy-s,x-j,cy+s,x-j+1,last+sz)
    line(k?'s':'v',x-j+1,last-sz,x-j,cy-s)
    if(!k&&s>1)dot(x-j,cy+s,'r')
    if(!k&&j<L*0.42)dot(x-j,cy-s,'f')
   }
   last=cy;sz=s
  }
 }
}
function scabbard(x,y,angle){
 let a=x-26,b=y+angle
 beam('k',a,b,x,y,1.7)
 beam('n',a,b,x,y,1)
 line('u',a,b-1,x,y-1)
 line('k',a,b+1,x,y+1)
 line('g',a,b-1,a,b+1);dot(a-1,b-1,'j')
 line('g',x-2,y-1,x-1,y+1);dot(x-2,y-1,'j')
}
function handle(x,y){
 beam('k',x,y,x+7,y-2,1.2)
 line('r',x+1,y,x+6,y-2);line('g',x,y-2,x+1,y+1)
 dot(x,y-2,'j');dot(x+7,y-2,'j');dot(x+4,y-1,'g')
}
function arm(sx,sy,ex,ey,hx,hy,near){
 beam('k',sx,sy,ex,ey,3.3);beam('k',ex,ey,hx,hy,2.6)
 beam(near?'m':'a',sx,sy,ex,ey,2.4)
 line(near?'l':'u',sx-2,sy,ex-2,ey)
 beam(near?'p':'n',ex,ey,hx,hy,1.6)
 line('l',ex,ey-1,hx,hy-1)
 line('g',hx-3,hy-1,hx-2,hy+1)
 if(near){
  sprite(sx-3,sy-2,['..iii..','.itttt.','tuuuuua','uaannaa','gddddg.','.nnna..'])
 }
 sprite(hx-1,hy-1,['.oo','oxx','cco'])
}
// Hip, shoulders, knees, ankles, elbow and wrist are keyed independently.
function pose(index,hip,chest,far,near,hand,phase,wind,drop,free=false){
 cell(index)
 let [x,y]=hip,[cx,cy]=chest,[ex,ey,hx,hy]=hand
 const sx=x+5,sy=y-2
 leg([x+2,y],far.slice(0,2),far.slice(2),false)
 leg([x-2,y],near.slice(0,2),near.slice(2),true)
 arm(cx+3,cy+1,cx+6,cy+4,sx,sy,false)
 cloth(x,y,cx,cy,R(wind*.4))
 scabbard(sx,sy,index<4?7:index<12?4:5)
 if(!free)handle(sx,sy)
 sprite(sx-2,sy,['.cco','cxo.'])
 scarf(cx-3,cy-2,phase,wind,drop)
 head(cx+2,cy-7,wind>3)
 arm(cx-(index===14?1:index===15?0:3),cy+1,ex,ey,hx,hy,true)
 sprite(cx-6,cy-4,['.vvsrr.....','fvvvsssrsss','.svvvvsvvvv.','..rsrrsssss.','.....rrrss.'])
 if(index===14||index===15||index===16){
  const dx=index===14?1:index===15?-1:1
  line('k',hx-2*dx,hy-2,hx+2*dx,hy+2)
  dot(hx+2*dx,hy+1,'j');dot(hx+1*dx,hy+1,'g')
 }
 if(index===13){
  // In-between smear on the sleeve only. The luminous edge has its own track.
  line('u',ex-4,ey+2,hx-3,hy+1);line('i',hx-4,hy-1,hx+3,hy-2)
 }
}
for(let i=0;i<4;i++){
 let d=[0,-1,0,1][i]
 pose(i,[0,-16],[0,-26+d],[7,-10,7,0],[-5,-9,-6,-2],[-5,-19+d,2,-17],i*PI/2,0,9)
}
// 8 running contacts. The support foot travels back at 4 px per pose.
const feet=[
 [[10,-12,11,-1],[-6,-9,-12,-6]],
 [[8,-10,7,0],[-5,-9,-12,-8]],
 [[7,-10,3,0],[0,-9,-8,-7]],
 [[3,-10,-1,-1],[7,-13,0,-5]],
 [[-5,-10,-9,-5],[10,-12,11,-1]],
 [[-6,-9,-12,-8],[8,-10,7,0]],
 [[-1,-9,-8,-7],[7,-10,3,0]],
 [[7,-13,0,-5],[3,-10,-1,-1]]
]
for(let i=0;i<8;i++){
 let d=[-1,0,-1,-2][i%4]
 pose(4+i,[0,-15+d],[4,-23+d],...feet[i],[-4,-19+d,3,-16+d],i*PI/4,7+R(1.5*sin(i*PI/4)),1)
}
// Six attack silhouettes. Hold the wide base until the last recovery beat.
const lead=[12,-9,13,0],back=[-7,-8,-14,-2]
pose(12,[-2,-13],[2,-21],[7,-8,7,0],[-6,-8,-7,-2],[-4,-18,5,-17],4,1,6)
pose(13,[1,-14],[7,-22],lead,back,[9,-19,16,-23],4.6,7,4,true)
pose(14,[2,-14],[10,-21],lead,back,[15,-18,19,-15],5,11,0,true)
pose(15,[2,-14],[9,-21],lead,back,[13,-16,8,-12],6,11,-3,true)
pose(16,[2,-15],[5,-23],lead,back,[9,-16,6,-15],7.2,6,1,true)
pose(17,[1,-16],[3,-25],[10,-10,10,0],[-5,-9,-9,-2],[-2,-18,6,-18],8.6,2,6)
actor.save('dt001/assets/ink64.png')
function inspect(sheet,w,h,n,k,zoom,cols,file){
 const dst=bitmap(w*zoom*cols,h*zoom*Math.ceil(n/cols))
 for(let i=0;i<n;i++)for(let x=0;x<w;x++)for(let y=0;y<h;y++){
  let c=sheet.d[(Math.floor(i/k)*h+y)*sheet.w+i%k*w+x],alpha=(c&255)/255
  let v=(i%2?0x3c414bff:0x353a43ff)
  if(alpha){v=[24,16,8].reduce((a,b)=>a+R(((c>>>b)&255)*alpha+((v>>>b)&255)*(1-alpha))*2**b,255)}
  for(let a=0;a<zoom;a++)for(let b=0;b<zoom;b++)dst.p((i%cols*w+x)*zoom+a,(Math.floor(i/cols)*h+y)*zoom+b,v)
 }
 dst.save(file)
}
if(process.argv.includes('--review'))inspect(actor,W,H,18,8,4,3,'../contact64.png')

// The sweep stays in space after the hand crosses the midline. Feather the
// leading edge independently, leaving disconnected filaments in the wake.
const SCALE=4,FW=112*SCALE,FH=64*SCALE
const mask=bitmap(FW*4,FH*3)
const edge=(t,h=0)=>{
 const s=1-t
 return [s*s*s*27+3*s*s*t*78+3*s*t*t*32-t*t*t*17-h*cos(t*3.6-1.15),
 -40*s*s*s-3*s*s*t*28-3*s*t*t*1-6*t*t*t-h*sin(t*3.6-1.15)]
}
function brush(f,path,width,rgba){
 const rgb=parseInt(rgba.slice(0,6),16)*256,a=parseInt(rgba.slice(6),16)
 const ox=(f%4)*FW+45*SCALE,oy=Math.floor(f/4)*FH+52*SCALE
 let old
 for(let j=0;j<=190;j++){
  let s=j/190,[x,y]=path(s),r=width(s)*SCALE
  if(r<=0)continue
  let u=R(ox+x*SCALE),v=R(oy+y*SCALE)
  if(!old||old[0]!==u||old[1]!==v||r>old[2]){
   for(let k=-Math.ceil(r);k<=r;k++)for(let l=-Math.ceil(r);l<=r;l++)if(l*l+k*k<=r*r){
    const ix=(v+k)*mask.w+u+l
    const current=mask.d[ix]
    if((current&255)<=a)mask.d[ix]=rgb+a
   }
   old=[u,v,r]
  }
 }
}
for(let f=0;f<12;f++){
 let last=[0.05,0.43,0.76,0.89,0.96,1,1,1,1,1,1,1][f]
 let first=[0,0,0,.06,.14,.20,.25,.35,.41,.53,.65,.72][f]
 let v=[.25,.73,1,.94,.83,.65,.46,.32,.23,.16,.09,.04][f]
 function sw(start,end,dist,w,hex,p=1){
  brush(f,a=>edge(start+(end-start)*a,dist+sin(a*PI)*w*.7),a=>w*powS(a,p),hex)
 }
 function powS(a,p){return max(0,sin(a*PI))**p}
 function tint(c,a){return c+min(255,R(255*a)).toString(16).padStart(2,'0')}
 if(f>0){
  sw(first,last,0,7*v,tint('69a8ff',v*.19),.72)
  sw(first,last,.5,4.8*v,tint('84dbf7',v*.63))
  sw(first,last+.01,0,3.3*v,tint('ccf8ff',v*.94))
  sw(first+.016,last,0,1.95*v,tint('fffdf4',min(1,v*1.65)),.83)
  sw(first+.08,last-.04,-2.5,.48*sqrt(v),tint('fbfffa',v*.87))
  sw(first+.13,last+.034,5.4*v,.75*v,tint('caeeff',v*.75))
  sw(first+.02,last*.88,6.3*v,.42*v,tint('fff8df',v*.67))
  if(f<6){
   // Torn highlights along the concave edge.
   for(let j=0;j<13;j++){
    let b=first+(last-first)*(.42+j*.036)
    sw(b-.07,b+.02,3+1.7*cos(j*3.51),v*1.1,tint('fffde6',v*.91))
   }
  }
  for(let n=0;n<11;n++){
   let t=first+(last-first)*((n*.618+0.23)%1)
   sw(t,min(t+.035+.06*abs(cos(n*81)),last),sin(n*7)*5+3,.62*v,tint('ffffff',v*.99))
  }
 }
 if(f<=3){
  let start=[[16,-23],[16,-23],[19,-15],[16,-14],[13,-14]][f],tip=edge([last,.285,.475,.585][f],2*v)
  let move=s=>[start[0]*(1-s)+tip[0]*s+sin(PI*s)*2,start[1]*(1-s)+tip[1]*s-sin(PI*s)*(f==1?1.3:0.3)]
  for(let [w,c] of [[4.4,'72c9ff62'],[2.6,'b3ecffd2'],[1.65,'fffcefFF']]){
   brush(f,move,s=>max(.05,s**.8)*(1.04-s**6)*w*v*(f==1?1.8:1.24),c)
  }
 }
}
mask.save('dt001/assets/sweep64.png')
if(process.argv.includes('--review'))inspect(mask,FW,FH,12,4,1,3,'../curves64.png')

