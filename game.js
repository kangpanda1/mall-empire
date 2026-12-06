"use strict";
/* ===== MALL EMPIRE web edition: data & economy (dipakai index.html + node tests) ===== */
const TENANTS={
 tenant_cafe:{name:"Kopi Kita",cat:"fnb",w:2,h:2,rent:150000,spend:35000,attract:1.3,share:.25,base:750000,color:"#c98a3d",unlock:1},
 tenant_fashion:{name:"Gayanesia",cat:"fashion",w:2,h:3,rent:220000,spend:120000,attract:1.0,share:.20,base:1200000,color:"#7d5ba6",unlock:1},
 tenant_electronics:{name:"ElektronikPro",cat:"electronics",w:3,h:2,rent:300000,spend:250000,attract:.8,share:.15,base:2000000,color:"#3d7dc9",unlock:1},
 tenant_pharmacy:{name:"SehatSelalu",cat:"health",w:1,h:2,rent:120000,spend:60000,attract:.6,share:.10,base:600000,color:"#4caf50",unlock:2},
 tenant_arcade:{name:"Arena Game",cat:"entertainment",w:2,h:2,rent:180000,spend:50000,attract:1.5,share:.20,base:900000,color:"#e91e63",unlock:3},
 tenant_market:{name:"MegaMart",cat:"supermarket",w:3,h:3,rent:400000,spend:90000,attract:1.4,share:.30,base:3500000,color:"#26a69a",unlock:4},
 tenant_luxury:{name:"LuxeLoka",cat:"luxury",w:2,h:2,rent:600000,spend:400000,attract:.5,share:.06,base:5000000,color:"#ffb300",unlock:5}
};
const CFG={start:500000,visitors:500,conv:.25,comm:.05,offCap:8,offlineRate:.5,
 exp:{utilities:60000,cleaning:40000,maintenance:50000,marketing:75000},salaries:180000,
 daySec:600,gw:20,gh:16,lvlMult:1.35,buildGrowth:1.6,upgradeGrowth:2,
 capPerTile:2,dwell:6,demoRefund:.5,level3Floor2Cost:5000000};
const EXPENSES_DAY=CFG.exp.utilities+CFG.exp.cleaning+CFG.exp.maintenance+CFG.exp.marketing+CFG.salaries;
const STAFF={
 kasir:{name:"Kasir",icon:"🧑‍💼",desc:"+4% pendapatan semua toko / lvl",cost:400000,sal:120000,max:3},
 cleaning:{name:"Kebersihan",icon:"🧹",desc:"Kapasitas toko +25% / lvl (anti macet)",cost:300000,sal:90000,max:3},
 marketing:{name:"Marketing",icon:"📣",desc:"Pengunjung +8% / lvl",cost:500000,sal:150000,max:3}
};
const QUESTS=[
 {id:"q1",name:"Bangun toko pertama",desc:"Punya 1 tenant",check:s=>s.built>=1,reward:50000,xp:100},
 {id:"q2",name:"Tiga tenant",desc:"Punya 3 tenant",check:s=>s.built>=3,reward:150000,xp:250},
 {id:"q3",name:"Laba 7 hari",desc:"7 hari profit positif",check:s=>s.posDays>=7,reward:300000,xp:400},
 {id:"q4",name:"Pengusaha mall",desc:"Punya 6 tenant",check:s=>s.built>=6,reward:600000,xp:600}
];
const DAILY_POOL=[
 {id:"d_earn",name:"Omzet hari ini",target:s=>300000+60000*s.day,progress:s=>s.daily.earned},
 {id:"d_build",name:"Bangun 1 toko",target:()=>1,progress:s=>s.daily.built},
 {id:"d_upg",name:"Upgrade 1 toko",target:()=>1,progress:s=>s.daily.upgraded},
 {id:"d_promo",name:"Jalankan 1 promo",target:()=>1,progress:s=>s.daily.promo}
];
const ACH=[
 {id:"a5",name:"Lima toko!",check:s=>s.built>=5,reward:250000,xp:200},
 {id:"a1m",name:"Saldo Rp 1jt",check:s=>s.money>=1000000,reward:100000,xp:100},
 {id:"a10m",name:"Saldo Rp 10jt",check:s=>s.money>=10000000,reward:1000000,xp:500},
 {id:"a8",name:"Delapan toko!",check:s=>s.built>=8,reward:1000000,xp:600},
 {id:"a5star",name:"Mall bintang 5",check:s=>mallStars(s)>=5,reward:1500000,xp:800}
];
const SAVE_KEY="mall_empire_save",SAVE_V=2;
function freshState(){
 const s={v:SAVE_V,money:CFG.start,day:1,dayT:0,xp:0,level:1,built:0,posDays:0,
  shops:[],occ:{},claimed:[],promos:0,floor2:false,lastSave:Date.now(),nextShopId:1,visToday:0,earnedTotal:0,
  staff:{kasir:0,cleaning:0,marketing:0},sat:{},ach:[],
  daily:{idx:1,earned:0,built:0,upgraded:0,promo:0,claimed:[],items:pickDaily(1)},mute:false};
 for(const[tid,ox,oy]of[["tenant_cafe",2,2],["tenant_fashion",6,2],["tenant_electronics",10,2]]){
  addShop(s,tid,ox,oy,0);}
 s.built=3;s.earnedTotal=0;
 for(const sh of s.shops)s.sat[sh.id]=1;
 return s;}
