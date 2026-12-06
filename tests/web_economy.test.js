"use strict";
const assert=require("assert");
const G=require("../game.js");
let pass=0;function ok(c,msg){assert.ok(c,msg);pass++;console.log("  ok -",msg);}
// 1 visitors count only built shops
const s=G.freshState();
const vBuilt=G.shopsVisitorsTotal?s.shopsVisitorsTotal(s):s.shops.reduce((a,sh)=>a+G.tenantVisitors(G.TENANTS[sh.tid],s),0);
ok(vBuilt<G.CFG.visitors*2.2,"pengunjung hanya dari toko yang dibangun (3 toko < 2.2x trafik)");
ok(vBuilt>300,"pengunjung 3 toko masuk akal (>300)");
// 2 no double count: net = income - expenses
ok(G.netDay(s)===G.incomeDay(s)-G.expensesDay(s),"netDay = income - expenses (tanpa dobel hitung)");
// 3 build cost escalation
const sE=JSON.parse(JSON.stringify(s));sE.shops=[];sE.occ={};
ok(G.buildCostBase(sE,"tenant_cafe")===Math.floor(750000/2),"biaya toko pertama = base/2");
const s2=JSON.parse(JSON.stringify(s));G.addShop(s2,"tenant_cafe",14,2,0);
ok(G.buildCostBase(s2,"tenant_cafe")>G.buildCostBase(s,"tenant_cafe"),"biaya toko kedua sama jenis lebih mahal");
// 4 upgrade cost
ok(G.upgradeCost(G.TENANTS.tenant_cafe,1)===1500000,"upgrade dari lvl1 = base*2");
ok(G.upgradeCost(G.TENANTS.tenant_cafe,2)===3000000,"upgrade dari lvl2 = base*4");
// 5 xp monotonic + level up
ok(G.xpForLevel(2)>G.xpForLevel(1)&&G.xpForLevel(10)>G.xpForLevel(9),"xp curve naik");
// 6 satisfaction
ok(G.satTarget(G.TENANTS.tenant_cafe,s)===1,"santai: sat penuh saat sepi");
const s3=JSON.parse(JSON.stringify(s));s3.promos=12;s3.floor2=true;
ok(G.satTarget(G.TENANTS.tenant_cafe,s3)<1,"ramai banget: sat turun (crowd pressure)");
ok(G.satTarget(G.TENANTS.tenant_luxury,s3)>=.6,"sat floor 0.6");
ok(G.tenantIncomeDay(G.TENANTS.tenant_cafe,s3,1,.6)<G.tenantIncomeDay(G.TENANTS.tenant_cafe,s3,1,1),"sat rendah memotong income");
// 7 staff salaries & effect
const s4=JSON.parse(JSON.stringify(s));s4.staff.kasir=2;s4.staff.marketing=2;
ok(G.expensesDay(s4)>G.expensesDay(s),"gaji staff masuk biaya");
ok(G.tenantIncomeDay(G.TENANTS.tenant_cafe,s4,1,1)>G.tenantIncomeDay(G.TENANTS.tenant_cafe,s,1,1),"kasir naikkan income");
ok(G.tenantVisitors(G.TENANTS.tenant_cafe,s4)>G.tenantVisitors(G.TENANTS.tenant_cafe,s),"marketing naikkan visitor");
// 8 migrate v1 -> v2, uang dipertahankan
const old={v:1,money:1234567,day:4,dayT:0,xp:10,level:2,built:3,posDays:2,
 shops:[{id:"s1",tid:"tenant_cafe",ox:2,oy:2,lvl:1},{id:"s2",tid:"tenant_fashion",ox:6,oy:2,lvl:2}],
 occ:{"2,2":"s1","3,2":"s1","2,3":"s1","3,3":"s1","6,2":"s2"},claimed:[],promos:1,floor2:false,lastSave:1,nextShopId:3};
const m=G.migrate(old);
ok(m&&m.v===2,"save v1 dimigrasi ke v2");
ok(m.money===1234567,"uang lama dipertahankan");
ok(m.shops[1].lvl===2,"level toko lama dipertihankan");
ok(m.shops.every(sh=>sh.paid>0&&m.sat[sh.id]===1),"paid & sat terisi default");
ok(m.staff.kasir===0&&m.daily.items.length===3,"staff/daily default");
ok(G.migrate(null)===null&&G.migrate({v:9})===null,"save rusak/versi asing -> fresh");
// 9 fmt
ok(G.fmt(453)==="453"&&G.fmt(15000)==="15rb"&&G.fmt(145000)==="145rb"&&G.fmt(5000000)==="5,00jt"&&G.fmt(-200000)==="-200rb"&&G.fmt(12500000)==="12,50jt","fmt lokal id");
// 10 stars
ok(G.mallStars(s)>=1&&G.mallStars(s)<=5,"rating 1-5 bintang");
console.log("PASS "+pass+" checks");
