"""Smoke PC/móvil de taller y juego real. Opcional: CHROMIUM_PATH, THREE_R128_PATH."""
import os
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Thread
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[2]
server = ThreadingHTTPServer(('127.0.0.1', 0), partial(SimpleHTTPRequestHandler, directory=root))
Thread(target=server.serve_forever, daemon=True).start()
url = f'http://127.0.0.1:{server.server_port}/'
try:
    with sync_playwright() as pw:
        browser = pw.chromium.launch(executable_path=os.environ.get('CHROMIUM_PATH', '/usr/bin/chromium'),
                                     args=['--use-angle=swiftshader', '--enable-unsafe-swiftshader'])
        for width,height in [(1280,800),(390,844)]:
            ctx=browser.new_context(viewport={'width':width,'height':height}, is_mobile=width<500, has_touch=width<500)
            if three:=os.environ.get('THREE_R128_PATH'):
                ctx.route('**/three.min.js',lambda r:r.fulfill(path=three,content_type='text/javascript'))
            page=ctx.new_page();errors=[]
            page.on('pageerror',lambda e:errors.append(str(e)))
            page.goto(url+'model-lab/')
            page.wait_for_function("document.getElementById('status').textContent==='Modelo listo'")
            for cls in ['guerrero','cazador','arcanista','paladin','asesino','nigromante','monje']:
                page.select_option('#model',cls)
                assert 'triángulos' in page.locator('#metrics').inner_text()
                for clip in ['idle','walk','attack','dodge','defeat']:
                    page.select_option('#clip',clip)
            page.select_option('#model','guerrero')
            page.select_option('#off','escudo')
            page.select_option('#weapon','martillo')
            assert page.locator('#off').input_value()==''
            page.click('#wire');page.click('#wire');page.click('#play')
            for category,count in [('weapon',11),('accessory',4)]:
                page.select_option('#category',category)
                assert page.locator('#model option').count()==count
                for opt in page.locator('#model option').all():
                    page.select_option('#model',opt.get_attribute('value'))
            assert page.evaluate('document.documentElement.scrollWidth<=innerWidth')
            assert not errors,errors
            print('OK visor',width,height)
            if width>=500:
                for mode in ['?models=1','?loot2=1&models=1']:
                    page.goto(url+mode)
                    page.wait_for_function("window.__arpgThreeState==='ready' && !!PL.g && document.documentElement.dataset.modelPreview==='v2'")
                    for cls in ['guerrero','cazador','arcanista','paladin','asesino','nigromante','monje']:
                        page.evaluate("cls=>{menu('main');ACT.new(cls);ACT.ccgo()}",cls)
                        page.wait_for_function("cls=>window.__ready && S?.cls===cls && PL?.cls===cls && PL.g?.userData?.articulated?.userData?.modelV2?.id===cls",arg=cls)
                    print('OK siete clases en juego',mode)
                page.goto(url)
                page.wait_for_function("window.__arpgThreeState==='ready' && !!PL.g")
                assert not page.evaluate("document.documentElement.dataset.modelPreview")
                page.goto(url+'?safe2d=1&models=1')
                page.wait_for_function('window.__ready')
                assert not page.evaluate('document.documentElement.dataset.modelPreview')
                assert not errors, errors
            ctx.close()
        browser.close()
finally:
    server.shutdown();server.server_close()
