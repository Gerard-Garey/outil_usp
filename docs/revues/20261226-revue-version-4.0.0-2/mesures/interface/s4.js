const {idle,onglet,radio,calc,CAP}=require('./aide.js');const {chromium}=require('playwright');const {execSync}=require('child_process');const v='2.11.1';
(async()=>{const b=await chromium.launch();const c=await b.newContext({viewport:{width:1280,height:900}});const p=await c.newPage();
 await p.route('**/plotly-latest.min.js',r=>r.fulfill({path:'../plotlyjs2111/package/plotly.min.js',contentType:'application/javascript'}));
 await p.goto('http://127.0.0.1:17431/');await p.waitForSelector('#x_1');await p.waitForTimeout(700);
 await radio(p,'nature_donnees','brutes');await p.fill('#date_reference','2026-12-31');await p.fill('#B','199');await p.keyboard.press('Tab');await idle(p);
 await calc(p);await onglet(p,'Graphiques');await p.locator('#onglets_graphiques a',{hasText:'Surface objectif'}).click();await p.waitForSelector('#g_surface .gl-container canvas');await p.waitForTimeout(3000);
 const out={};
 for(const w of []){await p.setViewportSize({width:w,height:900});await p.waitForTimeout(2500);await p.locator('#g_surface').screenshot({path:CAP+`22_surface_${w}.png`});out[w]=await p.evaluate(()=>{const g=document.querySelector('#g_surface');return [g.offsetWidth,g.offsetHeight,g.querySelector('canvas').getBoundingClientRect().left-g.getBoundingClientRect().left]});}
 await p.setViewportSize({width:1280,height:900});await p.waitForTimeout(2500);
 const cam=()=>p.evaluate(()=>{const s=document.querySelector('#g_surface')._fullLayout.scene;const a=s.camera.eye,e=s._scene.getCamera().eye;return [a,e].map(o=>[o.x,o.y,o.z].map(z=>+z.toFixed(3)))});
 await p.locator('#g_surface').scrollIntoViewIfNeeded();const q=await p.locator('#g_surface .gl-container canvas').first().boundingBox();
 out.q=q;out.cam0=await cam();
 const X=q.x+q.width*0.4,Y=q.y+q.height*0.45;await p.mouse.move(X,Y);await p.waitForTimeout(200);await p.mouse.down();await p.waitForTimeout(100);
 for(let i=1;i<=25;i++){await p.mouse.move(X+i*8,Y-i*3);await p.waitForTimeout(40);}
 out.pendant=await cam();for(let i=1;i<=10;i++){await p.mouse.move(X+200+i*25,Y-75-i*5);await p.waitForTimeout(40);}
 await p.mouse.up();await p.waitForTimeout(300);out.relache=await cam();await p.waitForTimeout(3000);out.apres=await cam();
 await p.locator('#g_surface').screenshot({path:CAP+'22_surface_rotation_ecran.png'});
 await p.pdf({path:'../sortie/rot.pdf',format:'A4'});execSync(`pdftoppm -r 90 -png ../sortie/rot.pdf ${CAP}22_surface_rotation_impr`);
 console.log(JSON.stringify(out));await b.close();})().catch(e=>{console.error(e);process.exit(1)});
