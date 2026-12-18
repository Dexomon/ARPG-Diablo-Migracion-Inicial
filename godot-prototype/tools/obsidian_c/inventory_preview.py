"""Static composition for art review, using the same assets and board anchors.
Run from the project root with Chromium and Playwright. No Godot or save files.
"""
import base64
import json
from pathlib import Path
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = (ROOT/'scripts/ui/obsidian/inventory_layout.gd').read_text()
ART = ROOT/'assets/edran_obsidian_c'
OUT = ROOT/'docs/obsidian_c/inventario.png'


def literal(field):
    return json.JSONDecoder().raw_decode(SCRIPT.split('const '+field+' := ', 1)[1])[0]


def url(path):
    kinds = {'.svg':'image/svg+xml', '.ttf':'font/ttf', '.png':'image/png'}
    return 'data:'+kinds[path.suffix]+';base64,'+base64.b64encode(path.read_bytes()).decode()


def markup():
    # Demonstration contents in a single view, never imported in the game.
    deck = """
    <style>
    @font-face{font-family:Title;src:url(TITLE_FONT)}
    @font-face{font-family:Body;src:url(BODY_FONT)}
    *{margin:0;box-sizing:border-box}
    html,body{height:100%}body{background:linear-gradient(90deg,#020b09ad,#03100c98,#020a09a3),url(SCENE) 62% 8%/cover;
        font:15px Body;color:#fffdf5}
    div{position:absolute;display:flex;align-items:center;justify-content:center}
    .frame{inset:0;background:url(PLATE) center/100% 100%}
    .tool{border:1px solid #829c9370;background:#0a1715df;border-radius:2px}
    .gear,.item{background:#102320;border:1px solid #806b43;border-radius:2px}
    .gear{border-width:2px;box-shadow:inset 0 0 15px 2px #06120fc0}
    .gear:after{content:attr(data-slot);position:absolute;bottom:5px;left:0;right:0;text-align:center}
    .gear:before{content:"";position:absolute;inset:2px;background:
       linear-gradient(#dec58b,#dec58b) left top/9px 1.5px,
       linear-gradient(#dec58b,#dec58b) left top/1.5px 9px,
       linear-gradient(#dec58b,#dec58b) right top/9px 1.5px,
       linear-gradient(#dec58b,#dec58b) right top/1.5px 9px,
       linear-gradient(#dec58b,#dec58b) left bottom/9px 1.5px,
       linear-gradient(#dec58b,#dec58b) left bottom/1.5px 9px,
       linear-gradient(#dec58b,#dec58b) right bottom/9px 1.5px,
       linear-gradient(#dec58b,#dec58b) right bottom/1.5px 9px;
       background-repeat:no-repeat}
    .empty{border:1px solid #4f5037;background:#051311ec url(CELL) center/90% no-repeat}
    .caption{color:#ffda87}
    .gearArt{background:url(GEAR) 0 0/300% 200%}
    .armArt{background:url(ARMS) 0 0/300% 200%}
    .arcArt{background:url(RELICS) 0 0/300% 200%}
    img{width:100%;height:100%;object-fit:contain}
    </style><div class="frame"></div>"""
    for token, name in [('TITLE_FONT','LiberationSerif-Bold.ttf'),('BODY_FONT','LiberationSans-Bold.ttf'),
                        ('SCENE','citadel.png'),('PLATE','inventory_frame.svg'),('CELL','inventory_cell.svg'),
                        ('GEAR','gear.png'),('ARMS','arms.png'),('RELICS','relics.png')]:
        deck = deck.replace("url("+token+")","url("+url(ART/name)+")")
    def add(rect, label='', kind='', css='', attrs=''):
        nonlocal deck
        x,y,w,h = rect
        deck += (f'<div class="{kind}" {attrs} style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;{css}">'
                 +label+'</div>')
    def image(file):
        return '<img src="'+url(ROOT/'assets'/file)+'">'
    def art(key,rect,padding,legend=0):
        x,y,w,h = rect
        side = min(w-2*padding,h-padding-legend)
        row = key%6
        add((x+(w-side)/2,y+(h-legend-side)/2,side,side),'',['gearArt','armArt','arcArt'][key//6],
            f'background-position:{(row%3)*50}% {(row//3)*100}%')
    add((182,13,236,42),'Inventario',css='font:34px Title;text-shadow:0 2px #030b09')
    add((22,17,111,38),'Compacta','tool')
    add((468,17,110,38),'Cerrar · Esc','tool')
    add((491,118,54,54),image('edran_presentation/classes/guerrero_emblem.svg'))
    add((455,190,126,26),'Guerrero')
    add((459,217,118,24),'Nv. 35','caption','font-size:17px')
    edge = ['#b78e55','#82a4d4','#b78e55','#9278ba','#b78e55','#b5a14c','#9972ad']
    for i, (slot,rect) in enumerate(literal('WELLS').items()):
        caption = 'Coraza' if slot=='pecho' else slot.capitalize()
        add(rect,'','gear','border-color:'+edge[i],f'data-slot="{caption}"')
        if slot=='arma':
            add((rect[0]-19,rect[1]+21,145,145),kind='armArt',css='transform:rotate(-.55rad)')
        else:
            art([6,0,1,2,3,4,5][i],rect,4,23)
    add((245,355,110,24),'Equipo  7/7','caption','font-size:14px')
    add((27,389,102,48),'GEMAS · 4','caption','justify-content:start')
    for i, gem in enumerate(['rubi','esmeralda','zafiro','amatista']):
        add((130+i*75,393,70,42),image(f'edran_items/gem_{gem}.svg')+f'R{[3,2,4,1][i]}','tool','padding:6px')
    for x,w,label in [(19,170,'Buscar'),(194,126,'Rareza　⌄'),(325,126,'Ranura　⌄'),(456,125,'Orden　⌄')]:
        add((x,448,w,40),label,'tool','justify-content:start;padding-left:12px;color:#c3d4ce')
    items = [7,2,4,10,1,12,3,0,5,8,13,14,11,4,16,15]
    x,y,_,_ = literal('BAG')
    pitch = literal('PITCH')
    cols = literal('COLUMNS')
    for i in range(60):
        rect = (x+i%cols*pitch,y+i//cols*pitch,pitch-2,pitch-2)
        if i>=len(items):
            add(rect,kind='empty')
        else:
            add(rect,kind='item',css='border-color:'+edge[(i*3)%7])
            art(items[i],rect,3)
    add((19,749,34,34),image('edran_items/resource_gold.svg'))
    add((60,750,207,32),'35239','caption','font-size:17px;justify-content:start')
    add((268,750,311,32),'Mochila　16 / 60',css='font-size:16px;justify-content:end;color:#c3d4ce')
    return deck


if __name__ == '__main__':
    with sync_playwright() as pw:
        browser = pw.chromium.launch(executable_path='/usr/bin/chromium', headless=True,
                                     args=['--disable-background-networking','--disable-dev-shm-usage'])
        page = browser.new_page(viewport={'width':600,'height':800},device_scale_factor=1.5)
        page.set_content(markup())
        page.evaluate('document.fonts.ready')
        page.evaluate(r'''async () => {
            const urls=new Set();
            for(const el of [document.body,...document.querySelectorAll('div')]){
                for(const m of getComputedStyle(el).backgroundImage.matchAll(/url\("([^"]+)"\)/g))urls.add(m[1]);
            }
            if(urls.size<6)throw Error('missing background assets');
            await Promise.all([...urls].map(src=>{ const i=new Image(); i.src=src; return i.decode() }));
        }''')
        assert page.locator('.gear').count()==7
        assert page.locator('.item,.empty').count()==60
        assert page.evaluate('Array.from(document.images).every(i=>i.complete && i.naturalWidth>0)')
        assert page.evaluate('Array.from(document.querySelectorAll("div")).every(el=>el.scrollWidth<=el.clientWidth && el.scrollHeight<=el.clientHeight)')
        page.screenshot(path=str(OUT))
        print('Composición de referencia · 7 ranuras, 60 espacios ·', OUT.name)
        browser.close()
