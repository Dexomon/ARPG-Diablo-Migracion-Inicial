"""Regresiones de 008A en perfiles descartables. Opcional: ARPG_PREVIOUS_ROOT para exportar partidas previas."""
import json
import os
from contextlib import contextmanager
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Thread

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[2]


@contextmanager
def serve(root):
    server = ThreadingHTTPServer(('127.0.0.1', 0), partial(SimpleHTTPRequestHandler, directory=root))
    Thread(target=server.serve_forever, daemon=True).start()
    try:
        yield f'http://127.0.0.1:{server.server_port}/'
    finally:
        server.shutdown()
        server.server_close()


def ready(page):
    page.wait_for_function("window.__arpgThreeState==='ready' && document.documentElement.dataset.presentation==='3d'")


def check_profile(page, url, mode):
    page.goto(url + mode)
    ready(page)
    if mode:
        page.wait_for_function('!!S.loot2')
    initial = page.evaluate('JSON.parse(localStorage.getItem(KEY))')
    page.evaluate("menu('opts');document.getElementById('exb').value='{}';ACT.imp()")
    assert page.evaluate('JSON.parse(localStorage.getItem(KEY))') == initial
    if mode:
        page.evaluate("menu();S._dsel=4;ACT.dapply();loadZone('f0','town');window.auditMob=E[0];"
                      "loadZone('town','f0');S._dsel=0;ACT.dapply();loadZone('f0','town')")
        assert page.evaluate('E.includes(auditMob)')
        count = page.evaluate('S.loot2.kills')
        page.evaluate('auditMob.hp=0;kill(auditMob)')
        assert page.evaluate('S.loot2.kills') == count
        page.evaluate("loadZone('c0','f0');const eligible=E.find(e=>!e.dead);eligible.hp=0;kill(eligible)")
        assert page.evaluate('S.loot2.kills') == count + 1
        gold = page.evaluate('S.loot2.shop.wallet.gold')
        page.reload()
        ready(page)
        assert page.evaluate('S.loot2.kills') == count + 1
        assert page.evaluate('S.loot2.shop.wallet.gold') == gold
        page.evaluate("menu('pause');document.querySelector('[data-loot2-entry]').click()")
        assert page.locator('#loot2-live-panel').get_by_role('status').inner_text()
        page.evaluate("menu('main')")
    page.evaluate("menu('main');document.getElementById('hcb').checked=true;ACT.new('paladin');ACT.ccgo()")
    page.wait_for_function("window.__ready && S.cls==='paladin' && S.hc")
    ready(page)
    page.evaluate('menu();C.hp=0;end(0)')
    assert page.locator('#hardcore-end').is_visible()
    page.reload()
    ready(page)
    page.keyboard.press('Escape')
    assert page.locator('#hardcore-end').is_visible()
    assert page.evaluate('!!(S.hcEnded && C.dead && PAUSE)')
    page.locator('#hardcore-end button').click()
    ready(page)
    assert not page.evaluate('!!S.hcEnded')
    print('OK importación inválida, muerte Hardcore, recarga y reinicio', mode or 'clásico')


with serve(ROOT) as url, sync_playwright() as pw:
    browser = pw.chromium.launch(executable_path=os.environ.get('CHROMIUM_PATH', '/usr/bin/chromium'),
                                 args=['--use-angle=swiftshader', '--enable-unsafe-swiftshader'])
    ctx = browser.new_context()
    three = os.environ.get('THREE_R128_PATH')
    if three:
        ctx.route('**/three.min.js', lambda route: route.fulfill(path=three, content_type='text/javascript'))
    page = ctx.new_page()
    errors = []
    page.on('pageerror', lambda error: errors.append(str(error)))
    for mode in ['', '?loot2=1']:
        if previous := os.environ.get('ARPG_PREVIOUS_ROOT'):
            with serve(previous) as old_url:
                page.goto(old_url + mode)
                page.wait_for_function('window.__ready && (!window.__arpgLoot2Mode || !!S.loot2)')
                old = page.evaluate("""()=>{S.gold=4321;save();return localStorage.getItem(KEY)}""")
            page.goto(url + mode)
            ready(page)
            page.evaluate("raw=>{ACT.opt();document.getElementById('exb').value=raw;ACT.imp()}", old)
            page.wait_for_function("window.__ready && S.gold===4321")
            ready(page)
            if mode:
                assert page.evaluate('S.loot2.seed') == json.loads(old)['S']['loot2']['seed']
            print('OK importación del guardado previo', mode or 'clásico')
        check_profile(page, url, mode)
    for mode in ['', '?loot2=1']:
        page.goto(url + mode)
        ready(page)
        for cls in page.evaluate('Object.keys(CFG.classes)'):
            page.evaluate("cls=>{menu('main');ACT.new(cls);ACT.ccgo()}", cls)
            page.wait_for_function("cls=>window.__ready && S.cls===cls", arg=cls)
            ready(page)
            assert page.evaluate("!!R3 && PL.cls===S.cls")
            if mode:
                assert page.evaluate("S.loot2.cls===(S.cls==='paladin'?'paladín':S.cls)")
            # Fixture de combate descartable: seis habilidades desbloqueadas, recurso lleno por intento.
            cooldowns = page.evaluate("""()=>{menu();S.level=70;applyBar();startWorld('f0');
              const target=E.find(e=>!e.dead);target.x=C.x+24;target.y=C.y;C.lock=target;
              return Array.from({length:6},(_,i)=>{C.res=100;cast(i);return C.cd[i]})}""")
            assert all(cd > 0 for cd in cooldowns), (cls, cooldowns)
        print('OK siete clases y seis habilidades en 3D' , mode or 'clásico')
    page.goto(url)
    ready(page)
    page.evaluate('menu()')
    before = page.evaluate('[C.x,C.y]')
    page.keyboard.down('d')
    page.wait_for_timeout(500)
    page.keyboard.up('d')
    assert page.evaluate('[C.x,C.y]') != before
    for call in ["loadZone('f0','town')", "loadZone('c0','f0')", "startWorld('town')",
                 "loadZone('d0','town')", "loadZone('d0','d0')", 'riftQ(0)', "startSea('town')",
                 'startIsle(0)', "startWorld('town')"]:
        title = page.evaluate("()=>{" + call + ";return Q.zn || Q.txt}")
        assert page.locator('#arpg-transition strong').text_content() == title
        assert page.evaluate("!!R3 && window.__arpgThreeState==='ready'")
    memory = page.evaluate("""async()=>{const samples=[];for(let i=0;i<6;i++){
      for(const [zone,from] of [['i0','town'],['town','i0']]){
        loadZone(zone,from);await new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r)));
      }samples.push({...R3.info.memory});
    }return samples}""")
    assert memory[-1] == memory[-3], memory
    print('OK movimiento, nueve llegadas y recursos tras seis viajes', memory)
    page.evaluate("R3.getContext().getExtension('WEBGL_lose_context').loseContext()")
    page.wait_for_function("window.__arpgThreeState==='error'")
    page.get_by_role('button', name='Reintentar').click()
    ready(page)
    assert not errors, errors
    print('OK pérdida y recuperación de contexto WebGL')
    browser.close()
