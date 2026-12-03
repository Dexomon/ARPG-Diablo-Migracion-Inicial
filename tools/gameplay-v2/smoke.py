"""008B1 browser smoke in disposable profiles; no input to saved user games."""
import os
from pathlib import Path
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from threading import Thread
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[2]
server = ThreadingHTTPServer(('127.0.0.1', 0), partial(SimpleHTTPRequestHandler, directory=str(root)))
Thread(target=server.serve_forever, daemon=True).start()
url = f'http://127.0.0.1:{server.server_port}/index.html'
three = os.environ.get('THREE_R128_PATH')
try:
    with sync_playwright() as p:
        browser = p.chromium.launch(executable_path=os.environ.get('CHROMIUM_PATH','/usr/bin/chromium'),
            args=['--enable-webgl','--use-angle=swiftshader','--enable-unsafe-swiftshader'])
        for width,height,profile in [(1440,900,''),(390,844,'?loot2=1')]:
            page=browser.new_page(viewport={'width':width,'height':height},is_mobile=width<600,has_touch=width<600)
            errors=[]
            page.on('pageerror',lambda e:errors.append(str(e)))
            if three: page.route('**/three.min.js',lambda route:route.fulfill(path=three,content_type='text/javascript'))
            page.goto(url+profile)
            page.wait_for_function("window.__arpgThreeState==='ready' && document.documentElement.dataset.combatPresentation==='v1'",timeout=25000)
            page.locator('#ov [data-a="close"]').click()
            # Un perfil nuevo abre el prólogo tras el menú inicial.
            page.locator('#ov .bx p[style*="italic"]').wait_for()
            page.locator('#ov [data-a="close"]').click()
            page.wait_for_function("!PAUSE && C.on && document.querySelector('#arpg-dodge') && !document.querySelector('#arpg-dodge').disabled")
            # Exercise the existing dodge, not a separate simulated cooldown.
            btn=page.locator('#arpg-dodge')
            btn.tap() if width < 600 else btn.click()
            page.wait_for_function('C.rc>0 && document.querySelector("#arpg-dodge").disabled')
            assert 's' in btn.inner_text() and btn.is_disabled()
            page.wait_for_function('C.rc<=0 && !document.querySelector("#arpg-dodge").disabled',timeout=45000)
            assert btn.is_enabled()
            # Menu must not trigger casts, and a held movement key is released.
            page.keyboard.down('w')
            page.keyboard.press('i')
            page.wait_for_function('PAUSE && !K.w && !C.tgt')
            before=page.evaluate('JSON.stringify([C.cd,C.res,C.x,C.y,C.rc])')
            page.keyboard.press('1')
            page.keyboard.press('Space')
            assert page.evaluate('JSON.stringify([C.cd,C.res,C.x,C.y,C.rc])')==before
            page.keyboard.up('w')
            page.locator('.arpg-journal-nav').get_by_role('button',name='Cerrar',exact=True).click()
            page.wait_for_function('!PAUSE')
            # Controlled warning in a non-hostile scene; player state and
            # timer remain the engine's own. Assert visual layer runs without errors.
            page.evaluate("TG.push({x:C.x,y:C.y,r:44,t:3,dmg:1})")
            page.wait_for_timeout(200)
            assert page.evaluate('TG.some(g=>!g.fx && g.t>0 && g.t<3)')
            page.evaluate("TG=[]; C.lock={x:C.x,y:C.y,hp:10,r:10}; nearest()")
            assert page.evaluate('C.lock===null')
            page.evaluate("startWorld('f0')")
            page.wait_for_function('ZID==="f0" && !!R3')
            assert page.evaluate('!C.lock && !C.tgt')
            # Botón LB y eje del Gamepad API, con dispositivo estándar emulado.
            probe = page.evaluate("""()=>{const original=Object.getOwnPropertyDescriptor(navigator,'getGamepads');
              const pad={axes:[1,0],buttons:Array.from({length:16},()=>({pressed:false}))};
              Object.defineProperty(navigator,'getGamepads',{configurable:true,value:()=>[pad]});
              try{gpPoll();const moved=K.d;pad.buttons[4].pressed=true;gpPoll();
                const cd=C.rc;pad.axes[0]=0;pad.buttons[4].pressed=false;gpPoll();
                const t=E.find(e=>!e.dead);t.x=C.x+60;t.y=C.y;C.lock=t;const chosen=nearest()===t;C.lock=null;
                return [moved,cd>0,!K.d,chosen];
              }finally{if(original)Object.defineProperty(navigator,'getGamepads',original);else delete navigator.getGamepads}
            }""")
            assert all(probe), probe
            assert not errors, errors
            page.close()
        browser.close()
    print('008B1 control/cooldown smoke PC and emulated touch: OK')
finally:
    server.shutdown()
