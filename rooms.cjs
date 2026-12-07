'use strict';
function createRooms({random,hash,now=Date.now}){
 const rooms=new Map(), TTL=86400000, FRESH=180000, INVITE_TTL=1800000;
 function clean(){for(const [id,r] of rooms)if(now()-r.touched>TTL)rooms.delete(id);else for(const u of r.units.values())if(u.frame&&now()-u.frame.at>=20000)delete u.frame;}
 const err=(status,message)=>{throw Object.assign(new Error(message),{status});};
 function room(id){const r=rooms.get(id);if(!r)err(404,'room_not_found');return r;}
 function admin(r,t){if(!t||hash(t)!==r.admin)err(403,'forbidden');}
 function unit(r,t){const u=t&&r.units.get(hash(t));if(!u||u.revoked)err(403,'forbidden');return u;}
 function route(method,path,t,b={}){
  clean();
  if(method==='GET'&&path==='/api/health')return {ok:true,version:1};
  if(method==='POST'&&path==='/api/rooms'){
   if(rooms.size>=200)err(429,'capacity');
   const id='ER-'+random(16), token=random(32);
   rooms.set(id,{admin:hash(token),units:new Map(),invites:new Map(),touched:now()});return {id,token};
  }
  const m=path.match(/^\/api\/rooms\/(ER-[a-f0-9]{32})(?:\/(invite|claim|positions|stop|revoke|participants|status|camera-frame|camera-list|camera-read|camera-stop))?$/);
  if(!m)err(404,'not_found');const r=room(m[1]),op=m[2];
  if(method==='POST'&&op==='invite'){
   admin(r,t);const name=typeof b.name==='string'?b.name.trim():'';
   if(!name||name.length>100)err(400,'invalid_name');
   if(r.units.size+r.invites.size>=400)err(429,'capacity');
   const token=random(32),id=random(12);r.invites.set(hash(token),{id,name,expires:now()+INVITE_TTL});r.touched=now();return {id,token,expires:now()+INVITE_TTL};
  }
  if(method==='POST'&&op==='claim'){
   if(!t)err(403,'invalid_invite');const key=hash(t),invite=r.invites.get(key);
   if(!invite||invite.expires<now())err(403,'invite_used_or_expired');
   if(r.units.size>=200)err(429,'capacity');
   r.invites.delete(key);const session=random(32);
   r.units.set(hash(session),{id:invite.id,name:invite.name,revoked:false,position:null,status:'preoperational',lastSeen:now()});r.touched=now();
   return {id:invite.id,name:invite.name,token:session};
  }
  if(method==='GET'&&op==='participants'){
   admin(r,t);return {units:[...r.units.values()].filter(u=>!u.revoked).map(u=>({id:u.id,name:u.name,status:u.status,lastSeen:u.lastSeen,position:u.position})),pending:[...r.invites.values()].filter(u=>u.expires>=now()).map(u=>({id:u.id,name:u.name,expires:u.expires}))};
  }
  if(method==='POST'&&op==='status'){
   const u=unit(r,t);if(!['preoperational','active','rest','support','transit','offduty','sos'].includes(b.status))err(400,'invalid_status');
   u.status=b.status;u.lastSeen=now();r.touched=now();return {ok:true};
  }
  if(method==='POST'&&op==='camera-frame'){
   const u=unit(r,t);const image=b.image;
   if(typeof image!=='string'||image.length>100000||!/^data:image\/jpeg;base64,\/9j\/[A-Za-z0-9+/=]+$/.test(image))err(400,'invalid_frame');
   if(u.frame&&now()-u.frame.at<1200)err(429,'camera_rate');
   if(!u.frame){let count=0;for(const rr of rooms.values())for(const uu of rr.units.values())if(uu.frame&&now()-uu.frame.at<20000)count++;if(count>=64)err(429,'camera_capacity');}
   u.frame={image,at:now()};u.lastSeen=now();r.touched=now();return {ok:true};
  }
  if(method==='POST'&&op==='camera-stop'){const u=unit(r,t);delete u.frame;return {ok:true};}
  if(method==='GET'&&op==='camera-list'){admin(r,t);return {cameras:[...r.units.values()].filter(u=>!u.revoked&&u.frame&&now()-u.frame.at<20000).map(u=>({id:u.id,name:u.name,at:u.frame.at}))};}
  if(method==='POST'&&op==='camera-read'){admin(r,t);const u=[...r.units.values()].find(u=>u.id===b.id&&!u.revoked);if(!u?.frame||now()-u.frame.at>=20000)err(404,'camera_offline');return {id:u.id,name:u.name,...u.frame};}
  if(method==='POST'&&op==='positions'){
   const u=unit(r,t);if(!Number.isFinite(b.lat)||!Number.isFinite(b.lng)||Math.abs(b.lat)>90||Math.abs(b.lng)>180||!Number.isFinite(b.accuracy)||b.accuracy<0||b.accuracy>100000)err(400,'invalid_position');
   u.position={lat:b.lat,lng:b.lng,accuracy:b.accuracy,timestamp:now()};u.lastSeen=now();r.touched=now();return {ok:true};
  }
  if(method==='GET'&&op==='positions'){
   admin(r,t);return {units:[...r.units.values()].filter(u=>!u.revoked&&u.position&&now()-u.position.timestamp<=FRESH).map(u=>({id:u.id,name:u.name,...u.position}))};
  }
  if(method==='POST'&&op==='stop'){const u=unit(r,t);u.position=null;return {ok:true};}
  if(method==='POST'&&op==='revoke'){admin(r,t);const u=[...r.units.values()].find(u=>u.id===b.id);if(u){u.revoked=true;u.position=null;delete u.frame;return {ok:true};}for(const [key,v] of r.invites)if(v.id===b.id){r.invites.delete(key);return {ok:true};}err(404,'unit_not_found');}
  if(method==='DELETE'&&!op){admin(r,t);rooms.delete(m[1]);return {ok:true};}
  err(404,'not_found');
 }
 return {route};
}
module.exports={createRooms};