(()=>{"use strict";
const T=(es,en)=>document.documentElement.lang==='en'?en:es;
const q=new URLSearchParams(location.search),frag=new URLSearchParams(location.hash.slice(1)),tracker=q.get('tracker')==='true';
let room=q.get('incident')||'',token=tracker?frag.get('access')||'':'';
try{if(tracker){if(token)sessionStorage.setItem('er.unit.'+room,token);else token=sessionStorage.getItem('er.unit.'+room)||'';if(frag.has('access')){const u=new URL(location.href);u.hash='';history.replaceState(null,'',u);}}else token=sessionStorage.getItem('er.admin.'+room)||'';}catch(e){}
async function api(path,method='GET',data,auth=token){const response=await fetch(new URL('api/'+path,document.baseURI),{method,headers:{...(auth?{Authorization:'Bearer '+auth}:{}),...(data?{'Content-Type':'application/json'}:{})},...(data?{body:JSON.stringify(data)}:{}),cache:'no-store',signal:AbortSignal.timeout(7000)});if(!response.ok)throw Error('HTTP '+response.status);return response.json();}
let last=0,active=true,ready=false,positions=[],polling=false;
async function health(){try{ready=(await api('health')).ok===true;}catch(e){ready=false;}return ready;}
function setStatus(s){const el=document.getElementById('map-connection-status');if(el){el.classList.remove('hidden');el.textContent=s;}}
async function create(){if(!(await health())){setStatus(T('Servidor no disponible: modo manual','Server unavailable: manual mode'));return;}
 if(token&&room.startsWith('ER-')&&room.length===35){try{await api('rooms/'+room+'/positions');return;}catch(e){token='';}}
 const r=await api('rooms','POST',{});room=r.id;token=r.token;try{sessionStorage.setItem('er.admin.'+room,token);}catch(e){}
 const u=new URL(location.href);u.searchParams.set('incident',room);history.replaceState(null,'',u);window.currentSessionId=room;document.getElementById('room-id-display').textContent=room;await poll();}
async function invite(name){if(!token||!ready)throw Error('offline');const r=await api('rooms/'+room+'/invite','POST',{name});const u=new URL(location.href);u.search='';u.hash='';u.searchParams.set('tracker','true');u.searchParams.set('name',name);u.searchParams.set('incident',room);u.searchParams.set('lang',document.documentElement.lang);u.hash=new URLSearchParams({access:r.token}).toString();return u.toString();}
async function publish(lat,lng,accuracy){if(!token||!active)return false;if(Date.now()-last<3000)return null;last=Date.now();try{await api('rooms/'+room+'/positions','POST',{lat,lng,accuracy});return true;}catch(e){return false;}}
async function stop(){active=false;if(token)try{await api('rooms/'+room+'/stop','POST',{});}catch(e){}}
async function revoke(id){await api('rooms/'+room+'/revoke','POST',{id});await poll();}
async function close(){if(token&&ready)await api('rooms/'+room,'DELETE');token='';positions=[];}
async function poll(){if(polling||!token)return;polling=true;try{positions=(await api('rooms/'+room+'/positions')).units;setStatus(T('GPS conectado · actualización automática','GPS connected · automatic updates'));window.erRenderPositions?.(positions);}catch(e){positions=[];setStatus(T('GPS sin conexión · use modo manual','GPS offline · use manual mode'));window.erRenderPositions?.(positions);}finally{polling=false;}}
window.ERLive={create,invite,publish,stop,revoke,close,health,get enabled(){return !!token&&ready},get positions(){return positions}};
document.addEventListener('DOMContentLoaded',async()=>{if(tracker){await health();return;}const btn=document.getElementById('enable-live');btn.onclick=async()=>{btn.disabled=true;try{await create();if(token&&ready){btn.textContent=T('GPS conectado','GPS connected');await poll();}}catch(e){setStatus(T('No se pudo abrir sala GPS','Could not open GPS room'));}finally{btn.disabled=false;}};if(token&&await health())await poll();setInterval(()=>{if(token&&ready)poll();},4000);});
})();