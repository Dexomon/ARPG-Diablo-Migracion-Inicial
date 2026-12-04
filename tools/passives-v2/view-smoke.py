"""Recorridos del laboratorio y medición con Chromium. Usar partidas en memoria."""
import json
import os
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Thread
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[2]
server = ThreadingHTTPServer(('127.0.0.1', 0), partial(SimpleHTTPRequestHandler, directory=root))
Thread(target=server.serve_forever, daemon=True).start()
url = f'http://127.0.0.1:{server.server_port}/atlas-lab/'
try:
    with sync_playwright() as pw:
        browser = pw.chromium.launch(executable_path=os.getenv('CHROMIUM_PATH', '/usr/bin/chromium'),
                                     args=['--enable-precise-memory-info'])
        for mobile in [False, True]:
            page = browser.new_page(viewport={'width':390 if mobile else 1440,'height':844 if mobile else 900},
                                    is_mobile=mobile,has_touch=mobile)
            errors = []
            page.on('pageerror', lambda e: errors.append(str(e)))
            page.goto(url)
            page.wait_for_function("document.querySelector('#map').dataset.visible>0")
            loc = lambda id: page.locator('#'+id)
            loc('q').fill('empunadura')
            assert loc('results').locator('option').count() == 1
            loc('results').select_option('hierro-1')
            assert loc('spent').inner_text() == '0'
            loc('plan').click()
            loc('buy').click()
            assert loc('spent').inner_text() == '1'
            loc('export').click()
            raw = loc('json').input_value()
            loc('refund').click()
            assert loc('spent').inner_text() == '0'
            loc('import').click()
            assert loc('spent').inner_text() == '1'
            loc('cls').select_option('monje')
            page.wait_for_function("document.querySelector('#identity').textContent.endsWith('/monje')")
            loc('json').fill(raw)
            loc('import').click()
            assert 'autorización' in loc('message').inner_text()
            loc('cls').select_option('guerrero')
            page.wait_for_function("document.querySelector('#spent').textContent==='1'")
            for _ in range(10):
                loc('grant').click()
            def buy(slot):
                loc('results').select_option('hierro-'+str(slot))
                loc('buy').click()
            for slot in [2,3,7,8,9,10,11]:
                buy(slot)
            loc('choice').select_option('precisión')
            loc('apply').click()
            loc('results').select_option('hierro-10')
            loc('choice').select_option('Ámbar de ensayo')
            loc('apply').click()
            loc('export').click()
            saved = json.loads(loc('json').input_value())
            assert saved['masteries'] == [['hierro-11','precisión']]
            assert saved['jewels'] == [['hierro-10','Ámbar de ensayo']]
            loc('reset').click()
            assert loc('spent').inner_text() == '0'
            loc('kind').select_option('notable')
            loc('region').select_option('1')
            loc('owner').select_option('guerrero')
            assert loc('results').locator('option').count()==2
            loc('state').select_option('disponible')
            assert loc('results').locator('option').count()==0
            pilot_heap = page.evaluate('performance.memory.usedJSHeapSize')
            loc('mode').select_option('stress')
            page.wait_for_function("document.querySelector('#results').options.length===1687")
            loc('json').fill(raw)
            loc('import').click()
            assert 'incompatible' in loc('message').inner_text()
            loc('fit').click()
            page.wait_for_function("document.querySelector('#map').dataset.visible==='1687'")
            assert page.evaluate('document.documentElement.scrollWidth<=innerWidth')
            loc('map').scroll_into_view_if_needed()
            box = loc('map').bounding_box()
            x,y = box['x']+box['width']/2, box['y']+box['height']/2
            if mobile:
                cdp = page.context.new_cdp_session(page)
                for typ,delta in [('touchStart',20),('touchMove',50),('touchMove',100),('touchEnd',0)]:
                    points = [{'x':x-delta,'y':y,'id':1},{'x':x+delta,'y':y,'id':2}] if delta else []
                    cdp.send('Input.dispatchTouchEvent',{'type':typ,'touchPoints':points})
            else:
                page.mouse.move(x,y)
                page.mouse.wheel(0,-200)
                page.mouse.down();page.mouse.move(x+60,y+20,steps=6);page.mouse.up()
            page.wait_for_function("Number(document.querySelector('#map').dataset.visible)<1687")
            assert loc('spent').inner_text()=='0'
            loc('fit').click()
            metrics=page.evaluate("""async()=>{const canvas=document.querySelector('#map'),frames=[],latency=[];
              const tick=()=>new Promise(requestAnimationFrame);
              let start=await tick();
              for(let i=0;i<75;i++){
                const t=performance.now();
                canvas.dispatchEvent(new KeyboardEvent('keydown',{key:i%2?'ArrowLeft':'ArrowRight'}));
                const end=await tick();
                if(i>=15){frames.push(end-start);latency.push(performance.now()-t)}
                start=end;
              }
              const sorted=frames.slice().sort((a,b)=>a-b);
              latency.sort((a,b)=>a-b);
              return {fps:1000*frames.length/frames.reduce((a,b)=>a+b),medianMs:sorted[29],
                p95Ms:sorted[56],eventToFrameP95Ms:latency[56],heapBytes:performance.memory.usedJSHeapSize}
            }""")
            metrics['selectionP95Ms']=page.evaluate("""async()=>{const samples=[],list=document.querySelector('#results');
              for(let i=0;i<40;i++){
                await new Promise(requestAnimationFrame);
                const start=performance.now();
                list.value='s'+(600+i*9);list.dispatchEvent(new Event('change'));
                await new Promise(requestAnimationFrame);
                if(i>=10)samples.push(performance.now()-start);
              }return samples.sort((a,b)=>a-b)[28]}""")
            # PAS-03A: catálogo de diseño separado del piloto y del estrés.
            loc('mode').select_option('classes')
            page.wait_for_function("document.querySelector('#results').options.length===427")
            loc('fit').click()
            page.wait_for_function("document.querySelector('#map').dataset.visible==='427'")
            loc('owner').select_option('nigromante')
            loc('kind').select_option('menor')
            assert loc('results').locator('option').count()==36
            loc('q').fill('vida de invocacion')
            loc('results').select_option('disc-vinculos-custodia-1')
            assert 'vida de invocación' in loc('effect').inner_text().lower()
            assert 'Sin efecto para guerrero' in loc('compatibility').inner_text()
            assert loc('spent').inner_text()=='0'
            for id in ['owner','kind','q']:
                if id=='q': loc(id).fill('')
                else: loc(id).select_option('')
            loc('results').select_option('disc-hierro-peso-1')
            loc('plan').click()
            assert loc('spent').inner_text()=='0'
            loc('buy').click()
            assert loc('spent').inner_text()=='1'
            loc('export').click()
            extended=loc('json').input_value()
            assert json.loads(extended)['atlas'].startswith('atlas-disciplinas-03a/')
            loc('refund').click()
            loc('import').click()
            assert loc('spent').inner_text()=='1'
            loc('json').fill(raw)
            loc('import').click()
            assert 'incompatible' in loc('message').inner_text()
            loc('cls').select_option('nigromante')
            page.wait_for_function("document.querySelector('#identity').textContent.endsWith('/nigromante')")
            loc('results').select_option('disc-vinculos-custodia-1')
            assert 'Compatible: nigromante' in loc('compatibility').inner_text()
            assert loc('spent').inner_text()=='0'
            loc('cls').select_option('guerrero')
            page.wait_for_function("document.querySelector('#spent').textContent==='1'")
            assert page.evaluate('document.documentElement.scrollWidth<=innerWidth')
            if os.getenv('ATLAS_SCREENSHOTS'):
                loc('mode').select_option('pilot');loc('fit').click()
                page.screenshot(path=f'/tmp/atlas-{mobile}.png',full_page=True)
            print(json.dumps({'browser':browser.version,'mobile':mobile,'pilotHeap':pilot_heap,**metrics}),flush=True)
            assert not errors,errors
            assert page.evaluate('localStorage.length===0')
            page.close()
        browser.close()
finally:
    server.shutdown();server.server_close()
