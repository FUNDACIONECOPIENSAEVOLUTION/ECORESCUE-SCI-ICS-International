'use strict';
const test=require('node:test'),assert=require('node:assert/strict'),crypto=require('node:crypto');
const {createRooms}=require('./rooms.cjs');
test('isolated rooms, authenticated GPS, expiration and revocation',()=>{
 let time=100000;const {route}=createRooms({random:n=>crypto.randomBytes(n).toString('hex'),hash:t=>crypto.createHash('sha256').update(t).digest('hex'),now:()=>time});
 const a=route('POST','/api/rooms'),b=route('POST','/api/rooms'),base='/api/rooms/'+a.id,other='/api/rooms/'+b.id;
 const u=route('POST',base+'/invite',a.token,{name:'ALFA'});
 assert.throws(()=>route('GET',base+'/positions',u.token),{status:403});
 assert.throws(()=>route('GET',other+'/positions',a.token),{status:403});
 assert.throws(()=>route('POST',other+'/positions',u.token,{lat:1,lng:2,accuracy:3}),{status:403});
 assert.throws(()=>route('POST',base+'/positions',u.token,{lat:91,lng:2,accuracy:3}),{status:400});
 route('POST',base+'/positions',u.token,{lat:1,lng:2,accuracy:3});
 assert.equal(route('GET',base+'/positions',a.token).units[0].name,'ALFA');
 time+=180001;assert.equal(route('GET',base+'/positions',a.token).units.length,0);
 route('POST',base+'/positions',u.token,{lat:1,lng:2,accuracy:3});route('POST',base+'/stop',u.token);
 assert.equal(route('GET',base+'/positions',a.token).units.length,0);
 route('POST',base+'/revoke',a.token,{id:u.id});assert.throws(()=>route('POST',base+'/positions',u.token,{lat:1,lng:2,accuracy:3}),{status:403});
 route('DELETE',base,a.token);assert.throws(()=>route('GET',base+'/positions',a.token),{status:404});
});