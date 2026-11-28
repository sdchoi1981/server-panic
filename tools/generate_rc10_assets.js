// Rebuild original RC10 atlases with Node.js; no external packages.
const fs = require('node:fs');
function generate(){
const R=(x,y,w,h,c)=>`<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${c}"/>`,P=(p,c)=>`<polygon points="${p}" fill="${c}"/>`,L=(x,y,X,Y,c,w=1)=>`<path d="M${x} ${y}L${X} ${Y}" stroke="${c}" stroke-width="${w}" fill="none"/>`,G=(x,y,s)=>`<g transform="translate(${x} ${y})">${s}</g>`,svg=(w,h,logicalW,logicalH,s)=>`<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${logicalW} ${logicalH}" shape-rendering="crispEdges">${s}</svg>`;
const colors=["#65f4c3","#a8a2ff","#f6ce74","#62caff","#fd9469","#eac06c","#7daacb","#70badd","#72a8f6","#59d7c1","#c5a1ea","#e7c25c","#e3a16c","#93dce8","#79d2dc","#e98195","#bca1e8"];
const face=(x,y,w,h,c)=>P(`${x},${y} ${x+w},${y+w/2} ${x+w},${y+w/2+h} ${x},${y+h}`,c);
const cube=(x,y,w,d,h,top,left,right)=>P(`${x},${y} ${x+w},${y+w/2} ${x+w-d},${y+(w+d)/2} ${x-d},${y+d/2}`,top)+face(x-d,y+d/2,w,h,left)+P(`${x+w},${y+w/2} ${x+w-d},${y+(w+d)/2} ${x+w-d},${y+(w+d)/2+h} ${x+w},${y+w/2+h}`,right);
let equipment="",furniture="";
for(let i=0;i<17;i++){
let s="",c=colors[i];
if([0,1,4,5,6,11,12,15].includes(i)){
s+=P("64,7 102,26 102,97 64,117 26,98 26,26","#142433");
s+=P("64,10 99,27 64,45 29,27","#b3c8ce")+face(29,27,35,69,"#354f62")+P("64,45 99,27 99,96 64,114","#243d50");
s+=P("64,14 90,27 64,40 38,27","#6a8591")+P("64,18 80,27 64,35 48,27",c)+P("64,20 75,27 64,32 53,27","#294c5b");
s+=face(32,32,28,60,"#101f31");
let rows=[0,1,6].includes(i)?9:6;
for(let j=0;j<rows;j++){
let y=35+j*(55/rows); y=Math.round(y*2)/2;
s+=face(34,y,24,Math.max(2,Math.floor(55/rows)-1),j%2?"#2d475b":"#3b586b");
s+=L(35,y+.5,56,y+11,c,0.65);
for(let k=0;k<4;k++){let x=36+k*4;let yy=y+(x-34)/2+2;s+=R(x,yy,1.5,1.5,(j+k)%3===0?"#f5df8a":c);}
s+=R(55,y+11,2,2,"#9ab5c0");
}
s+=L(29,27,29,96,"#e0eae3",2)+L(63,45,63,112,"#819ca8",2)+L(98,28,98,96,"#6c8a9d",1.5);
for(let j=0;j<10;j++)s+=L(70,48+j*5,94,36+j*5,"#3a5568",1.5);
s+=P("32,98 37,100 37,104 32,102","#111f2b")+P("57,111 63,114 63,118 57,115","#111f2b");
}else if(i===7||i===16){
s+=cube(62,78,37,34,12,"#c8b49a","#8a7665","#506775");
s+=R(40,54,47,26,"#142635")+R(43,57,41,20,"#17475d");
for(let k=0;k<5;k++)s+=L(46,60+k*3,80-k*3,60+k*3,c,1);
s+=R(61,80,5,8,"#516a77");
}else{
s+=cube(64,68,42,39,23,"#9fb6c5","#405c71","#263f55");
s+=P("64,72 95,87 64,103 33,87","#587384");
if(i===13){
for(let j=0;j<2;j++){let x=47+j*30,y=86-j*3;s+=P(`${x-12},${y} ${x},${y-6} ${x+12},${y} ${x},${y+6}`,"#182e3f");for(let k=0;k<4;k++)s+=L(x-8+k*5,y-2,x-2+k*5,y+2,"#94abb6",1.5);}
}else{
for(let j=0;j<4;j++)s+=P(`${41+j*9},${85+j*4} ${46+j*9},${82+j*4} ${62+j*9},${90+j*4} ${57+j*9},${93+j*4}`,c);
for(let j=0;j<7;j++)s+=face(30+j*4,91+j*2,2.5,4,j%3?c:"#ecc46a");
}
s+=L(25,88,64,108,"#c7d9dc",1.5)+L(64,108,106,87,"#7393a5",1.5);
}
equipment+=G(i%5*128,Math.floor(i/5)*128,s);
}
for(let i=0;i<6;i++){
let s="";
if(i===0||i===1||i===5){
s+=cube(64,77,38,39,8,"#d9bb89","#9c825f","#607180");
for(let j=0;j<2;j++)s+=R(30+j*62,91+j*10,4,20,"#425664");
let num=i===1?3:1;
for(let j=0;j<num;j++){
let x= i===1?22+j*29:42,y=i===1?42+j*5:53,w=i===1?27:45;
s+=R(x-2,y-2,w+4,25,"#152b3b")+R(x,y,w,21,"#123b51");
for(let k=0;k<4;k++)s+=L(x+3,y+4+k*4,x+w-4-k*2,y+4+k*4,k===2?"#d4b868":"#62ddc2",1);
s+=R(x+w/2-2,y+22,4,12,"#506976");
}
s+=P("47,91 64,99 75,94 58,86","#d9e6df");
s+=R(77,92,6,5,"#b45e54");
s+=cube(65,103,11,11,7,"#4f777c","#365864","#273c4b");
}else if(i===2){
s+=cube(62,87,40,35,16,"#7baf9d","#466e66","#375a59");
s+=cube(62,64,40,9,24,"#a5c8a6","#649581","#3c6865");
s+=cube(45,77,11,10,18,"#b0cba5","#67937d","#4a706b");
s+=cube(91,99,10,13,18,"#95b89c","#608878","#3d665f");
}else if(i===3){
s+=cube(62,84,23,22,8,"#d5b686","#9d835e","#6e6356");
s+=R(42,96,4,19,"#526572")+R(78,97,4,19,"#526572");
s+=R(58,83,6,5,"#f1e7ce")+R(64,84,2,3,"#b98659");
}else{
s+=cube(64,96,14,14,12,"#c88a64","#925d48","#67463f");
s+=R(61,57,5,44,"#50633c");
for(let j=0;j<10;j++){let x=64+((j%3)-1)*10,y=59+Math.floor(j/3)*8;s+=P(`${x},${y-9} ${x+12},${y} ${x+7},${y+5} ${x-6},${y+3} ${x-10},${y-2}`,j%2?"#5c9d72":"#8fc588");}
}
furniture+=G(i%3*128,Math.floor(i/3)*128,s);
}
function workers(back){
let out="";
const skin=["#f4c294","#be845f","#e8af80","#d39a70"],hair=["#473c39","#202b3a","#6f473b","#3d3239"],uniform=["#32a9b8","#8d91db","#e7b44e"],dark=["#247285","#555b9c","#ac783b"];
for(let role=0;role<3;role++)for(let variant=0;variant<4;variant++)for(let frame=0;frame<6;frame++){
let row=role*4+variant,walk=frame<4?[0,2,0,-2][frame]:0,bob=frame===1||frame===3?1:0,s="";
const outline="#172a3a",sk=skin[variant],h=hair[variant],u=uniform[role],d=dark[role];
s+=R(9,35,6,9+walk,outline)+R(18,35,6,9-walk,outline)+R(10,35,4,7+walk,"#4b6275")+R(19,35,4,7-walk,"#3c536a");
s+=R(8,42+walk,8,3,"#233d4e")+R(17,42-walk,8,3,"#233d4e");
s+=G(0,bob,P("8,22 23,22 26,27 24,36 8,36 5,27",outline)+P("9,23 22,23 23,35 9,35",u)+R(10,25,3,10,d)+R(20,25,3,10,d)+R(13,27,5,4,"#e2e9df")+R(13,33,7,2,"#c0d8d7")+R(6,25,3,9,d)+R(6,33,3,3,sk)+R(24,25,3,frame>=4?5:9,u)+R(24,frame>=4?29:33,4,3,sk)+P("6,9 10,5 22,5 26,9 26,20 22,24 10,24 6,20",outline)+P("8,10 24,10 24,20 20,22 12,22 8,20",back?h:sk)+P("8,9 11,5 22,5 25,9 25,13 8,13",h)+(back?R(9,13,14,7,h):R(11,15,2,3,"#263d4d")+R(20,15,2,3,"#263d4d")+R(15,20,4,1,"#ac6e5c"))+(role===0?P("5,10 7,5 11,2 22,2 26,5 28,10","#d3a145")+R(6,7,21,4,"#f2c267")+R(13,3,7,4,"#ffda80"):role===1?R(5,12,3,8,"#6a99ad")+R(25,12,3,8,"#6a99ad"):R(9,14,14,1,"#e3e5d6")+R(10,14,5,4,"#6e9dad")+R(19,14,5,4,"#6e9dad")));
if(frame>=4)s+=R(26,27-(frame%2)*2,4,5,role===0?"#b6c5c8":"#4f7488")+R(27,28-(frame%2)*2,2,2,"#90e0c5");
out+=G(frame*32,row*48,s);
}
return svg(384,1152,192,576,out);
}
return {"rc10_equipment.svg":svg(1280,1024,640,512,equipment),"rc10_furniture.svg":svg(768,512,384,256,furniture),"rc10_workers.svg":workers(false),"rc10_workers_back.svg":workers(true)};
}
for (const [name, data] of Object.entries(generate())) fs.writeFileSync('assets/art/'+name,data+'\n');
