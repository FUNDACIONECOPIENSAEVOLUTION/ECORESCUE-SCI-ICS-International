const {chromium}=require('playwright');
const assert=require('node:assert/strict');
const fs=require('node:fs');
(async()=>{
 const browser=await chromium.launch({headless:true});
 const page=await browser.newPage({viewport:{width:1440,height:900},acceptDownloads:true});
 const errors=[],tileResponses=[],tileRequests=[];page.on('pageerror',e=>errors.push(e.message));page.on('response',r=>{if(/^https:\/\/tile\.openstreetmap\.org\//.test(r.url()))tileResponses.push(r.status());});page.on('request',r=>{if(/^https:\/\/tile\.openstreetmap\.org\//.test(r.url()))tileRequests.push(r.allHeaders());});
 try{
 await page.goto('http://127.0.0.1:8080/',{waitUntil:'domcontentloaded'});
 await page.waitForFunction(()=>window.__erReady===true,{},{timeout:30000});
 assert.match(await page.locator('#room-id-display').innerText(),/^ER-/);
 assert.equal(await page.locator('#app-health').getAttribute('data-state'),'ready');
 assert.equal(await page.locator('#tab-map-btn').getAttribute('aria-selected'),'true');
 await page.waitForSelector('#mapid.leaflet-container',{timeout:20000});
 await page.waitForSelector('#map-tile-status[data-state="ready"]',{timeout:30000});
 assert.ok(tileResponses.length>0,'No real OSM response');assert.ok(tileResponses.every(n=>n===200||n===304),'OSM HTTP error: '+tileResponses.join(','));const headers=await Promise.all(tileRequests);assert.ok(headers.length&&headers.every(h=>h.referer&&h.referer.startsWith('http://127.0.0.1:8080/')),'Missing valid page referrer');
 await page.screenshot({path:'ecorescue-map.png'});
 await page.locator('#resource-search').fill('ambulancia');assert.equal(await page.locator('.resource-item:visible').count(),1);await page.locator('#resource-search').fill('');
 await page.locator('#tab-canvas-btn').click();assert.equal(await page.locator('#tab-canvas-btn').getAttribute('aria-selected'),'true');
 const initial=await page.locator('.objective-item').count();await page.getByRole('button',{name:'+ Objetivo',exact:true}).click();assert.equal(await page.locator('.objective-item').count(),initial+1);
 await page.locator('#org-name').fill('TEST ORGANIZATION');
 await page.locator('.resource-item[data-type="PC"]').click();const canvas=page.locator('#drawing-canvas');await canvas.scrollIntoViewIfNeeded();await canvas.click({position:{x:100,y:100}});
 const png=Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a5HkAAAAASUVORK5CYII=','base64');
 const [chooser]=await Promise.all([page.waitForEvent('filechooser'),page.locator('#quick-map-upload-btn').click()]);await chooser.setFiles({name:'test.png',mimeType:'image/png',buffer:png});
 await page.waitForTimeout(350);
 const [download]=await Promise.all([page.waitForEvent('download'),page.locator('#btn-export-json').click()]);const path=await download.path();const data=JSON.parse(fs.readFileSync(path,'utf8'));assert.equal(data.organization['org-name'],'TEST ORGANIZATION');assert.ok(data.canvas.objects.some(o=>o.type==='PC'));assert.ok(data.canvas.bgUrl.startsWith('data:image/png'));
 await page.locator('#lang-en').click();assert.equal(await page.locator('html').getAttribute('lang'),'en');
 await page.screenshot({path:'ecorescue-desktop.png',fullPage:true});
 const mobile=await browser.newPage({viewport:{width:390,height:844},isMobile:true,deviceScaleFactor:2,hasTouch:true});await mobile.goto('http://127.0.0.1:8080/',{waitUntil:'domcontentloaded'});await mobile.waitForFunction(()=>window.__erReady===true,{},{timeout:30000});await mobile.locator('#toggle-library').click();assert.equal(await mobile.locator('#toggle-library').getAttribute('aria-expanded'),'true');await mobile.screenshot({path:'ecorescue-mobile.png',fullPage:true});await mobile.close();
 const blocked=await browser.newPage({viewport:{width:1000,height:700}});await blocked.route('https://tile.openstreetmap.org/**',route=>route.fulfill({status:403,contentType:'text/plain',body:'Access blocked'}));await blocked.goto('http://127.0.0.1:8080/',{waitUntil:'domcontentloaded'});await blocked.waitForSelector('#map-tile-status[data-state="error"]',{timeout:30000});assert.ok(await blocked.locator('#map-retry').isVisible());await blocked.close();
 assert.deepEqual(errors,[]);
 console.log('PASS: fresh startup, map tiles, local canvas, resources, image chooser, incident JSON, bilingual interface, mobile sidebar');
 }finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});