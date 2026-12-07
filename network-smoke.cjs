const {chromium}=require('playwright');
const assert=require('node:assert/strict');
(async()=>{const browser=await chromium.launch();try{
 const page=await browser.newPage({viewport:{width:1440,height:900}});
 const origin='http://127.0.0.1:8080';const errors=[];
 page.on('pageerror',e=>errors.push(e.message));
 await page.route('**/*',r=>new URL(r.request().url()).origin===origin?r.continue():r.abort());
 await page.goto(origin+'/',{waitUntil:'domcontentloaded'});await page.waitForFunction(()=>window.__erReady===true,{},{timeout:30000});
 assert.equal(await page.evaluate(()=>typeof L),'object');
 assert.ok(await page.evaluate(()=>getComputedStyle(document.querySelector('.section-card')).backgroundColor!=='rgba(0, 0, 0, 0)'));
 const info=await page.evaluate(()=>fetch('/api/local-info').then(r=>r.json()));assert.equal(info.localAssets,true);
 await page.locator('#er-network-check').click();await page.waitForFunction(()=>document.getElementById('er-network-badge').textContent.includes('Servidor disponible'));
 await page.locator('#er-network-band').selectOption('5');assert.equal(await page.locator('#er-network-ssid').innerText(),'ECORESCUE-OPERACIONES-5');
 await page.locator('#er-network-room').click();await page.waitForFunction(()=>window.ERLive.enabled);
 await page.locator('#tab-camera-btn').click();await page.locator('#er-cam-remote-refresh').click();
 await page.waitForFunction(()=>document.getElementById('er-camera-status').textContent.includes('Sin cámaras activas'));
 await page.screenshot({path:'ecorescue-network.png'});assert.deepEqual(errors,[]);
 console.log('PASS: local UI without external Internet, station diagnostic, band selection, room activation and camera discovery');
 }finally{await browser.close();}})().catch(e=>{console.error(e);process.exitCode=1;});
