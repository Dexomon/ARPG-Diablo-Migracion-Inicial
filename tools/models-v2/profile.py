"""Muestra comparativa en el Refugio y autoataque real contra un objetivo colocado en f0."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from threading import Thread
from playwright.sync_api import sync_playwright
from statistics import median,quantiles
import os
from pathlib import Path
server=ThreadingHTTPServer(('127.0.0.1',0),partial(SimpleHTTPRequestHandler,directory=Path(__file__).resolve().parents[2]))
Thread(target=server.serve_forever,daemon=True).start()
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.environ.get('CHROMIUM_PATH','/usr/bin/chromium'),args=['--use-angle=swiftshader','--enable-unsafe-swiftshader'])
 for query in ['', '?models=1','?loot2=1&models=1']:
  page=b.new_page(viewport={'width':1024,'height':768})
  errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
  if three := os.environ.get('THREE_R128_PATH'):
   page.route('**/three.min.js',lambda r:r.fulfill(path=three,content_type='text/javascript'))
  page.goto(f'http://127.0.0.1:{server.server_port}/'+query)
  page.wait_for_function("window.__arpgThreeState==='ready' && !!PL?.g")
  page.locator('#ov [data-a="close"]').click()
  page.locator('#ov .bx p[style*="italic"]').wait_for()
  page.locator('#ov [data-a="close"]').click()
  page.wait_for_function('!PAUSE && C.on')
  sample=page.evaluate("""async()=>{let last;const d=[];for(let i=0;i<40;i++){
   const now=await new Promise(requestAnimationFrame);if(i>=10)d.push(now-last);last=now}
   return {dt:d,calls:R3.info.render.calls,tri:R3.info.render.triangles,geo:R3.info.memory.geometries}}""")
  dt=sample.pop('dt');print(query or 'classic',sample,'p50/p95 ms',round(median(dt),1),round(quantiles(dt,n=20,method='inclusive')[18],1),flush=True)
  result=page.evaluate("""()=>{startWorld('f0');const target=E.find(e=>!e.dead);target.x=C.x+18;target.y=C.y;C.lock=target;
   const before=target.hp;C.at=0;step(.01);const hit=target.hp<before||target.dead;C.rc=0;roll();sync3();
   return [hit,C.rc>0,!!PL.g.userData.articulated,!!R3]}""")
  assert result==[True,True,bool(query),True],result
  assert not errors,errors
  page.close()
 b.close()
server.shutdown()
