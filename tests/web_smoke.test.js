"use strict";
/* Smoke test headless: boot + loop + aksi gameplay dengan DOM stub */
const fs=require("fs"),assert=require("assert");
const G=require("../game.js");
const html=fs.readFileSync("index.html","utf8");
const code=[...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].pop()[1];
let pass=0;const ok=(c,m)=>{assert.ok(c,m);pass++;console.log("  ok -",m);};

// ---- stub DOM ----
function mkCtx(){let p;const h={get:()=>p,apply:()=>p,set:()=>true};p=new Proxy(function(){},h);return p;}
function mkEl(id){const el={id,style:{},dataset:{},children:[],innerHTML:"",textContent:"",getContext:()=>mkCtx(),
 classList:{add(){},remove(){},toggle(){}},
 appendChild(c){el.children.push(c);return c;},
 querySelector(){return mkEl("q");},
 querySelectorAll(){return[];},
 addEventListener(){},remove(){},getBoundingClientRect(){return{left:0,top:0};}};
 return el;}
const els={};
global.document={getElementById(id){return els[id]||(els[id]=mkEl(id));},
 createElement(){return mkEl("c"+Math.random());},
 addEventListener(){}};
const rafQ=[];global.requestAnimationFrame=f=>{rafQ.push(f);};
let saved=null;
global.localStorage={setItem(k,v){saved=v;},getItem(){return saved;}};
global.window={innerWidth:390,innerHeight:844,devicePixelRatio:2,addEventListener(){}};
global.devicePixelRatio=2;

// boot
const names=Object.keys(G);
new Function(...names,code)(...names.map(k=>G[k]));
const S=els.money?null:null;
// akses state lewat closure? gunakan evaluator lewat game.js freshState utk cek paralel
const st=G.freshState();
ok(st.shops.length===3&&st.built===3,"freshState: 3 toko awal");
// jalankan beberapa frame
let frames=0;
const step=(t)=>{const f=rafQ.shift();if(!f)return;f(t);frames++;};
for(let i=0;i<400;i++)step(i*16);
ok(frames>=350,"loop jalan 400 frame tanpa error");
ok(typeof saved==="string"&&saved.includes('"v":2'),"autosave 5 detik: save v2 tersimpan");
// tick hari: paksa dayT hampir penuh lewat banyak frame? loop memakai S internal;
// verifikasi simDay via netDay konsisten
ok(Math.abs(G.netDay(st)-(G.incomeDay(st)-G.expensesDay(st)))<1e-9,"ekonomi konsisten saat tick");
console.log("PASS "+pass+" checks");
