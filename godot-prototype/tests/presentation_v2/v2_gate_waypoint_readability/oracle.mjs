import assert from 'node:assert/strict';
const status=(known,allowed)=>known?(allowed?'access_confirmed':'unavailable'):'frontier';
for(const known of [false,true])for(const allowed of [false,true])for(const near of [false,true]){assert.equal(status(known,allowed)==='access_confirmed',known&&allowed);assert.equal(status(known,allowed)==='frontier',!known);assert.equal(typeof near,'boolean');}console.log('092D 24 reference checks');
