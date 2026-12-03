"""Optional desktop/mobile 3D browser smoke with separate disposable profiles.
Use CHROMIUM_PATH and optionally THREE_R128_PATH (a local official r128 script).
No repo dependencies installed, no writes to the user's save.
"""
import os
from pathlib import Path
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from threading import Thread
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[2]
server = ThreadingHTTPServer(('127.0.0.1', 0), partial(SimpleHTTPRequestHandler, directory=str(ROOT)))
Thread(target=server.serve_forever, daemon=True).start()
url = f'http://127.0.0.1:{server.server_port}/index.html'
three = os.environ.get('THREE_R128_PATH')
try:
    with sync_playwright() as p:
        browser = p.chromium.launch(executable_path=os.environ.get('CHROMIUM_PATH', '/usr/bin/chromium'),
                                    args=['--enable-webgl', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'])
        for width, height in [(1440,900), (390,844)]:
            page = browser.new_page(viewport={'width':width,'height':height}, is_mobile=width<600, has_touch=width<600)
            errors = []
            page.on('pageerror', lambda error: errors.append(str(error)))
            if three:
                page.route('**/three.min.js', lambda route: route.fulfill(path=three, content_type='text/javascript'))
            page.goto(url)
            page.wait_for_function("window.__arpgThreeState==='ready' && document.documentElement.dataset.presentation==='3d'", timeout=25000)
            assert not page.locator('#arpg-render-status').is_visible()
            assert page.locator('#ov [data-a="g3d"]').count()==0
            assert page.locator('#ov details').count()>=2
            page.locator('#ov [data-a="close"]').click()
            # Un perfil nuevo abre el prólogo tras el menú inicial.
            page.locator('#ov .bx p[style*="italic"]').wait_for()
            page.locator('#ov [data-a="close"]').click()
            page.keyboard.press('i')
            assert page.locator('.arpg-journal-nav').is_visible()
            for tab in ['Personaje', 'Mochila', 'Talentos', 'Misiones', 'Mapa', 'Códice']:
                page.locator('.arpg-journal-nav').get_by_role('button', name=tab, exact=True).click()
                assert page.locator('.arpg-journal-nav button[aria-pressed="true"]').inner_text()==tab
            page.locator('.arpg-journal-nav').get_by_role('button', name='Cerrar', exact=True).click()
            if width < 600:
                page.evaluate("cv.scrollIntoView({block:'center'})")
                x,y = page.evaluate("()=>{const r=cv.getBoundingClientRect();return [r.x+r.width/2,r.y+r.height/2]}")
                session = page.context.new_cdp_session(page)
                before = page.evaluate('[C.x,C.y]')
                for event, dx in [('touchStart',0),('touchMove',36)]:
                    session.send('Input.dispatchTouchEvent', {'type':event,'touchPoints':[{'x':x+dx,'y':y}]})
                page.wait_for_function('K.d && JS')
                page.wait_for_timeout(350)
                session.send('Input.dispatchTouchEvent', {'type':'touchEnd','touchPoints':[]})
                assert page.evaluate('[C.x,C.y]') != before and page.evaluate('!JS && !K.d')
            page.evaluate("startWorld('f0')")
            page.locator('#arpg-transition.arrive').wait_for()
            assert 'Refugio' not in page.locator('#arpg-transition strong').inner_text()
            assert page.evaluate('!!R3 && ZID==="f0"')
            assert not errors, errors
            page.close()
        # Unavailable script: no implicit fallback, no reset of either profile.
        page=browser.new_page()
        page.route('**/three.min.js', lambda route: route.abort())
        page.goto(url)
        page.wait_for_function("window.__arpgThreeState==='error'")
        assert page.locator('#arpg-render-status').is_visible()
        assert page.locator('#arpg-render-status button').is_visible()
        assert page.evaluate('!R3 && !window.__arpgSafe2D')
        page.goto(url+'?safe2d=1')
        page.wait_for_function('window.__ready===1')
        assert not page.locator('#arpg-render-status').is_visible()
        assert page.evaluate('window.__arpgSafe2D && !R3')
        browser.close()
    print('Smoke 3D PC/móvil, error y diagnóstico: OK')
finally:
    server.shutdown()
