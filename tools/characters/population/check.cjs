const {chromium}=require("playwright");
const fs=require("node:fs");
const dir=process.env.CAST_OUTPUT;
const url=process.argv[2];
fs.mkdirSync(dir,{recursive:true});
(async()=>{
 const b=await chromium.launch({headless:true,executablePath:process.env.CHROMIUM,
   args:["--no-first-run","--use-gl=angle","--use-angle=swiftshader","--enable-unsafe-swiftshader","--disable-dev-shm-usage","--disable-background-networking"]});
 try {
  const p=await b.newPage({viewport:{width:704,height:396}});
  const errors=[];
  p.on("console",m=>{if (m.type()==='error') errors.push(m.text());
    if (errors.length<4||m.type()!=='error') console.log(m.type(),m.text().slice(0,300));});
  p.on("pageerror",e=>{console.error(e);errors.push(String(e))});
  p.on("crash",()=>console.error('CRASH'));
  await p.goto(url,{waitUntil:"domcontentloaded",timeout:40000});
  console.log(await p.evaluate(async()=>({webgpu:!!(navigator.gpu&&await navigator.gpu.requestAdapter()),gl2:!!document.createElement('canvas').getContext("webgl2")})));
  await p.waitForSelector('#load',{state:'detached',timeout:110000});
  const frames=(n)=>p.evaluate(n=>new Promise(resolve=>{
     let t=[]; function tick(){ t.push(performance.now()); if(t.length<=n)requestAnimationFrame(tick);else resolve(t); }
     requestAnimationFrame(tick);
  }),n);
  async function shot(name) {
    await p.screenshot({path:dir+'/'+name+'.jpg',quality:96,timeout:90000});
    console.log('SHOT',name);
  }
  await frames(6);
  await shot("menu");
  await p.keyboard.press("Enter");
  await frames(6);
  await p.keyboard.press("Escape");
  await frames(5);
  await shot("street");
  await p.keyboard.down("w");
  const ticks=await frames(20);
  await p.keyboard.up("w");
  const times=ticks.slice(1).map((v,i)=>v-ticks[i]);
  const sorted=[...times].sort((a,b)=>a-b);
  const data={raf_fps:1000*times.length/(ticks.at(-1)-ticks[0]),p95_ms:sorted[Math.ceil(.95*sorted.length)-1],ms:times,errors:errors.length};
  console.log("MEASURE",data);
  fs.writeFileSync(dir+"/browser.json",JSON.stringify(data,null,2));
  await shot("move");
  if(errors.length){fs.writeFileSync(dir+"/console.json",JSON.stringify(errors,null,2));process.exitCode=2;}
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
