// Original deterministic RC7 art, run from repository root.
const fs=require('node:fs');
function dioramaAssets(){
const rect=(x,y,w,h,c)=>`<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${c}"/>`;
const stage=`<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024"><defs><radialGradient id="d" cx=".5" cy=".46" r=".72"><stop stop-color="#59777b"/><stop offset=".52" stop-color="#344f57"/><stop offset="1" stop-color="#192d39"/></radialGradient><radialGradient id="n" cx=".5" cy=".46" r=".72"><stop stop-color="#304c61"/><stop offset=".52" stop-color="#1d3448"/><stop offset="1" stop-color="#101d2e"/></radialGradient></defs><rect width="1024" height="512" fill="url(#d)"/><rect y="512" width="1024" height="512" fill="url(#n)"/></svg>`;
let worker="";for(let role=0;role<3;role++)for(let v=0;v<4;v++)for(let f=0;f<6;f++){let a="",skin=["#f4c291","#bd805d","#e1a579","#94604c"][v],hair=["#4c3540","#262c3b","#815840","#303647"][v],shirt=["#3295b4","#7966b8","#d0a14e"][role],shade=["#23687c","#514783","#957044"][role],bob=f===1||f===3?1:0,step=f<4?[0,3,0,-3][f]:0;
let R=(x,y,w,h,c)=>{a+=rect(x,y,w,h,c)};
R(6,43,20,3,"#253d49");R(9,31,6,9+step,"#142333");R(18,31,6,9-step,"#142333");R(10,32,4,7+step,"#456079");R(19,32,4,7-step,"#456079");R(8,40+step,8,3,"#263b4a");R(18,40-step,8,3,"#263b4a");R(7,21+bob,19,14,"#142333");R(8,22+bob,17,12,shade);R(10,22+bob,12,9,shirt);R(10,22+bob,3,11,"#b8d6d3");R(20,22+bob,3,11,"#b8d6d3");R(14,25+bob,5,4,"#d4e5d7");R(4,23+bob,5,8+Math.min(0,step),shirt);R(4,31+bob+Math.min(0,step),5,3,skin);R(25,23+bob,4,8-Math.max(0,step),shirt);R(25,31+bob-Math.max(0,step),4,3,skin);R(8,5+bob,17,17,"#142333");R(6,9+bob,21,10,"#142333");R(7,9+bob,19,10,hair);R(9,6+bob,15,14,hair);R(11,7+bob,10,3,"#8d746b");R(10,17+bob,13,4,hair);R(9,19+bob,14,3,skin);R(5,13+bob,3,5,skin);R(25,13+bob,3,5,skin);
if(role===0){R(8,3+bob,17,7,"#c88937");R(10,2+bob,13,7,"#edb451");R(12,3+bob,8,3,"#ffe29a");R(5,8+bob,23,3,"#f5bb59");R(7,11+bob,19,2,"#9e6c35")}if(role===1){R(6,8+bob,3,12,"#44435b");R(24,8+bob,3,12,"#44435b");R(9,4+bob,15,2,"#b7a5dc")}if(f>=4){R(23,26,8,10,"#142333");R(24,27,6,8,"#21556e");R(25,29,4,2,f===4?"#64ebd9":"#ffd17e")}worker+=`<g transform="translate(${f*32} ${(role*4+v)*48})">${a}</g>`}
let props="";
for(let i=0;i<6;i++){let p="";let R=(x,y,w,h,c)=>p+=rect(x,y,w,h,c);let P=(pts,c)=>p+=`<polygon points="${pts}" fill="${c}"/>`;let L=(x,y,X,Y,c,w=1)=>p+=`<path d="M${x} ${y}L${X} ${Y}" stroke="${c}" stroke-width="${w}" fill="none"/>`;
if(i===0){ // rolling office chair, storage and paperwork
P("32,23 53,33 32,43 11,33","#253b4b");P("32,20 52,30 32,40 12,30","#6e929c");P("12,30 32,40 32,52 12,42","#416776");P("32,40 52,30 52,42 32,52","#294958");P("16,12 33,20 33,36 16,28","#7fa3ad");P("16,12 20,10 37,18 33,20","#bfd5d5");L(33,21,33,36,"#2c495d",2);R(29,51,5,6,"#2b4351");L(21,57,43,57,"#7896a2",3);R(20,56,3,4,"#142333");R(42,56,3,4,"#142333")}
if(i===1){ // wall mounted status dashboard
P("8,12 55,35 55,55 8,32","#122a3d");P("10,15 53,36 53,51 10,30","#24495d");for(let j=0;j<4;j++){L(13,18+j*3,23+j*5,23+j*5,"#65d7cc",1)}L(34,33,40,32,"#f3c674",2);L(40,32,46,42,"#f3c674",2);R(12,26,2,2,"#78e8c6")}
if(i===2){ // toolbox on floor
P("32,25 51,35 32,45 13,35","#efbd67");P("13,35 32,45 32,53 13,43","#a66d43");P("32,45 51,35 51,43 32,53","#7e5039");L(24,31,33,27,"#fff0c0",2);L(30,30,38,34,"#233949",3);L(14,39,32,48,"#e9b671");R(21,44,4,3,"#e4e7cc")}
if(i===3){ // potted leafy plant
P("32,40 45,46 32,53 19,46","#bf936d");P("19,46 32,53 32,63 19,56","#92644c");P("32,53 45,46 45,56 32,63","#644b42");R(30,20,4,28,"#80664b");for(let j=0;j<12;j++){let x=18+j*11%28,y=6+j*7%30;R(x,y,9,5,["#38765b","#72aa76","#acd08a","#4b9366"][j%4])}}
if(i===4){ // access-control badge scanner
P("23,14 41,23 41,51 23,42","#253f51");P("26,18 38,24 38,38 26,32","#163d4c");R(28,24,5,3,"#79e9bc");R(29,34,4,2,"#e7bb6c");L(23,42,23,53,"#7897a6",3);L(23,53,39,61,"#7897a6",3)}
if(i===5){ // small stack of cable spools
P("32,25 50,34 50,48 32,57 14,48 14,34","#294657");P("32,22 51,32 32,42 13,32","#d8b172");P("32,27 42,32 32,37 22,32","#627987");for(let j=0;j<4;j++)L(16,35+j*3,31,43+j*3,"#ae865a");L(33,42,48,34,"#e5b56a",2)}
props+=`<g transform="translate(${i%3*64} ${Math.floor(i/3)*64})">${p}</g>`}
return {"diorama_stage.svg":stage,"diorama_workers_back.svg":`<svg xmlns="http://www.w3.org/2000/svg" width="192" height="576" shape-rendering="crispEdges">${worker}</svg>`,"diorama_details.svg":`<svg xmlns="http://www.w3.org/2000/svg" width="192" height="128" shape-rendering="crispEdges">${props}</svg>`}
}
for(const [name,svg] of Object.entries(dioramaAssets()))fs.writeFileSync('assets/art/'+name,svg);
