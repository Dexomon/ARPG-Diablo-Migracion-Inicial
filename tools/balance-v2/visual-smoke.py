"""Optional browser smoke test; requires existing Playwright Python and Chromium."""
from pathlib import Path
import base64
import json
import re
from playwright.sync_api import sync_playwright
import os

root = Path(__file__).resolve().parents[2]
# Offline DOM harness: only import specifiers are rewritten, not module logic.
files = [*root.glob('js/balance-v2/*.mjs'), *root.glob('loot-lab/*.mjs')]
aliases = {f.resolve(): 'lab/' + f.relative_to(root).as_posix() for f in files}
imports = {}
for f in files:
    code = re.sub(r"from '([^']+)'", lambda m: "from '" + aliases[(f.parent / m[1]).resolve()] + "'", f.read_text())
    imports[aliases[f.resolve()]] = 'data:text/javascript;base64,' + base64.b64encode(code.encode()).decode()
html = (root / 'loot-lab/index.html').read_text().replace('<link rel="stylesheet" href="style.css">', '<style>' + (root / 'loot-lab/style.css').read_text() + '</style>')
html = html.replace('<script type="module" src="app.mjs"></script>', '<script type="importmap">' + json.dumps({'imports': imports}) + '</script><script type="module">import "lab/loot-lab/app.mjs";</script>')
with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.environ.get('CHROMIUM_PATH', '/usr/bin/chromium'), args=['--no-sandbox'])
    for width, height in [(1440, 900), (390, 844), (320, 720)]:
        page = browser.new_page(viewport={'width': width, 'height': height}, is_mobile=width < 650, has_touch=width < 650)
        errors = []
        page.on('pageerror', lambda error: errors.append(str(error)))
        page.set_content(html)
        page.locator('#notice').get_by_text('Laboratorio listo.', exact=False).wait_for()
        assert page.locator('#cls option').count() == 7
        assert page.locator('#difficulty option').count() == 24
        assert page.locator('#items .tile').count() == 24
        assert page.locator('#equipment button:not(:disabled)').count() == 7
        assert page.evaluate('document.documentElement.scrollWidth <= innerWidth')
        page.locator('#difficulty').select_option('23')
        page.locator('#scenario button').click()
        page.locator('#generate').click()
        assert page.locator('#count').inner_text().startswith('34/')
        assert 'Tormento 20' in page.locator('#selected').inner_text()
        page.locator('#filter-slot').select_option('arma')
        page.locator('#items .tile').first.click()
        assert 'Arma' in page.locator('#selected').inner_text()
        for tile in page.locator('#items .tile').all():
            tile.click()
            if page.locator('#add-socket').is_enabled():
                break
        assert page.locator('#add-socket').is_enabled()
        wallet = page.locator('#wallet').inner_text()
        page.locator('#add-socket').click()
        assert page.locator('#wallet').inner_text() != wallet
        page.locator('#loose').select_option(index=1)
        page.locator('#sockets button', has_text='Insertar').first.click()
        assert page.locator('#notice').inner_text() == 'Gema insertada.'
        page.locator('#sockets button', has_text='Retirar').first.click()
        assert page.locator('#notice').inner_text() == 'Gema retirada.'
        page.locator('#loose').select_option(index=1)
        page.locator('#combine').click()
        assert page.locator('#notice').inner_text() == 'Gema combinada.'
        page.locator('#rift-gem').select_option(index=1)
        page.locator('#rift').click()
        assert page.locator('#notice').inner_text() == 'XP de prueba aplicada.'
        page.on('dialog', lambda dialog: dialog.accept())
        before = page.locator('#materials').inner_text()
        page.locator('#income').click()
        assert page.locator('#materials').inner_text() != before
        page.locator('#fabricate-slot').select_option('arma')
        page.locator('#fabricate').click()
        assert page.locator('#count').inner_text().startswith('35/')
        assert 'Arma' in page.locator('#selected').inner_text()
        before = page.locator('#materials').inner_text()
        page.locator('#star').click()
        assert '1/5 estrellas' in page.locator('#forge-item').inner_text()
        assert page.locator('#materials').inner_text() != before
        # Select a generated item with at least one eligible enchantment.
        for tile in page.locator('#items .tile').all():
            tile.click()
            if page.locator('#enchant-index option').count() > 1 and page.locator('#enchant-stat option').count() > 1:
                break
        page.locator('#enchant-index').select_option(index=1)
        page.locator('#enchant-stat').select_option(index=1)
        page.locator('#enchant').click()
        assert 'Encantado' in page.locator('#selected').inner_text()
        page.locator('#reforge').click()
        assert page.locator('#notice').inner_text() == 'Operación de forja aplicada: reforge.'
        assert 'Encantado' in page.locator('#selected').inner_text()
        for tile in page.locator('#items .tile').all():
            tile.click()
            if page.locator('#salvage').is_enabled():
                break
        before = page.locator('#materials').inner_text()
        page.locator('#salvage').click()
        assert page.locator('#count').inner_text().startswith('34/')
        assert page.locator('#materials').inner_text() != before
        page.locator('#items .tile').first.click()
        page.locator('summary', has_text='Catálogo de únicos').click()
        assert page.locator('#unique-choice option').count() == 9
        page.locator('#unique-choice').select_option('juramento')
        page.locator('#unique-sample').click()
        assert page.locator('#notice').inner_text() == 'Muestra única generada.'
        assert page.locator('#count').inner_text().startswith('35/')
        assert 'Juramento de Hierro' in page.locator('#selected').inner_text()
        assert 'Tirada' in page.locator('#selected').inner_text()
        assert 'Poderes:' in page.locator('#comparison').inner_text()
        page.locator('#equip').click()
        assert 'Juramento de Hierro · Condición inactiva' in page.locator('#power-status').inner_text()
        page.locator('summary', has_text='Condiciones legendarias').click()
        page.locator('[data-condition="area"]').check()
        assert 'Juramento de Hierro · Activo' in page.locator('#power-status').inner_text()
        page.locator('[data-condition="guard"]').check()
        assert not errors, errors
        page.locator('#filter-rarity').select_option('único')
        assert page.locator('#items .tile').count() >= 1
        assert all('Único' in t.inner_text() for t in page.locator('#items .tile').all())
        page.locator('#filter-slot').select_option('')
        page.locator('#filter-rarity').select_option('set')
        page.locator('summary', has_text='Catálogo de sets').click()
        assert page.locator('#set-choice option').count() == 4
        assert page.locator('#set-slot option').count() == 6
        page.locator('#set-choice').select_option('fragua')
        assert '6 piezas' in page.locator('#set-info').inner_text()
        for slot in ['casco','pecho','guantes','botas','anillo','amuleto']:
            page.locator('#set-slot').select_option(slot)
            page.locator('#set-sample').click()
            assert page.locator('#notice').inner_text() == 'Muestra de set generada.'
            assert 'Hermandad de la Fragua' in page.locator('#selected').inner_text()
            assert 'Set · Guerrero' in page.locator('#selected').inner_text()
            assert 'Sets propuestos' in page.locator('#comparison').inner_text()
            page.locator('#equip').click()
        assert '6/6 compatibles' in page.locator('#set-status').inner_text()
        assert '100/100 puntos compartidos · 40 únicos + 60 sets' in page.locator('#power-status').inner_text()
        assert page.locator('#set-status .set-progress p', has_text='Activo').count() == 3
        assert all('Set' in t.inner_text() and 'Único' not in t.inner_text() for t in page.locator('#items .tile').all())
        page.locator('[data-condition="guard"]').uncheck()
        assert 'Condición inactiva' in page.locator('#set-status').inner_text()
        assert '100/100 puntos compartidos' in page.locator('#power-status').inner_text()
        page.locator('#unequip').click()
        assert '5/6 compatibles' in page.locator('#set-status').inner_text()
        assert 'Faltan piezas' in page.locator('#set-status').inner_text()
        page.locator('#equip').click()
        page.locator('summary', has_text='Catálogo completo de poderes del Cubo').click()
        assert page.locator('#cube-count').inner_text() == '0/21 poderes desbloqueados'
        assert page.locator('#cube-catalog tbody tr').count() == 21
        page.locator('#unique-sample').click()
        assert page.locator('#cube-extract').is_enabled()
        before = page.locator('#materials').inner_text()
        page.locator('#cube-extract').click()
        assert page.locator('#notice').inner_text() == 'Poder extraído.'
        assert page.locator('#cube-count').inner_text() == '1/21 poderes desbloqueados'
        assert page.locator('#materials').inner_text() != before
        page.locator('#cube-weapon-choice').select_option('juramento')
        page.locator('#cube-weapon-assign').click()
        assert 'Juramento de Hierro · Duplicado en equipo' in page.locator('#cube-status').inner_text()
        page.locator('#equipment button', has_text='Juramento de Hierro').click()
        page.locator('#unequip').click()
        assert 'Juramento de Hierro · Activo' in page.locator('#cube-status').inner_text()
        assert '0 únicos + 60 sets + 40 Cubo' in page.locator('#power-status').inner_text()
        page.locator('#equip').click()
        assert 'Duplicado en equipo' in page.locator('#cube-status').inner_text()
        page.locator('#cube-weapon-clear').click()
        assert 'Sin poderes del Cubo asignados' in page.locator('#cube-status').inner_text()
        assert page.locator('#cube-count').inner_text() == '1/21 poderes desbloqueados'
        page.locator('#set-slot').select_option('casco')
        page.locator('#set-sample').click()
        page.locator('#cube-transmute-slot').select_option('pecho')
        page.locator('#cube-transmute').click()
        assert page.locator('#notice').inner_text() == 'Pieza de set transmutada.'
        assert 'Coraza · Hermandad de la Fragua' in page.locator('#selected').inner_text()
        page.locator('#cube-distill').click()
        assert page.locator('#notice').inner_text() == 'Materiales destilados.'
        page.locator('#filter-rarity').select_option('épico')
        for tile in page.locator('#items .tile').all():
            tile.click()
            if page.locator('#cube-ascend').is_enabled():
                break
        assert page.locator('#cube-ascend').is_enabled()
        page.locator('#cube-ascend').click()
        assert page.locator('#notice').inner_text() == 'Pieza ascendida.'
        assert 'Legendario' in page.locator('#selected').inner_text() or 'Mítico' in page.locator('#selected').inner_text() or 'Primordial' in page.locator('#selected').inner_text()
        page.locator('#cls').select_option('monje')
        page.locator('#scenario button').click()
        assert '0/6 compatibles · Otra clase' in page.locator('#set-status').inner_text()
        assert page.locator('#set-choice option[value="fragua"]').count() == 0
        assert page.locator('#set-choice option[value="equilibrio"]').count() == 1
        assert page.evaluate('document.documentElement.scrollWidth <= innerWidth')
        page.locator('#level').fill('1')
        page.locator('#level').dispatch_event('change')
        page.locator('#scenario button').click()
        assert page.locator('#equipment button:not(:disabled)').count() == 0
        assert page.locator('#equip').is_disabled()
        assert page.evaluate('document.documentElement.scrollWidth <= innerWidth')
        assert not errors, errors
        print(f'PASS {width}x{height}: generación, filtros, origen, engarce, inserción, retirada, combinación, XP, ingresos, fabricación, estrellas, encantamiento, reforja, desmantelamiento, catálogo único, muestra, poder condicional, set 6p, presupuesto, pérdida, extracción, catálogo, asignación, duplicado, retiro, transmutación, destilación, ascensión, clase, filtro, nivel, sin desbordamiento ni errores JS')
        page.close()
    print('Chromium', browser.version)
    browser.close()
