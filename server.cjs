'use strict';
const http=require('node:http'),fs=require('node:fs'),path=require('node:path'),crypto=require('node:crypto');
const {createRooms}=require('./rooms.cjs');
const rooms=createRooms({random:n=>crypto.randomBytes(n).toString('hex'),hash:t=>crypto.createHash('sha256').update(t).digest('hex')});
const limits=new Map();
function allow(req,pathname){const key=(req.socket.remoteAddress||'unknown')+':'+(pathname==='/api/rooms'?'create':'api');const n=Date.now(), old=limits.get(key);if(limits.size>10000)for(const [k,v] of limits)if(n-v.start>60000)limits.delete(k);const v=old&&n-old.start<60000?old:{start:n,count:0};v.count++;limits.set(key,v);return v.count<=(pathname==='/api/rooms'?20:1800);}
function send(res,status,data){res.writeHead(status,{'Content-Type':'application/json; charset=utf-8','Cache-Control':'no-store','X-Content-Type-Options':'nosniff','Referrer-Policy':'no-referrer'});res.end(JSON.stringify(data));}
const localAssets=['app.css','leaflet.css','leaflet.js','images/marker-icon.png','images/marker-icon-2x.png','images/marker-shadow.png','images/layers.png','images/layers-2x.png'];
const localReady=localAssets.every(f=>fs.existsSync(path.join(__dirname,'vendor',f)));
const assets={'/':'index.html','/index.html':'index.html','/logo.png':'logo ecopiensa  traspaewncia.png','/logo ecopiensa  traspaewncia.png':'logo ecopiensa  traspaewncia.png','/live.js':'live.js'};
const handler=async(req,res)=>{
 try{
 const url=new URL(req.url,'http://localhost'),p=decodeURIComponent(url.pathname);
 if(!p.startsWith('/api/')){
  const relative=p.startsWith('/vendor/')?p.slice(8):'';const file=assets[p]||(localReady&&localAssets.includes(relative)?'vendor/'+relative:null);if(!file||req.method!=='GET')return send(res,404,{error:'not_found'});
  const type=file.endsWith('.png')?'image/png':file.endsWith('.js')?'text/javascript; charset=utf-8':file.endsWith('.css')?'text/css; charset=utf-8':'text/html; charset=utf-8';
  res.writeHead(200,{'Content-Type':type,'Cache-Control':'no-store','X-Content-Type-Options':'nosniff','Referrer-Policy':'strict-origin-when-cross-origin','Permissions-Policy':'geolocation=(self), camera=(self), microphone=()','X-Frame-Options':'DENY'});
  if(file==='index.html'&&localReady){let html=fs.readFileSync(path.join(__dirname,file),'utf8');html=html.replace('<script src="https://cdn.tailwindcss.com"></script>','<link rel="stylesheet" href="./vendor/app.css">').replace(/<link href="https:\/\/fonts\.googleapis\.com[^>]+>/,'').replace(/https:\/\/unpkg\.com\/leaflet@1\.9\.4\/dist\//g,'./vendor/').replace(/<script>\s*tailwind\.config = \{[\s\S]*?<\/script>/,'');return res.end(html);}
  return fs.createReadStream(path.join(__dirname,file)).pipe(res);
 }
 if(p==='/api/local-info'&&req.method==='GET')return send(res,200,{ok:true,localAssets:localReady,configured:!!process.env.ECORESCUE_SSID,ssid:process.env.ECORESCUE_SSID||null});
 if(!allow(req,p))return send(res,429,{error:'rate_limited'});
 if(req.headers.origin&&new URL(req.headers.origin).host!==req.headers.host)return send(res,403,{error:'origin'});
 let b={};if(req.method==='POST'){if(!String(req.headers['content-type']||'').startsWith('application/json'))return send(res,415,{error:'content_type'});let raw='';for await(const chunk of req){raw+=chunk;if(raw.length>(p.endsWith('/camera-frame')?105000:8192))return send(res,413,{error:'too_large'});}b=JSON.parse(raw||'{}');if(!b||typeof b!=='object'||Array.isArray(b))return send(res,400,{error:'invalid_body'});}
 const t=String(req.headers.authorization||'').replace(/^Bearer /,'');return send(res,200,rooms.route(req.method,p,t,b));
 }catch(e){return send(res,e.status||400,{error:e.status?e.message:'bad_request'});}
};
const tlsKey=process.env.ECORESCUE_TLS_KEY,tlsCert=process.env.ECORESCUE_TLS_CERT;if(Boolean(tlsKey)!==Boolean(tlsCert))throw Error('Both TLS key and certificate are required');
const server=tlsKey?require('node:https').createServer({key:fs.readFileSync(tlsKey),cert:fs.readFileSync(tlsCert)},handler):http.createServer(handler);
if(require.main===module)server.listen(Number(process.env.PORT)||8080,process.env.ECORESCUE_BIND||'0.0.0.0',()=>console.log('ECORESCUE listening'));
module.exports=server;