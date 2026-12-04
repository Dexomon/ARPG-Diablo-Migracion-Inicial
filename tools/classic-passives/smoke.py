"""Perfil descartable por modo. --baseline reproduce la revisión 5b748e8."""
import argparse
import os
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Thread
from playwright.sync_api import sync_playwright

args = argparse.ArgumentParser()
args.add_argument('--baseline', action='store_true')
args.add_argument('--root', type=Path, default=Path(__file__).resolve().parents[2])
config = args.parse_args()
baseline = config.baseline
server = ThreadingHTTPServer(('127.0.0.1', 0), partial(SimpleHTTPRequestHandler, directory=config.root))
Thread(target=server.serve_forever, daemon=True).start()
try:
    with sync_playwright() as pw:
        browser = pw.chromium.launch(executable_path=os.getenv('CHROMIUM_PATH', '/usr/bin/chromium'),
                                     args=['--use-angle=swiftshader','--enable-unsafe-swiftshader'])
        for suffix in ['', '?loot2=1']:
            page = browser.new_page()
            if three := os.getenv('THREE_R128_PATH'):
                page.route('**/three.min.js', lambda route: route.fulfill(path=three, content_type='text/javascript'))
            page.goto(f'http://127.0.0.1:{server.server_port}/'+suffix)
            def ready():
                page.wait_for_function("window.__arpgThreeState==='ready' && (!window.__arpgLoot2Mode || !!S.loot2)")
            ready()
            observed = page.evaluate("""()=>{menu(); S.level=4; S.par=3;
              const ids=['a0r1','a0r2','a0r3','a0r4','a0r5'];
              for(const id of ids)tapNode(id);
              prfSave(1);const stored=JSON.stringify(S.prf);prfLoad(1);const build=S.tr.size;
              S.tr=new Set(ids);trimTree();return [build,S.tr.size,JSON.stringify(S.prf)===stored]}""")
            assert observed == ([4,0,True] if baseline else [5,5,True]), observed
            print(suffix or 'clásico', 'build / recorte / perfil intacto', observed,flush=True)
            natural = page.evaluate("""()=>{S.level=70;S.par=3;S.tr.clear();
              const frontier=['s'], seen=new Set(frontier);
              for(const from of frontier)for(const next of TREE[from].adj){
                if(!seen.has(next)){seen.add(next);frontier.push(next);}
              }
              S.tr=new Set(frontier.slice(1,71));tapNode(frontier[71]);const bought=S.tr.size;
              prfSave(2);prfLoad(2);const build=S.tr.size;
              S.tr=new Set(frontier.slice(1,72));trimTree();
              return [seen.size,bought,build,S.tr.size]}""")
            assert natural == ([601,71,70,0] if baseline else [601,71,71,71]), natural
            print(suffix or 'clásico','nivel 70 P3 / catálogo, compra, perfil, recorte',natural,flush=True)
            if not baseline:
                internal = page.evaluate("""()=>{S.bs=0;save();const before=[...S.tr],raw=localStorage.getItem(KEY);
                    const check=TESTS.find(([name])=>name.startsWith('Renacer y '))[1];
                    return [check(), JSON.stringify(before)===JSON.stringify([...S.tr]),
                      localStorage.getItem(KEY)===raw,S.bs]}""")
                assert all(internal[:3]),internal
                for cls in page.evaluate('Object.keys(CFG.classes)'):
                    page.evaluate("cls=>{menu('main');ACT.new(cls);ACT.ccgo()}", cls)
                    page.wait_for_function("cls=>window.__ready && S?.cls===cls",arg=cls)
                    ready()
                    checks = page.evaluate(r"""()=>{menu();S.level=4;S.par=3;
                      const ids=['a0r1','a0r2','a0r3','a0r4','a0r5'];
                      for(const id of ids)tapNode(id);prfSave(1);const saved=JSON.stringify(S.prf);
                      ACT.lvd(-1);const reduced=S.tr.size===4 && pts()===0;
                      $('lv').value=4;$('lv').oninput({target:$('lv')});prfLoad(1);
                      const restored=S.tr.size===5 && pts()===0;
                      const socket=SOCK[0],paths=new Map([['s',[]]]);
                      for(const [id,path] of paths){
                        if(id===socket)break;
                        for(const next of TREE[id].adj)
                          if(!paths.has(next))paths.set(next,[...path,next]);
                      }
                      const chain=paths.get(socket);
                      S.level=chain.length;S.par=0;S.tr=validatedTree(chain);
                      S.jw=[{id:999,n:'Ensayo',af:[{id:'dmg',v:12,t:'p'}]}];S.jwe={[socket]:999};
                      const enabled=jwAf().length===1;ACT.lvd(-1);
                      const disabled=jwAf().length===0 && S.jwe[socket]===999 && S.jw.length===1;
                      S.level=70;S.par=rbReq();S.tr=validatedTree(Object.keys(TREE));
                      ACT.rbgo();return [reduced,restored,enabled,disabled,S.par===0,S.tr.size===70,
                        pts()===0,JSON.stringify(S.prf)===saved,Number.isFinite(calc().dps)]}""")
                    assert all(checks),(cls,checks)
                # Formato anterior, orden invertido, raíz explícita y datos dañados.
                page.evaluate("menu('main');ACT.new('guerrero');ACT.ccgo()")
                page.wait_for_function("window.__ready && S.cls==='guerrero'")
                ready()
                raw = page.evaluate("""()=>{save();const old=JSON.parse(localStorage.getItem(KEY));
                    old.v=12;old.S.level=2;old.S.par=3;old.S.tr=['a0r4','a0r3','missing','a0r2','s','a0r1','a0r1','a5r7'];
                    return JSON.stringify(old)}""")
                with page.expect_navigation():
                    page.evaluate("raw=>{ACT.opt();$('exb').value=raw;void ACT.imp()}",raw)
                ready()
                def check_import():
                    assert page.evaluate("JSON.stringify([...S.tr])===JSON.stringify(['a0r3','a0r2','a0r1']) && pts()===0")
                check_import()
                assert page.evaluate("localStorage.getItem(KEY+'_bak')") == raw
                page.evaluate('save()')
                page.reload()
                ready()
                check_import()
                print(suffix or 'clásico','7 clases, Renacer, joyas, importación y recarga OK',flush=True)
            page.close()
        browser.close()
finally:
    server.shutdown();server.server_close()
