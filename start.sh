#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
[[ "$PORT" =~ ^[0-9]+$ ]] && (( PORT >= 1 && PORT <= 65535 )) || { echo "PORT must be between 1 and 65535" >&2; exit 1; }
BUILD_DIR="$PROJECT_DIR/dist"

# Install and build an existing package project when one is present.
if [[ -f "$PROJECT_DIR/package.json" ]]; then
  if [[ -f "$PROJECT_DIR/package-lock.json" ]]; then
    /usr/bin/time -p npm ci --no-audit --no-fund
  else
    /usr/bin/time -p npm install --no-audit --no-fund
  fi
  /usr/bin/time -p npm run build --if-present
fi

/usr/bin/time -p mkdir -p "$BUILD_DIR"
if [[ ! -f "$BUILD_DIR/index.html" && -f "$PROJECT_DIR/index.html" ]]; then
  /usr/bin/time -p cp "$PROJECT_DIR/index.html" "$BUILD_DIR/index.html"
fi

# The repository can be an empty game scaffold. Build a self-contained playable
# island demo only when the project has no built or authored entry point.
if [[ ! -f "$BUILD_DIR/index.html" ]]; then
  /usr/bin/time -p tee "$BUILD_DIR/index.html" >/dev/null <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no">
<title>Skyward — Voxel Island</title><link rel="icon" href="data:,">
<style>
:root{color-scheme:dark;font-family:ui-rounded,system-ui,-apple-system,Segoe UI,sans-serif}*{box-sizing:border-box}body{margin:0;overflow:hidden;background:#101b2c;color:#f7f7f2}canvas{position:fixed;inset:0;width:100%;height:100%;touch-action:none}.shade{position:fixed;inset:0;pointer-events:none;background:radial-gradient(ellipse at 50% 43%,transparent 30%,#07101b55 100%)}.top{position:fixed;top:20px;left:22px;right:22px;display:flex;align-items:flex-start;justify-content:space-between;gap:12px;pointer-events:none}.brand,.clock,.panel{background:#122331d9;border:1px solid #ffffff22;box-shadow:0 12px 35px #07101b55;backdrop-filter:blur(12px);border-radius:16px}.brand{padding:12px 16px}.brand small{display:block;color:#9fbcb7;font-size:10px;letter-spacing:.2em;font-weight:800}.brand strong{font-size:18px;letter-spacing:-.03em}.clock{padding:10px 14px;text-align:right}.clock b{display:block;font-size:14px}.clock span{color:#adbfca;font-size:11px}.panel{position:fixed;left:22px;top:50%;transform:translateY(-50%);padding:14px;width:170px}.panel h3{margin:0 0 10px;color:#a8c3bf;text-transform:uppercase;letter-spacing:.14em;font-size:10px}.slot{display:flex;justify-content:space-between;padding:8px 9px;margin-top:6px;border-radius:9px;background:#ffffff0b;font-size:12px}.slot em{font-style:normal;color:#b7d992}.objective{position:fixed;top:96px;left:50%;transform:translateX(-50%);padding:9px 15px;border-radius:999px;background:#122331c9;border:1px solid #ffffff20;color:#e6f1e9;font-size:12px;white-space:nowrap}.bottom{position:fixed;bottom:20px;left:50%;transform:translateX(-50%);display:flex;align-items:center;gap:12px;padding:10px 14px;border:1px solid #ffffff20;border-radius:16px;background:#122331d9;box-shadow:0 12px 35px #07101b55;font-size:11px;color:#b4c3c9;white-space:nowrap}.key{display:inline-grid;place-items:center;min-width:23px;height:22px;padding:0 5px;margin:0 2px;border:1px solid #ffffff30;border-radius:6px;background:#ffffff0d;color:#fff;font-weight:800}.toast{position:fixed;left:50%;bottom:80px;transform:translate(-50%,12px);opacity:0;transition:.25s;padding:10px 16px;border-radius:12px;background:#193d36;color:#ebfff5;font-weight:700;font-size:13px;pointer-events:none}.toast.show{opacity:1;transform:translate(-50%,0)}.touch{display:none;position:fixed;bottom:18px;right:14px;gap:7px}.touch button{width:44px;height:44px;border:1px solid #ffffff35;border-radius:13px;background:#122331cc;color:white;font-size:18px;touch-action:none}.touch .pad{display:grid;grid-template-columns:repeat(3,44px);grid-template-rows:repeat(2,44px);gap:5px}.touch [data-move=up]{grid-column:2}.touch [data-move=left]{grid-column:1;grid-row:2}.touch [data-move=down]{grid-column:2;grid-row:2}.touch [data-move=right]{grid-column:3;grid-row:2}@media(max-width:700px){.top{top:12px;left:12px;right:12px}.brand{padding:9px 12px}.brand strong{font-size:15px}.clock{padding:8px 10px}.panel{top:auto;bottom:90px;left:12px;transform:none;width:138px;padding:10px}.panel h3{margin-bottom:5px}.slot{padding:5px 7px;font-size:10px}.objective{top:76px;font-size:10px;max-width:94vw;overflow:hidden;text-overflow:ellipsis}.bottom{bottom:12px;left:12px;transform:none;font-size:10px;padding:8px 10px}.touch{display:flex}.shade{background:radial-gradient(ellipse at 50% 42%,transparent 20%,#07101b50 100%)}}
</style></head>
<body><canvas id="world" aria-label="Voxel island game"></canvas><div class="shade"></div>
<div class="top"><div class="brand"><small>BLOCKS • BREEZE • BIG SKIES</small><strong>SKYWARD ISLES</strong></div><div class="clock"><b id="time">DAY 01 · 08:00</b><span id="weather">☀ Clear skies</span></div></div>
<div class="objective" id="objective">Gather <b>6 wood</b> and <b>4 stone</b> to raise your beacon</div><aside class="panel"><h3>Backpack</h3><div class="slot"><span>🌿 Wood</span><em id="wood">0 / 6</em></div><div class="slot"><span>🪨 Stone</span><em id="stone">0 / 4</em></div><div class="slot"><span>✨ Beacon</span><em id="beacon">Not built</em></div></aside>
<div class="bottom"><span><i class="key">WASD</i> Move</span><span><i class="key">Click</i> Gather</span><span><i class="key">B</i> Build</span></div>
<div class="toast" id="toast"></div><div class="touch"><div class="pad"><button data-move="up">▲</button><button data-move="left">◀</button><button data-move="down">▼</button><button data-move="right">▶</button></div><button id="gather">⛏</button></div>
<script>
(()=>{'use strict';const canvas=document.querySelector('#world'),ctx=canvas.getContext('2d'),W=18,H=16;let dpr=1,cw=0,ch=0,tick=400,wood=0,stone=0,built=false,toastTimer;const player={x:8,z:8},keys=new Set(),tiles=[];let hover=null;
for(let z=0;z<H;z++){tiles[z]=[];for(let x=0;x<W;x++){const nx=(x-(W-1)/2)/8.8,nz=(z-(H-1)/2)/7.8,r=nx*nx+nz*nz;let h=r<.55?1+(Math.random()>.82?1:0):r<.78?0: -1;let type='grass';if(h>=0&&Math.random()<.13)type='tree';if(h>=0&&Math.random()<.075)type='stone';tiles[z][x]={h,type,got:false};}}
// Keep a clear starting pocket and a navigable island silhouette.
for(let z=6;z<11;z++)for(let x=6;x<11;x++){if(tiles[z][x].type!=='grass')tiles[z][x].type='grass';tiles[z][x].h=1;}
function resize(){dpr=Math.min(devicePixelRatio||1,2);cw=innerWidth;ch=innerHeight;canvas.width=cw*dpr;canvas.height=ch*dpr;ctx.setTransform(dpr,0,0,dpr,0,0)}addEventListener('resize',resize);resize();
function project(x,z,y=0){const size=Math.min(cw/(W+5),ch/(H+4))*1.12;return{x:(x-z)*size*.5+cw*.5,y:(x+z)*size*.25+ch*.45-y*size*.5,size}}
function poly(points,color){ctx.beginPath();ctx.moveTo(points[0][0],points[0][1]);for(let i=1;i<points.length;i++)ctx.lineTo(points[i][0],points[i][1]);ctx.closePath();ctx.fillStyle=color;ctx.fill();ctx.strokeStyle='#183d3770';ctx.lineWidth=.7;ctx.stroke()}
function block(x,z,h,color){const p=project(x,z,h),s=p.size,px=p.x,py=p.y;poly([[px,py],[px+s*.5,py+s*.25],[px,py+s*.5],[px-s*.5,py+s*.25]],color);poly([[px-s*.5,py+s*.25],[px,py+s*.5],[px,py+s*.5+s*.45],[px-s*.5,py+s*.25+s*.45]],'#397746');poly([[px,py+s*.5],[px+s*.5,py+s*.25],[px+s*.5,py+s*.25+s*.45],[px,py+s*.5+s*.45]],'#285d3e');return p}
function drawTree(p){let s=p.size,x=p.x,y=p.y;ctx.fillStyle='#735138';ctx.fillRect(x-s*.055,y-s*.2,s*.11,s*.42);for(let i=0;i<3;i++){ctx.fillStyle=['#2d704a','#39875a','#4a9a62'][i];ctx.beginPath();ctx.moveTo(x,y-s*(.95-i*.16));ctx.lineTo(x-s*(.24-i*.025),y-s*(.52-i*.12));ctx.lineTo(x+s*(.24-i*.025),y-s*(.52-i*.12));ctx.closePath();ctx.fill();}}
function drawStone(p){const s=p.size,x=p.x,y=p.y;ctx.fillStyle='#83969a';ctx.beginPath();ctx.moveTo(x-s*.21,y-s*.05);ctx.lineTo(x-s*.13,y-s*.29);ctx.lineTo(x+s*.08,y-s*.34);ctx.lineTo(x+s*.23,y-s*.13);ctx.lineTo(x+s*.16,y+s*.03);ctx.closePath();ctx.fill();ctx.fillStyle='#aebcba';ctx.beginPath();ctx.moveTo(x-s*.13,y-s*.29);ctx.lineTo(x+s*.08,y-s*.34);ctx.lineTo(x+s*.23,y-s*.13);ctx.lineTo(x,y-s*.18);ctx.closePath();ctx.fill()}
function sky(){const phase=(tick%1200)/1200,night=Math.max(0,Math.min(1,(Math.cos(phase*Math.PI*2)+.05)*.78));let a=[101,181,203],b=[12,28,57];const mix=a.map((v,i)=>Math.round(v*(1-night)+b[i]*night));ctx.fillStyle=`rgb(${mix})`;ctx.fillRect(0,0,cw,ch);let sunX=cw*(.08+phase*.84),sunY=ch*(.17+Math.sin(phase*Math.PI*2)*.09);ctx.fillStyle=night>.55?'#e6f1ff':'#fff0ad';ctx.beginPath();ctx.arc(sunX,sunY,night>.55?14:23,0,Math.PI*2);ctx.fill();if(phase<.5){ctx.fillStyle='#ffffff16';for(let i=0;i<5;i++){let x=((i*239+tick*.08)%(cw+150))-70,y=ch*(.13+(i%3)*.075);ctx.beginPath();ctx.ellipse(x,y,42,8,0,0,Math.PI*2);ctx.ellipse(x+22,y-6,28,11,0,0,Math.PI*2);ctx.fill()}}return night}
function render(){let night=sky();let base=project(0,0).size;for(let sum=0;sum<W+H;sum++)for(let z=0;z<H;z++){let x=sum-z;if(x<0||x>=W)continue;const tile=tiles[z][x],p=block(x,z,Math.max(tile.h,0),tile.h<0?'#367f9b':tile.h>1?'#78b867':'#64a85e');if(tile.h<0){let water=project(x,z,.15);ctx.fillStyle='#3ca6bfaa';ctx.beginPath();ctx.ellipse(water.x,water.y+base*.18,base*.36,base*.17,0,0,Math.PI*2);ctx.fill();continue}if(tile.type==='tree'&&!tile.got)drawTree(p);if(tile.type==='stone'&&!tile.got)drawStone(p);if(hover&&hover.x===x&&hover.z===z){ctx.strokeStyle='#fff7b7';ctx.lineWidth=2;ctx.beginPath();ctx.moveTo(p.x,p.y);ctx.lineTo(p.x+base*.5,p.y+base*.25);ctx.lineTo(p.x,p.y+base*.5);ctx.lineTo(p.x-base*.5,p.y+base*.25);ctx.closePath();ctx.stroke()}if(built&&x===9&&z===8){ctx.fillStyle='#d9fbff';ctx.shadowColor='#8fffff';ctx.shadowBlur=18;ctx.fillRect(p.x-3,p.y-base*.65,6,base*.65);ctx.shadowBlur=0;}}
const pp=project(player.x,player.z,tiles[player.z][player.x].h+1);ctx.fillStyle='#f1c18a';ctx.beginPath();ctx.ellipse(pp.x,pp.y-base*.18,base*.12,base*.15,0,0,Math.PI*2);ctx.fill();ctx.fillStyle='#456b9a';ctx.fillRect(pp.x-base*.13,pp.y-base*.06,base*.26,base*.3);ctx.fillStyle='#243c64';ctx.fillRect(pp.x-base*.1,pp.y+base*.2,base*.08,base*.16);ctx.fillRect(pp.x+base*.03,pp.y+base*.2,base*.08,base*.16);if(night>.35){ctx.fillStyle=`rgba(6,11,34,${night*.4})`;ctx.fillRect(0,0,cw,ch)}requestAnimationFrame(render)}
function update(){document.querySelector('#wood').textContent=`${wood} / 6`;document.querySelector('#stone').textContent=`${stone} / 4`;document.querySelector('#beacon').textContent=built?'Built!':'Not built';document.querySelector('#objective').innerHTML=built?'Beacon raised! Your little island is home.':'Gather <b>'+Math.max(0,6-wood)+' wood</b> and <b>'+Math.max(0,4-stone)+' stone</b> to raise your beacon';let mins=Math.floor((tick%1200)/1200*24*60),hh=String(Math.floor(mins/60)).padStart(2,'0'),mm=String(mins%60).padStart(2,'0');document.querySelector('#time').textContent=`DAY ${String(1+Math.floor(tick/1200)).padStart(2,'0')} · ${hh}:${mm}`;document.querySelector('#weather').textContent=mins<360||mins>1080?'☾ Starlit night':'☀ Clear skies'}
function say(msg){const el=document.querySelector('#toast');el.textContent=msg;el.classList.add('show');clearTimeout(toastTimer);toastTimer=setTimeout(()=>el.classList.remove('show'),1500)}
function move(dx,dz){let x=Math.max(0,Math.min(W-1,player.x+dx)),z=Math.max(0,Math.min(H-1,player.z+dz));if(tiles[z][x].h<0){say('The water is too deep!');return}player.x=x;player.z=z;tick+=2;update()}
function gather(){let t=tiles[player.z][player.x];if(t.type==='tree'&&!t.got){t.got=true;wood+=2;say('+2 wood gathered')}else if(t.type==='stone'&&!t.got){t.got=true;stone+=2;say('+2 stone gathered')}else{let found=null;for(let dz=-1;dz<=1;dz++)for(let dx=-1;dx<=1;dx++){let x=player.x+dx,z=player.z+dz;if(x>=0&&z>=0&&x<W&&z<H&&['tree','stone'].includes(tiles[z][x].type)&&!tiles[z][x].got)found=tiles[z][x]}if(found){found.got=true;if(found.type==='tree'){wood+=2;say('+2 wood gathered')}else{stone+=2;say('+2 stone gathered')}}else say('Move beside a tree or stone')}tick+=5;update()}
function build(){if(built){say('Your beacon is already shining!');return}if(wood<6||stone<4){say('You need 6 wood and 4 stone');return}wood-=6;stone-=4;built=true;update();say('Beacon built — island complete!')}
addEventListener('keydown',e=>{let k=e.key.toLowerCase();if(['arrowup','arrowdown','arrowleft','arrowright',' '].includes(k))e.preventDefault();if(keys.has(k))return;keys.add(k);if(k==='w'||k==='arrowup')move(0,-1);if(k==='s'||k==='arrowdown')move(0,1);if(k==='a'||k==='arrowleft')move(-1,0);if(k==='d'||k==='arrowright')move(1,0);if(k==='b')build();if(k===' '||k==='e')gather()});addEventListener('keyup',e=>keys.delete(e.key.toLowerCase()));
function atPointer(e){const rect=canvas.getBoundingClientRect(),mx=e.clientX-rect.left-cw/2,my=e.clientY-rect.top-ch*.45;const size=Math.min(cw/(W+5),ch/(H+4))*1.12;let fx=mx/(size*.5),fz=my/(size*.25),x=Math.round((fx+fz)/2),z=Math.round((fz-fx)/2);return{x,z}}
canvas.addEventListener('pointermove',e=>{hover=atPointer(e)});canvas.addEventListener('pointerdown',e=>{let p=atPointer(e);if(p.x>=0&&p.z>=0&&p.x<W&&p.z<H){if(Math.abs(player.x-p.x)<=1&&Math.abs(player.z-p.z)<=1){player.x=p.x;player.z=p.z;gather()}else{hover=p;say('Walk close to gather')}}});document.querySelector('#gather').addEventListener('click',gather);document.querySelectorAll('[data-move]').forEach(b=>b.addEventListener('pointerdown',e=>{e.preventDefault();let d=b.dataset.move;if(d==='up')move(0,-1);if(d==='down')move(0,1);if(d==='left')move(-1,0);if(d==='right')move(1,0)}));setInterval(()=>{tick++;update()},1000);update();render()})();
</script></body></html>
HTML
fi

# Publish the absolute static directory for the deployment controller.
/usr/bin/time -p mkdir -p /home/runner/work/_temp/omgithub-web
/usr/bin/time -p node -e 'const fs=require("node:fs");const path=require("node:path");const project=process.cwd();const directory=path.resolve(project,"dist");fs.writeFileSync("/home/runner/work/_temp/omgithub-web/deployment-output.json",JSON.stringify({project,directory}))'

# Keep the static server in the foreground so the controller owns its lifecycle.
exec /usr/bin/time -p python3 -m http.server "$PORT" --bind 0.0.0.0 --directory "$BUILD_DIR"