function addShop(s,tid,ox,oy,paid){
 const t=TENANTS[tid],id="s"+(s.nextShopId++);
 s.shops.push({id,tid,ox,oy,lvl:1,paid:paid!==undefined?paid:buildCost(s,tid)});
 for(let a=0;a<t.w;a++)for(let b=0;b<t.h;b++)s.occ[(ox+a)+","+(oy+b)]=id;
 return id;}
function migrate(s){
 if(!s)return null;
 try{
  if(s.v===SAVE_V){
   if(!s.shops||!s.occ||!s.staff||!s.sat)return null;
   return s;}
  if(s.v===1){
   if(!s.shops||!s.occ)return null;
   s.v=SAVE_V;
   s.staff=s.staff||{kasir:0,cleaning:0,marketing:0};
   s.sat=s.sat||{};s.ach=s.ach||[];
   s.daily=s.daily||{idx:s.day||1,earned:0,built:0,upgraded:0,promo:0,claimed:[],items:pickDaily(s.day||1)};
   s.mute=!!s.mute;s.earnedTotal=s.earnedTotal||0;s.visToday=s.visToday||0;
   for(const sh of s.shops){
    if(sh.paid===undefined)sh.paid=Math.floor(buildCostBase(s,sh.tid));
    if(s.sat[sh.id]===undefined)s.sat[sh.id]=1;}
   return s;}
  return null;
 }catch(e){return null;}}
function buildCostBase(s,tid){
 const t=TENANTS[tid];
 const n=s.shops.filter(x=>x.tid===tid).length;
 return Math.floor(t.base/2*Math.pow(CFG.buildGrowth,n));}
function buildCost(s,tid){return buildCostBase(s,tid);}
function upgradeCost(t,lvl){return Math.floor(t.base*Math.pow(CFG.upgradeGrowth,lvl));}
function staffUpCost(role,lvl){return Math.floor(STAFF[role].cost*Math.pow(2.2,lvl));}
function staffSalaries(s){let t=0;for(const r in s.staff)t+=s.staff[r]*STAFF[r].sal;return t;}
function expensesDay(s){return EXPENSES_DAY+staffSalaries(s);}
function visitorMult(s){return Math.pow(1.12,s.promos)*(s.floor2?1.3:1);}
function marketingMult(s){return 1+.08*(s.staff.marketing||0);}
function capacityOf(t,s){return t.w*t.h*CFG.capPerTile*(1+.25*(s.staff.cleaning||0));}
function tenantVisitors(t,s){return Math.round(CFG.visitors*t.share*t.attract*visitorMult(s)*marketingMult(s));}
function pressureOf(t,s){const v=tenantVisitors(t,s)*CFG.dwell/CFG.daySec;return v/capacityOf(t,s);}
function satTarget(t,s){const p=pressureOf(t,s);return p<=1?1:Math.max(.6,1-.25*(p-1));}
function satOf(s,sh){return s.sat[sh.id]!==undefined?s.sat[sh.id]:1;}
function tenantIncomeDay(t,s,lvl,sat){
 const mult=Math.pow(CFG.lvlMult,lvl-1);
 const v=tenantVisitors(t,s);
 const comm=v*CFG.conv*t.spend*mult*CFG.comm;
 const kasir=1+.04*(s.staff.kasir||0);
 return Math.round((t.rent*mult+comm)*sat*kasir);}
function incomeDay(s){let t=0;for(const sh of s.shops)t+=tenantIncomeDay(TENANTS[sh.tid],s,sh.lvl,satOf(s,sh));return t;}
function netDay(s){return incomeDay(s)-expensesDay(s);}
function netPerSec(s){return netDay(s)/CFG.daySec;}
function mallStars(s){
 if(!s.shops.length)return 0;
 let avg=0;for(const sh of s.shops)avg+=satOf(s,sh);avg/=s.shops.length;
 const dev=Math.min(1,s.built/8);
 return Math.max(1,Math.min(5,Math.round((avg*.6+dev*.4)*5)));}
function xpForLevel(l){return Math.round(150*Math.pow(l,1.6));}
function fmt(n){n=Math.round(n);const neg=n<0;n=Math.abs(n);
 let out;
 if(n>=1e9)out=(n/1e9).toFixed(2)+"M";
 else if(n>=1e6)out=(n/1e6).toFixed(2)+"jt";
 else if(n>=1e4)out=(n/1e3).toFixed(1).replace(/\.0$/,"")+"rb";
 else out=""+n;
 return neg?"-"+out.replace(".",","):out.replace(".",",");}
function rp(n){return(n<0?"-Rp ":"Rp ")+fmt(Math.abs(n));}
function pickDaily(idx){
 let seed=(idx*2654435761)>>>0;
 const rand=()=>{seed=(seed*1103515245+12345)>>>0;return seed/4294967296;};
 const shuffled=[...DAILY_POOL].sort((a,b)=>rand()-.5);
 return shuffled.slice(0,3).map(d=>d.id);}
if(typeof module!=="undefined")module.exports={TENANTS,CFG,STAFF,QUESTS,DAILY_POOL,ACH,SAVE_KEY,SAVE_V,
 freshState,addShop,migrate,buildCost,buildCostBase,upgradeCost,staffUpCost,staffSalaries,expensesDay,
 visitorMult,marketingMult,capacityOf,tenantVisitors,pressureOf,satTarget,satOf,tenantIncomeDay,
 incomeDay,netDay,netPerSec,mallStars,xpForLevel,fmt,rp,pickDaily,EXPENSES_DAY};
